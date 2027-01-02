import 'package:share_plus/share_plus.dart';

/// Abstracts the native share sheet so settings can be tested without plugins.
abstract interface class BackupShareGateway {
  Future<bool> shareBackup(String json, {required String subject});
}

class SystemBackupShareGateway implements BackupShareGateway {
  const SystemBackupShareGateway();

  @override
  Future<bool> shareBackup(String json, {required String subject}) async {
    final result = await SharePlus.instance.share(
      ShareParams(text: json, subject: subject),
    );
    return result.status == ShareResultStatus.success;
  }
}
