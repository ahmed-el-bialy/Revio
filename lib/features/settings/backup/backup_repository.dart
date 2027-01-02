import 'backup_codec.dart';
import 'backup_data.dart';
import 'backup_store.dart';
import 'hive_backup_store.dart';

/// Coordinates verified export and atomic restore over a [BackupStore].
class BackupRepository {
  BackupRepository({BackupStore? store, BackupCodec? codec})
    : _store = store ?? const HiveBackupStore(),
      _codec = codec ?? const BackupCodec();

  final BackupStore _store;
  final BackupCodec _codec;

  Future<String> exportBackup({DateTime? nowUtc}) async {
    final data = await _store.read();
    return _codec.encode(data, nowUtc: nowUtc);
  }

  Future<RestoreReport> restoreBackup(
    String raw, {
    required RestoreMode mode,
  }) async {
    final data = _codec.decode(raw);
    final store = _store;
    final before = await store.read();
    final report = _buildReport(before, data, mode);

    try {
      await store.apply(data, mode);
    } catch (error) {
      try {
        await store.apply(before, RestoreMode.replace);
      } catch (rollbackError) {
        throw BackupException(
          BackupErrorCode.writeFailed,
          detail: 'apply failed: $error; rollback failed: $rollbackError',
        );
      }
      throw BackupException(
        BackupErrorCode.writeFailed,
        detail: error.toString(),
      );
    }
    return report;
  }

  RestoreReport _buildReport(
    BackupData before,
    BackupData data,
    RestoreMode mode,
  ) {
    final beforeCardIds = {for (final card in before.cards) card.id};
    final beforeCategoryKeys = {
      for (final category in before.customCategories) category.toLowerCase(),
    };
    final beforeHistoryIds = {
      for (final entry in before.quizHistory) entry['id'].toString(),
    };

    if (mode == RestoreMode.replace) {
      return RestoreReport(
        mode: mode,
        cardsImported: data.cards.length,
        cardsSkipped: 0,
        categoriesImported: data.customCategories.length,
        historyImported: data.quizHistory.length,
      );
    }

    final cardsImported = data.cards
        .where((card) => !beforeCardIds.contains(card.id))
        .length;
    final categoriesImported = data.customCategories
        .where(
          (category) => !beforeCategoryKeys.contains(category.toLowerCase()),
        )
        .length;
    final historyImported = data.quizHistory
        .where((entry) => !beforeHistoryIds.contains(entry['id'].toString()))
        .length;
    return RestoreReport(
      mode: mode,
      cardsImported: cardsImported,
      cardsSkipped: data.cards.length - cardsImported,
      categoriesImported: categoriesImported,
      historyImported: historyImported,
    );
  }
}
