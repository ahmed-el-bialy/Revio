import 'package:hive_ce/hive_ce.dart';

import '../../../core/constants/app_constants.dart';
import '../../cards/data/models/card_model.dart';
import '../../quiz/data/models/quiz_result_model.dart';
import 'backup_data.dart';
import 'backup_store.dart';

/// Hive-backed [BackupStore] that reads and writes all Revio user boxes.
class HiveBackupStore implements BackupStore {
  const HiveBackupStore({
    this.cardsBox,
    this.fsrsBox,
    this.customCategoriesBox,
    this.deletedCoreCategoriesBox,
    this.quizHistoryBox,
  });

  final Box<CardModel>? cardsBox;
  final Box<dynamic>? fsrsBox;
  final Box<String>? customCategoriesBox;
  final Box<String>? deletedCoreCategoriesBox;
  final Box<dynamic>? quizHistoryBox;

  static const String _reviewedDaysKey = '__reviewed_days__';
  static const String _todayCountPrefix = '__today_count_';

  Box<CardModel> get _cards =>
      cardsBox ?? Hive.box<CardModel>(AppConstants.cardsBox);
  Box<dynamic> get _fsrs =>
      fsrsBox ?? Hive.box<dynamic>(AppConstants.fsrsCardsBox);
  Box<String> get _custom =>
      customCategoriesBox ?? Hive.box<String>(AppConstants.customCategoriesBox);
  Box<String> get _deleted =>
      deletedCoreCategoriesBox ??
      Hive.box<String>(AppConstants.deletedCoreCategoriesBox);
  Box<dynamic> get _history =>
      quizHistoryBox ?? Hive.box<dynamic>(AppConstants.quizHistoryBox);

  @override
  Future<BackupData> read() async {
    final cards = _cards.values.toList()..sort((a, b) => a.id.compareTo(b.id));
    final fsrs = <String, dynamic>{};
    for (final key in _fsrs.keys) {
      fsrs[key.toString()] = _deepCopy(_fsrs.get(key));
    }
    final custom = _custom.values.toList()..sort();
    final deleted =
        _deleted.values
            .where((category) => category.toLowerCase() != 'no topic')
            .toList()
          ..sort();
    final history = <Map<String, dynamic>>[];
    for (final raw in _history.values) {
      if (raw is Map) {
        history.add(
          QuizResultModel.fromMap(Map<dynamic, dynamic>.from(raw)).toMap(),
        );
      }
    }
    history.sort(
      (a, b) =>
          (a['id']?.toString() ?? '').compareTo(b['id']?.toString() ?? ''),
    );

    return BackupData(
      cards: cards,
      fsrsState: fsrs,
      customCategories: custom,
      deletedCoreCategories: deleted,
      quizHistory: history,
    );
  }

  @override
  Future<void> apply(BackupData data, RestoreMode mode) async {
    if (mode == RestoreMode.replace) {
      await _replace(data);
    } else {
      await _merge(data);
    }
  }

  Future<void> _replace(BackupData data) async {
    await _cards.clear();
    await _fsrs.clear();
    await _custom.clear();
    await _deleted.clear();
    await _history.clear();

    await _cards.putAll({for (final card in data.cards) card.id: card});
    for (final entry in data.fsrsState.entries) {
      await _fsrs.put(entry.key, _deepCopy(entry.value));
    }
    await _custom.addAll(data.customCategories);
    await _deleted.addAll(
      data.deletedCoreCategories.where(
        (category) => category.toLowerCase() != 'no topic',
      ),
    );
    await _history.putAll({
      for (final entry in data.quizHistory) entry['id'].toString(): entry,
    });
  }

  Future<void> _merge(BackupData data) async {
    for (final card in data.cards) {
      if (!_cards.containsKey(card.id)) {
        await _cards.put(card.id, card);
      }
    }
    for (final entry in data.fsrsState.entries) {
      final key = entry.key;
      if (key == _reviewedDaysKey) {
        await _mergeReviewedDays(entry.value);
      } else if (key.startsWith(_todayCountPrefix)) {
        final incoming = entry.value;
        final existing = _fsrs.get(key);
        if (incoming is int && (existing is! int || incoming > existing)) {
          await _fsrs.put(key, incoming);
        }
      } else if (!_fsrs.containsKey(key)) {
        await _fsrs.put(key, _deepCopy(entry.value));
      }
    }
    final existingCustom = _custom.values
        .map((category) => category.toLowerCase())
        .toSet();
    for (final category in data.customCategories) {
      if (existingCustom.add(category.toLowerCase())) {
        await _custom.add(category);
      }
    }
    final existingDeleted = _deleted.values
        .map((category) => category.toLowerCase())
        .toSet();
    for (final category in data.deletedCoreCategories) {
      if (category.toLowerCase() == 'no topic') continue;
      if (existingDeleted.add(category.toLowerCase())) {
        await _deleted.add(category);
      }
    }
    for (final entry in data.quizHistory) {
      final id = entry['id'].toString();
      if (!_history.containsKey(id)) {
        await _history.put(id, Map<String, dynamic>.from(entry));
      }
    }
  }

  Future<void> _mergeReviewedDays(Object? incoming) async {
    if (incoming is! List) return;
    final existing = _fsrs.get(_reviewedDaysKey);
    final days = <String>{};
    if (existing is List) {
      for (final day in existing) {
        days.add(day.toString());
      }
    }
    for (final day in incoming) {
      days.add(day.toString());
    }
    final sorted = days.toList()..sort();
    await _fsrs.put(_reviewedDaysKey, sorted);
  }

  Object? _deepCopy(Object? value) {
    if (value is Map) {
      return <String, dynamic>{
        for (final entry in value.entries)
          entry.key.toString(): _deepCopy(entry.value),
      };
    }
    if (value is List) return value.map(_deepCopy).toList();
    return value;
  }
}
