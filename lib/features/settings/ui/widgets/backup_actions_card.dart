import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/helpers/snackbar_helper.dart';
import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../backup/backup_codec.dart';
import '../../backup/backup_repository.dart';
import '../../backup/backup_share_gateway.dart';
import '../../backup/backup_store.dart';

/// Data section with copy, native share, and verified restore actions.
class BackupActionsCard extends StatefulWidget {
  const BackupActionsCard({
    super.key,
    required this.repository,
    required this.shareGateway,
    this.onRestored,
  });

  final BackupRepository repository;
  final BackupShareGateway shareGateway;
  final ValueChanged<RestoreReport>? onRestored;

  @override
  State<BackupActionsCard> createState() => _BackupActionsCardState();
}

class _BackupActionsCardState extends State<BackupActionsCard> {
  bool _busy = false;

  Future<void> _copyBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final json = await widget.repository.exportBackup();
      await Clipboard.setData(ClipboardData(text: json));
      if (!mounted) return;
      SnackBarHelper.showSuccess(context, 'settings.export_copied'.tr());
    } catch (_) {
      if (!mounted) return;
      SnackBarHelper.showError(context, 'common.error_generic'.tr());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final json = await widget.repository.exportBackup();
      final shared = await widget.shareGateway.shareBackup(
        json,
        subject: 'settings.share_subject'.tr(),
      );
      if (!mounted) return;
      if (shared) {
        SnackBarHelper.showSuccess(context, 'settings.share_success'.tr());
      }
    } catch (_) {
      if (!mounted) return;
      SnackBarHelper.showError(context, 'common.error_generic'.tr());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openImportDialog() async {
    if (_busy) return;
    final request = await showDialog<_ImportRequest>(
      context: context,
      builder: (_) => const _ImportBackupDialog(),
    );
    if (request == null || !mounted) return;
    await _restore(request);
  }

  Future<void> _restore(_ImportRequest request) async {
    setState(() => _busy = true);
    try {
      final report = await widget.repository.restoreBackup(
        request.rawJson,
        mode: request.mode,
      );
      if (!mounted) return;
      widget.onRestored?.call(report);
      SnackBarHelper.showSuccess(
        context,
        'settings.restore_report'.tr(
          args: [
            '${report.cardsImported}',
            '${report.cardsSkipped}',
            '${report.categoriesImported}',
            '${report.historyImported}',
          ],
        ),
      );
    } on BackupException catch (error) {
      if (!mounted) return;
      SnackBarHelper.showError(context, _backupErrorMessage(error.code));
    } catch (_) {
      if (!mounted) return;
      SnackBarHelper.showError(context, 'common.error_generic'.tr());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _backupErrorMessage(BackupErrorCode code) {
    return switch (code) {
      BackupErrorCode.unreadable => 'settings.backup_error_unreadable'.tr(),
      BackupErrorCode.notOurFormat => 'settings.backup_error_not_ours'.tr(),
      BackupErrorCode.unsupportedFormatVersion =>
        'settings.backup_error_unsupported_version'.tr(),
      BackupErrorCode.corrupt => 'settings.backup_error_corrupt'.tr(),
      BackupErrorCode.newerThanApp =>
        'settings.backup_error_newer_version'.tr(),
      BackupErrorCode.malformedPayload =>
        'settings.backup_error_malformed'.tr(),
      BackupErrorCode.writeFailed => 'settings.backup_error_write_failed'.tr(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'settings.export_subtitle'.tr(),
          style: AppTextStyles.secondary(context),
        ),
        AppSpacing.vMd,
        AppPrimaryButton(
          label: 'settings.copy_backup'.tr(),
          icon: CupertinoIcons.doc_on_doc,
          height: AppSizes.buttonHeightSm,
          isLoading: _busy,
          onPressed: _copyBackup,
        ),
        AppSpacing.vSm,
        AppSecondaryButton(
          label: 'settings.share_backup'.tr(),
          icon: CupertinoIcons.share,
          height: AppSizes.buttonHeightSm,
          onPressed: _shareBackup,
        ),
        AppSpacing.vMd,
        Container(
          padding: EdgeInsetsDirectional.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colors.accentSoft,
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                CupertinoIcons.info_circle,
                size: AppSizes.iconSm,
                color: colors.accent,
              ),
              AppSpacing.hSm,
              Expanded(
                child: Text(
                  'settings.import_subtitle'.tr(),
                  style: AppTextStyles.caption(
                    context,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        AppSpacing.vSm,
        AppSecondaryButton(
          label: 'settings.import_title'.tr(),
          icon: CupertinoIcons.square_arrow_down,
          height: AppSizes.buttonHeightSm,
          onPressed: _openImportDialog,
        ),
      ],
    );
  }
}

class _ImportRequest {
  const _ImportRequest(this.rawJson, this.mode);

  final String rawJson;
  final RestoreMode mode;
}

class _ImportBackupDialog extends StatefulWidget {
  const _ImportBackupDialog();

  @override
  State<_ImportBackupDialog> createState() => _ImportBackupDialogState();
}

class _ImportBackupDialogState extends State<_ImportBackupDialog> {
  final _controller = TextEditingController();
  RestoreMode _mode = RestoreMode.merge;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AlertDialog(
      title: Text(
        'settings.import_title'.tr(),
        style: AppTextStyles.title(context),
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: 'settings.import_hint'.tr(),
                ),
              ),
              AppSpacing.vMd,
              Text(
                'settings.restore_mode'.tr(),
                style: AppTextStyles.subtitle(context),
              ),
              AppSpacing.vSm,
              SegmentedButton<RestoreMode>(
                showSelectedIcon: false,
                selected: {_mode},
                onSelectionChanged: (selection) {
                  setState(() => _mode = selection.first);
                },
                segments: [
                  ButtonSegment(
                    value: RestoreMode.merge,
                    label: Text('settings.restore_mode_merge'.tr()),
                  ),
                  ButtonSegment(
                    value: RestoreMode.replace,
                    label: Text('settings.restore_mode_replace'.tr()),
                  ),
                ],
              ),
              AppSpacing.vSm,
              Text(
                _mode == RestoreMode.merge
                    ? 'settings.restore_mode_merge_desc'.tr()
                    : 'settings.restore_mode_replace_desc'.tr(),
                style: AppTextStyles.caption(
                  context,
                  color: _mode == RestoreMode.replace
                      ? colors.error
                      : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('common.cancel'.tr()),
        ),
        FilledButton(
          onPressed: () {
            final raw = _controller.text.trim();
            if (raw.isEmpty) return;
            Navigator.of(context).pop(_ImportRequest(raw, _mode));
          },
          child: Text('common.import'.tr()),
        ),
      ],
    );
  }
}
