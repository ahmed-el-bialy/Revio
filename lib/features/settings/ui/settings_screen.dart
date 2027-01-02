import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_cubit/app_cubit.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theming/app_sizes.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/theming/app_text_styles.dart';
import '../../../core/theming/app_theme_extension.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_section_header.dart';
import '../../cards/logic/get_all_cards_cubit.dart';
import '../../quiz/logic/quiz_history_cubit.dart';
import '../backup/backup_repository.dart';
import '../backup/backup_share_gateway.dart';
import 'widgets/backup_actions_card.dart';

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
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(title: Text('settings.title'.tr())),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: BlocBuilder<AppCubit, AppState>(
              builder: (context, appState) {
                return ListView(
                  padding: EdgeInsetsDirectional.all(AppSizes.pagePadding),
                  children: [
                    _SectionCard(
                      title: 'settings.appearance'.tr(),
                      children: [
                        _SettingLabel(
                          icon: CupertinoIcons.paintbrush,
                          label: 'settings.theme'.tr(),
                        ),
                        AppSpacing.vSm,
                        SegmentedButton<ThemeMode>(
                          showSelectedIcon: false,
                          selected: {appState.themeMode},
                          onSelectionChanged: (selection) {
                            context.read<AppCubit>().setThemeMode(
                              selection.first,
                            );
                          },
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: const Icon(CupertinoIcons.device_laptop),
                              label: Text('settings.theme_system'.tr()),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: const Icon(CupertinoIcons.sun_max),
                              label: Text('settings.theme_light'.tr()),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: const Icon(CupertinoIcons.moon),
                              label: Text('settings.theme_dark'.tr()),
                            ),
                          ],
                        ),
                        AppSpacing.vLg,
                        _SettingLabel(
                          icon: CupertinoIcons.globe,
                          label: 'settings.language'.tr(),
                        ),
                        AppSpacing.vSm,
                        SegmentedButton<String>(
                          showSelectedIcon: false,
                          selected: {context.locale.languageCode},
                          onSelectionChanged: (selection) {
                            context.setLocale(Locale(selection.first));
                          },
                          segments: [
                            ButtonSegment(
                              value: 'en',
                              label: Text('settings.lang_en'.tr()),
                            ),
                            ButtonSegment(
                              value: 'ar',
                              label: Text('settings.lang_ar'.tr()),
                            ),
                          ],
                        ),
                      ],
                    ),
                    AppSpacing.vLg,
                    _SectionCard(
                      title: 'home.daily_goal'.tr(),
                      children: [
                        _SettingLabel(
                          icon: CupertinoIcons.flag,
                          label: 'home.daily_goal'.tr(),
                        ),
                        AppSpacing.vSm,
                        SegmentedButton<int>(
                          showSelectedIcon: false,
                          selected: {appState.dailyGoal},
                          onSelectionChanged: (selection) {
                            context.read<AppCubit>().setDailyGoal(
                              selection.first,
                            );
                          },
                          segments: [
                            for (final goal in AppConstants.dailyGoalOptions)
                              ButtonSegment(value: goal, label: Text('$goal')),
                          ],
                        ),
                      ],
                    ),
                    AppSpacing.vLg,
                    _SectionCard(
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
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'settings.about'.tr(),
                            style: AppTextStyles.title(context),
                          ),
                          AppSpacing.vMd,
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'settings.version'.tr(),
                                  style: AppTextStyles.secondary(context),
                                ),
                              ),
                              Text(
                                AppConstants.appVersion,
                                style: AppTextStyles.body(
                                  context,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          AppSpacing.vSm,
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'settings.engine'.tr(),
                                  style: AppTextStyles.secondary(context),
                                ),
                              ),
                              Text(
                                'settings.engine_value'.tr(),
                                style: AppTextStyles.caption(context),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.vXxl,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(title: title),
          AppSpacing.vMd,
          ...children,
        ],
      ),
    );
  }
}

class _SettingLabel extends StatelessWidget {
  const _SettingLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Icon(icon, size: AppSizes.iconSm, color: colors.textSecondary),
        AppSpacing.hSm,
        Text(label, style: AppTextStyles.body(context)),
      ],
    );
  }
}
