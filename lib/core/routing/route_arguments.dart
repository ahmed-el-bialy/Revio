import '../../features/cards/data/models/card_model.dart';
import '../../features/quiz/logic/quiz_cubit.dart';

class StudyRouteArgs {
  const StudyRouteArgs({
    this.initialCategory,
    this.favoritesOnly = false,
    this.dueOnly = true,
    this.cardIds = const [],
  });

  final String? initialCategory;
  final bool favoritesOnly;
  final bool dueOnly;
  final List<String> cardIds;
}

class QuizResultsArgs {
  const QuizResultsArgs({
    required this.totalQuestions,
    required this.correctCount,
    required this.wrongCount,
    required this.mode,
    required this.topics,
    this.missedCards = const [],
  });

  final int totalQuestions;
  final int correctCount;
  final int wrongCount;
  final QuizMode mode;
  final Set<String> topics;
  final List<CardModel> missedCards;
}
