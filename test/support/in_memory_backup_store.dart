import 'package:revio/features/settings/backup/backup_data.dart';
import 'package:revio/features/settings/backup/backup_store.dart';

class InMemoryBackupStore implements BackupStore {
  InMemoryBackupStore(this.data);

  BackupData data;
  int readCount = 0;
  int applyCount = 0;

  @override
  Future<BackupData> read() async {
    readCount++;
    return data;
  }

  @override
  Future<void> apply(BackupData incoming, RestoreMode mode) async {
    applyCount++;
    if (mode == RestoreMode.replace) {
      data = incoming;
      return;
    }

    final cardsById = {for (final card in data.cards) card.id: card};
    for (final card in incoming.cards) {
      cardsById.putIfAbsent(card.id, () => card);
    }

    final fsrs = Map<String, dynamic>.from(data.fsrsState);
    for (final entry in incoming.fsrsState.entries) {
      if (entry.key == '__reviewed_days__') {
        final existing = (fsrs[entry.key] as List?) ?? const [];
        final merged = <String>{
          ...existing.map((e) => e.toString()),
          ...(entry.value as List? ?? const []).map((e) => e.toString()),
        }.toList()..sort();
        fsrs[entry.key] = merged;
      } else if (entry.key.startsWith('__today_count_')) {
        final current = fsrs[entry.key];
        if (entry.value is int &&
            (current is! int || (entry.value as int) > current)) {
          fsrs[entry.key] = entry.value;
        }
      } else {
        fsrs.putIfAbsent(entry.key, () => entry.value);
      }
    }

    final custom = [...data.customCategories];
    final customKeys = custom.map((c) => c.toLowerCase()).toSet();
    for (final category in incoming.customCategories) {
      if (customKeys.add(category.toLowerCase())) custom.add(category);
    }
    final deleted = [...data.deletedCoreCategories];
    final deletedKeys = deleted.map((c) => c.toLowerCase()).toSet();
    for (final category in incoming.deletedCoreCategories) {
      if (category.toLowerCase() == 'no topic') continue;
      if (deletedKeys.add(category.toLowerCase())) deleted.add(category);
    }

    final historyById = {
      for (final entry in data.quizHistory) entry['id'].toString(): entry,
    };
    for (final entry in incoming.quizHistory) {
      historyById.putIfAbsent(entry['id'].toString(), () => entry);
    }

    data = BackupData(
      cards: cardsById.values.toList(),
      fsrsState: fsrs,
      customCategories: custom,
      deletedCoreCategories: deleted,
      quizHistory: historyById.values.toList(),
    );
  }
}

class FailingApplyBackupStore extends InMemoryBackupStore {
  FailingApplyBackupStore(super.data, {this.failRollback = false});

  bool failNextApply = true;
  bool failRollback;

  @override
  Future<void> apply(BackupData incoming, RestoreMode mode) async {
    if (failNextApply && mode == RestoreMode.merge) {
      failNextApply = false;
      // Simulate a partial write before the failure.
      data = BackupData(
        cards: [...data.cards, ...incoming.cards],
        fsrsState: data.fsrsState,
        customCategories: data.customCategories,
        deletedCoreCategories: data.deletedCoreCategories,
        quizHistory: data.quizHistory,
      );
      throw StateError('disk full');
    }
    if (failRollback && mode == RestoreMode.replace) {
      throw StateError('rollback failed');
    }
    return super.apply(incoming, mode);
  }
}
