import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:hive_ce/hive_ce.dart';

import '../../../core/constants/app_constants.dart';
import '../../cards/data/models/card_model.dart';

/// Persists FSRS-6 spaced repetition scheduling state in a dedicated Hive box
/// (`fsrs_cards_box`) keyed by [CardModel.id], so existing Hive schemas remain
/// unchanged and 100% backwards-compatible.
class FsrsRepo {
  FsrsRepo({Box<dynamic>? box})
      : _injectedBox = box,
        _scheduler = fsrs.Scheduler(
          desiredRetention: 0.9,
          maximumInterval: 36500,
          enableFuzzing: true,
        );

  static const String _reviewedDaysKey = '__reviewed_days__';

  final Box<dynamic>? _injectedBox;
  final fsrs.Scheduler _scheduler;

  Box<dynamic>? get _box {
    if (_injectedBox != null) return _injectedBox;
    if (Hive.isBoxOpen(AppConstants.fsrsCardsBox)) {
      return Hive.box<dynamic>(AppConstants.fsrsCardsBox);
    }
    return null;
  }

  int _intIdFor(String cardId) => cardId.hashCode & 0x7fffffff;

  /// Returns the saved FSRS card state for [cardId], or `null` if never reviewed.
  fsrs.Card? getFsrsCard(String cardId) {
    final raw = _box?.get(cardId);
    if (raw is! Map) return null;
    try {
      return fsrs.Card.fromMap(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null;
    }
  }

  /// Whether [cardId] is new or due for review at [now].
  bool isDue(String cardId, {DateTime? now}) {
    final card = getFsrsCard(cardId);
    if (card == null) return true;
    final ref = (now ?? DateTime.now()).toUtc();
    return !card.due.isAfter(ref);
  }

  /// Counts how many cards in [cards] are currently due (including new cards).
  int countDue(List<CardModel> cards, {DateTime? now}) {
    final ref = (now ?? DateTime.now()).toUtc();
    var count = 0;
    for (final c in cards) {
      if (isDue(c.id, now: ref)) count++;
    }
    return count;
  }

  /// Applies [rating] to [cardId], persists the updated card, and returns the
  /// previous raw map (for undo support) along with the updated FSRS card.
  Future<({Map<String, dynamic>? previous, fsrs.Card updated})> reviewCard(
    String cardId,
    fsrs.Rating rating, {
    DateTime? now,
  }) async {
    final reviewTime = (now ?? DateTime.now()).toUtc();
    final existing = getFsrsCard(cardId);
    final previousMap = existing?.toMap();
    final current = existing ?? fsrs.Card(cardId: _intIdFor(cardId));

    final result = _scheduler.reviewCard(
      current,
      rating,
      reviewDateTime: reviewTime,
    );

    final box = _box;
    if (box != null) {
      await box.put(cardId, result.card.toMap());
    }
    await recordActivityToday(now: reviewTime.toLocal());
    await incrementTodayReviewCount(now: reviewTime.toLocal());

    return (previous: previousMap, updated: result.card);
  }

  /// Restores a previously saved raw FSRS map (or deletes it if card was new).
  Future<void> restoreCard(String cardId, Map<String, dynamic>? previous) async {
    final box = _box;
    if (box == null) return;
    if (previous == null) {
      await box.delete(cardId);
    } else {
      await box.put(cardId, previous);
    }
  }

  /// Deletes FSRS schedule when a card is removed from the library.
  Future<void> deleteSchedule(String cardId) async {
    await _box?.delete(cardId);
  }

  /// Computes a short human-readable interval preview (e.g., `10m`, `1d`, `4d`).
  String previewInterval(String cardId, fsrs.Rating rating, {DateTime? now}) {
    final ref = (now ?? DateTime.now()).toUtc();
    final current = getFsrsCard(cardId) ?? fsrs.Card(cardId: _intIdFor(cardId));
    final preview = _scheduler.reviewCard(
      current,
      rating,
      reviewDateTime: ref,
    );
    final diff = preview.card.due.difference(ref);
    if (diff.inMinutes < 60) {
      final mins = diff.inMinutes.clamp(1, 59);
      return '${mins}m';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}h';
    }
    if (diff.inDays < 30) {
      return '${diff.inDays}d';
    }
    final months = (diff.inDays / 30).round();
    return '${months}mo';
  }

  static const String _todayCountPrefix = '__today_count_';

  Future<void> incrementTodayReviewCount({DateTime? now}) async {
    final box = _box;
    if (box == null) return;
    final date = now ?? DateTime.now();
    final dateKey = '${date.year}-${date.month}-${date.day}';
    final key = '$_todayCountPrefix$dateKey';
    final current = (box.get(key) as int?) ?? 0;
    await box.put(key, current + 1);
  }

  int getTodayReviewCount({DateTime? now}) {
    final box = _box;
    if (box == null) return 0;
    final date = now ?? DateTime.now();
    final dateKey = '${date.year}-${date.month}-${date.day}';
    final key = '$_todayCountPrefix$dateKey';
    return (box.get(key) as int?) ?? 0;
  }

  Future<void> recordActivityToday({DateTime? now}) async {
    final box = _box;
    if (box == null) return;
    final date = now ?? DateTime.now();
    final key =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final raw = box.get(_reviewedDaysKey);
    final list = raw is List ? raw.map((e) => e.toString()).toSet() : <String>{};
    if (list.add(key)) {
      await box.put(_reviewedDaysKey, list.toList()..sort());
    }
  }

  List<DateTime> getReviewedDays() {
    final raw = _box?.get(_reviewedDaysKey);
    if (raw is! List) return [];
    return raw
        .map((e) => DateTime.tryParse(e.toString()))
        .whereType<DateTime>()
        .toList();
  }

  Map<String, Map<String, dynamic>> exportAll() {
    final box = _box;
    if (box == null) return {};
    final out = <String, Map<String, dynamic>>{};
    for (final key in box.keys) {
      final k = key.toString();
      if (k == _reviewedDaysKey) continue;
      final val = box.get(key);
      if (val is Map) {
        out[k] = Map<String, dynamic>.from(val);
      }
    }
    return out;
  }

  Future<void> importAll(Map<String, dynamic> entries) async {
    final box = _box;
    if (box == null) return;
    for (final entry in entries.entries) {
      if (entry.value is Map) {
        await box.put(entry.key, Map<String, dynamic>.from(entry.value as Map));
      }
    }
  }
}
