import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_cubit/app_cubit.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/helpers/snackbar_helper.dart';
import '../../../core/theming/app_sizes.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/theming/app_text_styles.dart';
import '../../../core/theming/app_theme_extension.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_section_header.dart';
import '../../cards/data/models/card_model.dart';
import '../../cards/data/repo/cards_repo.dart';
import '../../cards/logic/get_all_cards_cubit.dart';
import '../../study/data/fsrs_repo.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _importController = TextEditingController();
  final _fsrsRepo = FsrsRepo();
  bool _busy = false;

  @override
  void dispose() {
    _importController.dispose();
    super.dispose();
  }

  Future<void> _exportBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final cards = await CardsRepo().getAllCards();
      final payload = <String, dynamic>{
        'app': AppConstants.appName,
        'version': AppConstants.appVersion,
        'exported_at': DateTime.now().toUtc().toIso8601String(),
        'cards': cards.map(_cardToMap).toList(),
        'fsrs': _fsrsRepo.exportAll(),
      };
      const encoder = JsonEncoder.withIndent('  ');
      await Clipboard.setData(ClipboardData(text: encoder.convert(payload)));
      if (!mounted) return;
      SnackBarHelper.showSuccess(context, 'settings.export_copied'.tr());
    } catch (_) {
      if (!mounted) return;
      SnackBarHelper.showError(context, 'common.error_generic'.tr());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showImportDialog() async {
    _importController.clear();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'settings.import_title'.tr(),
          style: AppTextStyles.title(context),
        ),
        content: SizedBox(
          width: 420,
          child: TextField(
            controller: _importController,
            maxLines: 6,
            decoration: InputDecoration(hintText: 'settings.import_hint'.tr()),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('common.cancel'.tr()),
          ),
          FilledButton(
            onPressed: () {
              final raw = _importController.text;
              Navigator.of(dialogContext).pop();
              _processImport(raw);
            },
            child: Text('common.import'.tr()),
          ),
        ],
      ),
    );
  }

  Future<void> _processImport(String raw) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) throw const FormatException('Expected an object');
      final cardsRaw = decoded['cards'];
      final fsrsRaw = decoded['fsrs'];
      if (cardsRaw is! List || fsrsRaw is! Map) {
        throw const FormatException('Missing cards or fsrs');
      }
      final repo = CardsRepo();
      for (final item in cardsRaw) {
        final map = Map<String, dynamic>.from(item as Map);
        final card = _cardFromMap(map);
        await repo.saveCard(card);
      }
      await _fsrsRepo.importAll(Map<String, dynamic>.from(fsrsRaw));
      if (!mounted) return;
      context.read<GetAllCardsCubit>().fetchAllCards();
      SnackBarHelper.showSuccess(
        context,
        'settings.import_success'.tr(args: ['${cardsRaw.length}']),
      );
    } catch (_) {
      if (!mounted) return;
      SnackBarHelper.showError(context, 'settings.import_failed'.tr());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Map<String, dynamic> _cardToMap(CardModel c) => {
    'id': c.id,
    'category': c.category,
    'front': c.front,
    'hint': c.hint,
    'back': c.back,
    'isFavorite': c.isFavorite,
    'difficulty': c.difficulty,
    'createdAt': c.createdAt?.toUtc().toIso8601String(),
  };

  CardModel _cardFromMap(Map<String, dynamic> map) => CardModel(
    id: map['id'] as String,
    category: map['category'] as String?,
    front: map['front'] as String,
    hint: map['hint'] as String?,
    back: map['back'] as String,
    isFavorite: map['isFavorite'] as bool?,
    difficulty: map['difficulty'] as int?,
    createdAt: DateTime.tryParse(map['createdAt'] as String? ?? ''),
  );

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
                        Text(
                          'settings.export_subtitle'.tr(),
                          style: AppTextStyles.secondary(context),
                        ),
                        AppSpacing.vMd,
                        AppPrimaryButton(
                          label: 'settings.export_title'.tr(),
                          icon: CupertinoIcons.square_arrow_up,
                          height: AppSizes.buttonHeightSm,
                          isLoading: _busy,
                          onPressed: _exportBackup,
                        ),
                        AppSpacing.vSm,
                        AppSecondaryButton(
                          label: 'settings.import_title'.tr(),
                          icon: CupertinoIcons.square_arrow_down,
                          height: AppSizes.buttonHeightSm,
                          onPressed: _showImportDialog,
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
