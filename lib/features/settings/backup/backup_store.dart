import 'backup_data.dart';

enum RestoreMode { merge, replace }

class RestoreReport {
  const RestoreReport({
    required this.mode,
    required this.cardsImported,
    required this.cardsSkipped,
    required this.categoriesImported,
    required this.historyImported,
  });

  final RestoreMode mode;
  final int cardsImported;
  final int cardsSkipped;
  final int categoriesImported;
  final int historyImported;
}

abstract interface class BackupStore {
  Future<BackupData> read();

  Future<void> apply(BackupData data, RestoreMode mode);
}
