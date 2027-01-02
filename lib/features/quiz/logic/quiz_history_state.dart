part of 'quiz_history_cubit.dart';

sealed class QuizHistoryState {
  const QuizHistoryState({
    required this.results,
    required this.streakDays,
  });

  final List<QuizResultModel> results;
  final int streakDays;

  QuizResultModel? get latestResult => results.isEmpty ? null : results.first;
}

final class QuizHistoryLoaded extends QuizHistoryState {
  const QuizHistoryLoaded({
    required super.results,
    required super.streakDays,
  });
}
