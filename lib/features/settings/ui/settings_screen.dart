import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theming/app_sizes.dart';
import '../../../core/theming/app_spacing.dart';
import '../../cards/logic/get_all_cards_cubit.dart';
import '../../quiz/logic/quiz_history_cubit.dart';
import '../backup/backup_repository.dart';
import '../backup/backup_share_gateway.dart';
import 'widgets/about_settings_section.dart';
import 'widgets/appearance_settings_section.dart';
import 'widgets/backup_actions_card.dart';
import 'widgets/daily_goal_settings_section.dart';
import 'widgets/settings_section_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.backupRepository, this.shareGateway});

  final BackupRepository? backupRepository;
  final BackupShareGateway? shareGateway;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final BackupRepository _backupRepository =
      widget.backupRepository ?? BackupRepository();
  late final BackupShareGateway _shareGateway =
      widget.shareGateway ?? const SystemBackupShareGateway();

  void _onRestored() {
    if (!mounted) return;
    try {
      context.read<GetAllCardsCubit>().fetchAllCards();
    } on Exception catch (_) {
      // Settings can be rendered standalone in tests without the cards cubit.
    }
    try {
      context.read<QuizHistoryCubit>().loadHistory();
    } on Exception catch (_) {
      // Settings can be rendered standalone in tests without the history cubit.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('settings.title'.tr())),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: ListView(
              padding: EdgeInsetsDirectional.all(AppSizes.pagePadding),
              children: [
                const AppearanceSettingsSection(),
                AppSpacing.vLg,
                const DailyGoalSettingsSection(),
                AppSpacing.vLg,
                SettingsSectionCard(
                  title: 'settings.data'.tr(),
                  children: [
                    BackupActionsCard(
                      repository: _backupRepository,
                      shareGateway: _shareGateway,
                      onRestored: (_) => _onRestored(),
                    ),
                  ],
                ),
                AppSpacing.vLg,
                const AboutSettingsSection(),
                AppSpacing.vXxl,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
