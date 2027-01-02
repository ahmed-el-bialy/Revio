import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/helpers/answer_matcher.dart';
import '../../cards/data/models/card_model.dart';
import '../../study/data/fsrs_repo.dart';
import '../data/models/quiz_result_model.dart';
import '../data/repo/quiz_history_repo.dart';
import 'quiz_state.dart';

export 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  QuizCubit({
    QuizHistoryRepo? historyRepo,
    FsrsRepo? fsrsRepo,
    this.onQuizSaved,
  }) : _historyRepo = historyRepo ?? QuizHistoryRepo(),
       _fsrsRepo = fsrsRepo ?? FsrsRepo(),
       super(QuizTopicSelection());

  final QuizHistoryRepo _historyRepo;
  final FsrsRepo _fsrsRepo;
  final void Function()? onQuizSaved;

  Stopwatch? _stopwatch;
  Timer? _advanceTimer;
  int _skippedCount = 0;
  int _sessionId = 0;
  final List<String> _uniqueAnswers = [];
  final List<CardModel> _missedCards = [];

  void _cancelPendingAdvance() {
    _advanceTimer?.cancel();
    _advanceTimer = null;
  }

  void _scheduleAdvance(int expectedSession, Duration delay) {
    _cancelPendingAdvance();
    _advanceTimer = Timer(delay, () {
      if (isClosed || _sessionId != expectedSession) return;
      if (state is QuizInProgress) {
        _moveToNextOrComplete(state as QuizInProgress);
      }
    });
  }

  void emitShowTopicSelection() {
    _cancelPendingAdvance();
    _sessionId++;
    emit(QuizTopicSelection());
  }

  void emitShowModeSelection({List<CardModel>? cards}) {
    _cancelPendingAdvance();
    _sessionId++;
    if (cards != null && cards.isNotEmpty) {
      emit(QuizModeSelection(selectedCards: cards));
    } else if (state is QuizInProgress) {
      emit(QuizModeSelection(selectedCards: (state as QuizInProgress).cards));
    } else {
      emit(QuizTopicSelection());
    }
  }

  void emitProceedToModeSelection(List<CardModel> selectedCards) {
    if (selectedCards.length < 3) return;
    _cancelPendingAdvance();
    _sessionId++;
    emit(QuizModeSelection(selectedCards: selectedCards));
  }

  void emitStartQuiz(
    List<CardModel> cards, {
    QuizMode mode = QuizMode.multipleChoice,
  }) {
    final minRequired = mode == QuizMode.multipleChoice ? 3 : 1;
    if (cards.length < minRequired) return;

    _cancelPendingAdvance();
    _sessionId++;
    _skippedCount = 0;
    _missedCards.clear();
    _stopwatch = Stopwatch()..start();

    final shuffledCards = List<CardModel>.from(cards)..shuffle();

    _uniqueAnswers.clear();
    for (final card in shuffledCards) {
      final answer = card.back.trim();
      if (answer.isNotEmpty && !_uniqueAnswers.contains(answer)) {
        _uniqueAnswers.add(answer);
      }
    }

    emit(
      QuizInProgress(
        cards: shuffledCards,
        currentIndex: 0,
        correctCount: 0,
        wrongCount: 0,
        answeredCardIds: const {},
        quizMode: mode,
        isShuffled: true,
        currentOptions: mode == QuizMode.multipleChoice
            ? _generateOptions(shuffledCards, 0)
            : null,
      ),
    );
  }

  List<String> _generateOptions(List<CardModel> cards, int currentIndex) {
    if (cards.isEmpty) return [];
    final correctAnswer = cards[currentIndex].back.trim();
    final otherAnswers =
        _uniqueAnswers.where((ans) => ans != correctAnswer).toList()..shuffle();
    final options = [correctAnswer, ...otherAnswers.take(3)]..shuffle();
    return options;
  }

  void emitSubmitAnswer(String selectedOption) {
    if (state is! QuizInProgress) return;
    final currentState = state as QuizInProgress;
    final currentCard = currentState.currentCard;

    if (currentState.isCurrentAnswered) return;

    final isMcq = currentState.quizMode == QuizMode.multipleChoice;
    final isCorrect = isMcq
        ? selectedOption.trim() == currentCard.back.trim()
        : AnswerMatcher.isCorrect(
            userAnswer: selectedOption,
            correctAnswer: currentCard.back,
          );

    final updatedCardIds = Set<String>.from(currentState.answeredCardIds)
      ..add(currentCard.id);
    if (!isCorrect) {
      _missedCards.add(currentCard);
    }

    emit(
      currentState.copyWith(
        correctCount: isCorrect
            ? currentState.correctCount + 1
            : currentState.correctCount,
        wrongCount: isCorrect
            ? currentState.wrongCount
            : currentState.wrongCount + 1,
        answeredCardIds: updatedCardIds,
        selectedOption: selectedOption,
        showCorrectAnswer: !isCorrect,
        lastCorrectAnswer: currentCard.back,
      ),
    );

    _scheduleAdvance(_sessionId, const Duration(milliseconds: 1000));
  }

  void emitSkipCard() {
    if (state is! QuizInProgress) return;
    final currentState = state as QuizInProgress;
    if (currentState.isCurrentAnswered) return;

    _skippedCount++;
    _missedCards.add(currentState.currentCard);
    final updatedCardIds = Set<String>.from(currentState.answeredCardIds)
      ..add(currentState.currentCard.id);

    emit(
      currentState.copyWith(
        answeredCardIds: updatedCardIds,
        showCorrectAnswer: true,
        lastCorrectAnswer: currentState.currentCard.back,
      ),
    );

    _scheduleAdvance(_sessionId, const Duration(milliseconds: 600));
  }

  void emitAdvanceNext() {
    _cancelPendingAdvance();
    if (state is! QuizInProgress) return;
    _moveToNextOrComplete(state as QuizInProgress);
  }

  void _moveToNextOrComplete(QuizInProgress currentState) {
    final nextIndex = currentState.currentIndex + 1;

    if (nextIndex < currentState.cards.length) {
      emit(
        QuizInProgress(
          cards: currentState.cards,
          currentIndex: nextIndex,
          correctCount: currentState.correctCount,
          wrongCount: currentState.wrongCount,
          answeredCardIds: currentState.answeredCardIds,
          quizMode: currentState.quizMode,
          isShuffled: currentState.isShuffled,
          currentOptions: currentState.quizMode == QuizMode.multipleChoice
              ? _generateOptions(currentState.cards, nextIndex)
              : null,
        ),
      );
      return;
    }

    _stopwatch?.stop();
    final elapsed = _stopwatch?.elapsed ?? Duration.zero;
    final modeName = currentState.quizMode == QuizMode.multipleChoice
        ? 'Multiple Choice'
        : 'Smart Typing';

    unawaited(
      _persistResult(
        QuizResultModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          modeName: modeName,
          totalCards: currentState.cards.length,
          correctCount: currentState.correctCount,
          wrongCount: currentState.wrongCount,
          skippedCount: _skippedCount,
          timeTakenSeconds: elapsed.inSeconds,
          timestamp: DateTime.now(),
        ),
      ),
    );

    emit(
      QuizCompleted(
        totalCards: currentState.cards.length,
        correctCount: currentState.correctCount,
        wrongCount: currentState.wrongCount,
        skippedCount: _skippedCount,
        timeTaken: elapsed,
        quizMode: currentState.quizMode,
        missedCards: List.unmodifiable(_missedCards),
      ),
    );
  }

  Future<void> _persistResult(QuizResultModel result) async {
    try {
      await _historyRepo.saveResult(result);
      await _fsrsRepo.recordActivityToday();
      onQuizSaved?.call();
    } catch (_) {
      // Hive box may not be initialized in pure unit tests.
    }
  }

  @override
  Future<void> close() {
    _cancelPendingAdvance();
    _stopwatch?.stop();
    return super.close();
  }
}
