import 'package:flutter_bloc/flutter_bloc.dart';

import '../../study/data/fsrs_repo.dart';
import '../data/models/quiz_result_model.dart';
import '../data/repo/quiz_history_repo.dart';

part 'quiz_history_state.dart';

class QuizHistoryCubit extends Cubit<QuizHistoryState> {
  QuizHistoryCubit(this._repo, {FsrsRepo? fsrsRepo})
      : _fsrsRepo = fsrsRepo ?? FsrsRepo(),
        super(const QuizHistoryLoaded(results: [], streakDays: 0));

  final QuizHistoryRepo _repo;
  final FsrsRepo _fsrsRepo;

  void loadHistory() {
    final results = _repo.getAllResults();
    final streak = _calculateStreak(results);
    emit(QuizHistoryLoaded(results: results, streakDays: streak));
  }

  Future<void> saveResult(QuizResultModel result) async {
    await _repo.saveResult(result);
    await _fsrsRepo.recordActivityToday();
    loadHistory();
  }

  Future<void> deleteResult(String id) async {
    await _repo.deleteResult(id);
    loadHistory();
  }

  Future<void> clearAll() async {
    await _repo.clearAll();
    loadHistory();
  }

  int _calculateStreak(List<QuizResultModel> results) {
    final days = <DateTime>{};

    for (final r in results) {
      final d = r.timestamp;
      days.add(DateTime(d.year, d.month, d.day));
    }
    for (final d in _fsrsRepo.getReviewedDays()) {
      days.add(DateTime(d.year, d.month, d.day));
    }

    if (days.isEmpty) return 0;

    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!days.contains(cursor)) return 0;
    }

    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
