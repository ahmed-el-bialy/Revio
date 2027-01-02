import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fsrs/fsrs.dart' as fsrs;

import '../../cards/data/models/card_model.dart';
import '../data/fsrs_repo.dart';

part 'study_state.dart';

class StudyCubit extends Cubit<StudyState> {
  StudyCubit({
    FsrsRepo? fsrsRepo,
    Random? random,
    Set<String>? initialCategories,
    bool initialFavoritesOnly = false,
    bool initialDueOnly = true,
    List<String>? initialCardIds,
  }) : _fsrsRepo = fsrsRepo ?? FsrsRepo(),
       _random = random ?? Random(),
       _initialCardIds = initialCardIds == null || initialCardIds.isEmpty
           ? const <String>{}
           : Set<String>.unmodifiable(initialCardIds),
       super(
         StudyState(
           selectedCategories: initialCategories ?? const {'All'},
           onlyFavorites: initialFavoritesOnly,
           onlyDue: initialDueOnly,
         ),
       );

  final FsrsRepo _fsrsRepo;
  final Random _random;
  final Set<String> _initialCardIds;
  List<CardModel> _allCards = const [];

  FsrsRepo get fsrsRepo => _fsrsRepo;

  void syncCards(List<CardModel> cards, {bool resetSession = false}) {
    _allCards = List<CardModel>.from(cards);
    final filtered = _applyFilters(_allCards);
    final nextIndex = resetSession
        ? 0
        : (filtered.isEmpty
              ? 0
              : state.currentIndex.clamp(0, filtered.length - 1));

    emit(
      state.copyWith(
        deck: filtered,
        currentIndex: nextIndex,
        isFlipped: resetSession ? false : state.isFlipped,
        showHint: resetSession ? false : state.showHint,
        sessionCompleted: resetSession ? false : state.sessionCompleted,
      ),
    );
  }

  List<CardModel> _applyFilters(List<CardModel> source) {
    final filterByCategory =
        state.selectedCategories.isNotEmpty &&
        !state.selectedCategories.contains('All');

    return source.where((card) {
      if (_initialCardIds.isNotEmpty && !_initialCardIds.contains(card.id)) {
        return false;
      }
      if (state.onlyFavorites && !(card.isFavorite ?? false)) return false;
      if (filterByCategory) {
        final cat = (card.category == null || card.category!.isEmpty)
            ? 'No Topic'
            : card.category!;
        if (!state.selectedCategories.contains(cat)) return false;
      }
      if (state.onlyDue && !_fsrsRepo.isDue(card.id)) return false;
      return true;
    }).toList();
  }

  void setCategories(Set<String> categories) {
    final next = categories.isEmpty ? {'All'} : Set<String>.from(categories);
    emit(state.copyWith(selectedCategories: next));
    syncCards(_allCards, resetSession: true);
  }

  void setFavoritesOnly(bool value) {
    emit(state.copyWith(onlyFavorites: value));
    syncCards(_allCards, resetSession: true);
  }

  void setDueOnly(bool value) {
    emit(state.copyWith(onlyDue: value));
    syncCards(_allCards, resetSession: true);
  }

  void resetFilters() {
    emit(
      state.copyWith(
        selectedCategories: const {'All'},
        onlyFavorites: false,
        onlyDue: false,
      ),
    );
    syncCards(_allCards, resetSession: true);
  }

  /// Actually shuffles the active study deck and resets back to the first card.
  void shuffleDeck() {
    if (state.deck.length < 2) return;
    final shuffled = List<CardModel>.from(state.deck)..shuffle(_random);
    emit(
      state.copyWith(
        deck: shuffled,
        currentIndex: 0,
        isFlipped: false,
        showHint: false,
        sessionCompleted: false,
      ),
    );
  }

  void setFlipped(bool value) {
    if (state.isFlipped == value) return;
    emit(state.copyWith(isFlipped: value));
  }

  void toggleHint() {
    emit(state.copyWith(showHint: !state.showHint));
  }

  void goNext() {
    if (state.deck.isEmpty) return;
    if (state.currentIndex + 1 >= state.deck.length) return;
    emit(
      state.copyWith(
        currentIndex: state.currentIndex + 1,
        isFlipped: false,
        showHint: false,
      ),
    );
  }

  void goPrevious() {
    if (state.currentIndex <= 0) return;
    emit(
      state.copyWith(
        currentIndex: state.currentIndex - 1,
        isFlipped: false,
        showHint: false,
      ),
    );
  }

  Future<void> rateCurrent(fsrs.Rating rating) async {
    final card = state.currentCard;
    if (card == null) return;

    final prevIndex = state.currentIndex;
    final result = await _fsrsRepo.reviewCard(card.id, rating);
    if (isClosed) return;

    final undo = StudyUndoEntry(
      cardId: card.id,
      previousFsrsMap: result.previous,
      previousIndex: prevIndex,
    );

    final nextReviewed = state.reviewedCount + 1;

    if (rating == fsrs.Rating.again) {
      // Re-queue card near the end of the current deck for active recall.
      final updatedDeck = List<CardModel>.from(state.deck);
      updatedDeck.removeAt(prevIndex);
      updatedDeck.add(card);
      emit(
        state.copyWith(
          deck: updatedDeck,
          currentIndex: prevIndex.clamp(0, updatedDeck.length - 1),
          isFlipped: false,
          showHint: false,
          reviewedCount: nextReviewed,
          lastUndo: undo,
        ),
      );
      return;
    }

    if (prevIndex + 1 >= state.deck.length) {
      emit(
        state.copyWith(
          isFlipped: false,
          showHint: false,
          reviewedCount: nextReviewed,
          lastUndo: undo,
          sessionCompleted: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        currentIndex: prevIndex + 1,
        isFlipped: false,
        showHint: false,
        reviewedCount: nextReviewed,
        lastUndo: undo,
      ),
    );
  }

  Future<void> undoLastRating() async {
    final undo = state.lastUndo;
    if (undo == null) return;

    await _fsrsRepo.restoreCard(undo.cardId, undo.previousFsrsMap);
    if (isClosed) return;

    final updatedDeck = _applyFilters(_allCards);
    final foundIndex = updatedDeck.indexWhere((c) => c.id == undo.cardId);
    final targetIndex = foundIndex >= 0
        ? foundIndex
        : undo.previousIndex.clamp(
            0,
            updatedDeck.isEmpty ? 0 : updatedDeck.length - 1,
          );

    emit(
      state.copyWith(
        deck: updatedDeck,
        currentIndex: targetIndex,
        isFlipped: false,
        showHint: false,
        reviewedCount: (state.reviewedCount - 1).clamp(0, 99999),
        clearUndo: true,
        sessionCompleted: false,
      ),
    );
  }

  void restartSession() {
    syncCards(_allCards, resetSession: true);
  }
}
