import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
  final TextEditingController _importCtrl = TextEditingController();

  @override
  void dispose() {
    _importCtrl.dispose();
    super.dispose();
  }

  Future<void> _exportBackup() async {
    final cardsRepo = CardsRepo();
    final cards = await cardsRepo.getAllCards();
    final fsrsRepo = FsrsRepo();
    final fsrsData = fsrsRepo.exportAll();

    final payload = {
      'app': AppConstants.appName,
      'version': AppConstants.appVersion,
      'exported_at': DateTime.now().toIso8601String(),
      'cards': cards
          .map(
            (c) => {
              'id': c.id,
              'category': c.category,
              'front': c.front,
              'hint': c.hint,
              'back': c.back,
              'isFavorite': c.isFavorite,
              'difficulty': c.difficulty,
              'createdAt': c.createdAt?.toIso8601String(),
            },
          )
          .toList(),
      'fsrs': fsrsData,
    };

    final jsonStr = const JsonEncoder.withIndent('  ').convert(payload);
    await Clipboard.setData(ClipboardData(text: jsonStr));

    if (mounted) {
      SnackBarHelper.showSuccess(context, 'settings.export_copied'.tr());
    }
  }

  Future<void> _showImportDialog() async {
    _importCtrl.clear();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('settings.import_title'.tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'settings.import_subtitle'.tr(),
              style: AppTextStyles.secondary(ctx),
            ),
            AppSpacing.vMd,
            TextField(
              controller: _importCtrl,
              maxLines: 5,
              style: AppTextStyles.body(ctx),
              decoration: InputDecoration(
                hintText: 'settings.import_hint'.tr(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('common.cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('common.import'.tr()),
          ),
        ],
      ),
    );

    if (ok == true && mounted) {
      await _processImport(_importCtrl.text.trim());
    }
  }

  Future<void> _processImport(String rawJson) async {
    if (rawJson.isEmpty) return;
    try {
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      final rawCards = decoded['cards'] as List<dynamic>?;
      if (rawCards == null) throw const FormatException();

      final cardsRepo = CardsRepo();
      var importedCount = 0;
      for (final item in rawCards) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final card = CardModel(
          id:
              map['id']?.toString() ??
              DateTime.now().microsecondsSinceEpoch.toString(),
          category: map['category']?.toString(),
          front: map['front']?.toString() ?? '',
          hint: map['hint']?.toString(),
          back: map['back']?.toString() ?? '',
          isFavorite: map['isFavorite'] == true,
          difficulty: (map['difficulty'] as num?)?.toInt() ?? 0,
          createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? ''),
        );
        await cardsRepo.saveCard(card);
        importedCount++;
      }

      final rawFsrs = decoded['fsrs'];
      if (rawFsrs is Map) {
        await FsrsRepo().importAll(Map<String, dynamic>.from(rawFsrs));
      }

      if (mounted) {
        context.read<GetAllCardsCubit>().fetchAllCards();
        SnackBarHelper.showSuccess(
          context,
          'settings.import_success'.tr(args: ['$importedCount']),
        );
      }
    } catch (_) {
      if (mounted) {
        SnackBarHelper.showError(context, 'settings.import_failed'.tr());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final currentLocale = context.locale;

    return Scaffold(
      appBar: AppBar(
        title: Text('settings.title'.tr(), style: AppTextStyles.title(context)),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSizes.pagePadding,
                8.h,
                AppSizes.pagePadding,
                24.h,
              ),
              children: [
                AppSectionHeader(title: 'settings.appearance'.tr()),
                AppSpacing.vSm,
                BlocBuilder<AppCubit, AppState>(
                  builder: (context, appState) {
                    final isDark = appState.themeMode == ThemeMode.dark;
                    return AppCard(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isDark
                                ? CupertinoIcons.moon_fill
                                : CupertinoIcons.sun_max_fill,
                            size: AppSizes.iconMd,
                            color: colors.accent,
                          ),
                          AppSpacing.hMd,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'settings.theme'.tr(),
                                  style: AppTextStyles.subtitle(context),
                                ),
                                Text(
                                  isDark
                                      ? 'settings.theme_dark'.tr()
                                      : 'settings.theme_light'.tr(),
                                  style: AppTextStyles.caption(context),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: isDark,
                            activeThumbColor: colors.accent,
                            activeTrackColor: colors.accentSoft,
                            onChanged: (_) {
                              context.read<AppCubit>().toggleTheme();
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
                AppSpacing.vLg,
                AppSectionHeader(title: 'settings.language'.tr()),
                AppSpacing.vSm,
                AppCard(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        CupertinoIcons.globe,
                        size: AppSizes.iconMd,
                        color: colors.accent,
                      ),
                      AppSpacing.hMd,
                      Expanded(
                        child: Text(
                          currentLocale.languageCode == 'ar'
                              ? 'settings.lang_ar'.tr()
                              : 'settings.lang_en'.tr(),
                          style: AppTextStyles.subtitle(context),
                        ),
                      ),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'en', label: Text('EN')),
                          ButtonSegment(value: 'ar', label: Text('عربي')),
                        ],
                        selected: {currentLocale.languageCode},
                        onSelectionChanged: (selected) {
                          final code = selected.first;
                          context.setLocale(Locale(code));
                        },
                      ),
                    ],
                  ),
                ),
                AppSpacing.vLg,
                AppSectionHeader(title: 'settings.data'.tr()),
                AppSpacing.vSm,
                AppCard(
                  padding: EdgeInsetsDirectional.all(16.w),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            CupertinoIcons.doc_on_clipboard,
                            size: AppSizes.iconMd,
                            color: colors.accent,
                          ),
                          AppSpacing.hMd,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'settings.export_title'.tr(),
                                  style: AppTextStyles.subtitle(context),
                                ),
                                Text(
                                  'settings.export_subtitle'.tr(),
                                  style: AppTextStyles.caption(context),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.vMd,
                      AppSecondaryButton(
                        label: 'common.copy'.tr(),
                        icon: CupertinoIcons.doc_on_doc,
                        onPressed: _exportBackup,
                      ),
                      AppSpacing.vLg,
                      Divider(color: colors.hairline),
                      AppSpacing.vLg,
                      Row(
                        children: [
                          Icon(
                            CupertinoIcons.arrow_down_doc,
                            size: AppSizes.iconMd,
                            color: colors.accent,
                          ),
                          AppSpacing.hMd,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'settings.import_title'.tr(),
                                  style: AppTextStyles.subtitle(context),
                                ),
                                Text(
                                  'settings.import_subtitle'.tr(),
                                  style: AppTextStyles.caption(context),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.vMd,
                      AppSecondaryButton(
                        label: 'common.import'.tr(),
                        icon: CupertinoIcons.arrow_down_square,
                        onPressed: _showImportDialog,
                      ),
                    ],
                  ),
                ),
                AppSpacing.vLg,
                AppSectionHeader(title: 'settings.about'.tr()),
                AppSpacing.vSm,
                AppCard(
                  padding: EdgeInsetsDirectional.all(16.w),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'settings.version'.tr(),
                            style: AppTextStyles.body(context),
                          ),
                          Text(
                            AppConstants.appVersion,
                            style: AppTextStyles.caption(
                              context,
                              color: colors.accent,
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.vSm,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'settings.engine'.tr(),
                            style: AppTextStyles.body(context),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
