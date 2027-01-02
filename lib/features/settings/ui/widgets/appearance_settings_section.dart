import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_cubit/app_cubit.dart';
import '../../../../core/theming/app_spacing.dart';
import 'settings_label.dart';
import 'settings_section_card.dart';

/// Theme mode and language preferences.
///
/// Language changes are applied centrally by [LocaleTransition] after the cubit
/// persists the preference; this widget only owns the selection UI.
class AppearanceSettingsSection extends StatelessWidget {
  const AppearanceSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppCubit, AppState>(
      buildWhen: (previous, next) =>
          previous.themeMode != next.themeMode ||
          previous.languageMode != next.languageMode,
      builder: (context, state) {
        return SettingsSectionCard(
          title: 'settings.appearance'.tr(),
          children: [
            SettingsLabel(
              icon: CupertinoIcons.paintbrush,
              label: 'settings.theme'.tr(),
            ),
            AppSpacing.vSm,
            SegmentedButton<ThemeMode>(
              key: const ValueKey('theme_mode_selector'),
              showSelectedIcon: false,
              selected: {state.themeMode},
              onSelectionChanged: (selection) {
                context.read<AppCubit>().setThemeMode(selection.first);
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
            SettingsLabel(
              icon: CupertinoIcons.globe,
              label: 'settings.language'.tr(),
            ),
            AppSpacing.vSm,
            SegmentedButton<AppLanguageMode>(
              key: const ValueKey('language_mode_selector'),
              showSelectedIcon: false,
              selected: {state.languageMode},
              onSelectionChanged: (selection) {
                context.read<AppCubit>().setLanguageMode(selection.first);
              },
              segments: [
                ButtonSegment(
                  value: AppLanguageMode.system,
                  icon: const Icon(CupertinoIcons.device_phone_portrait),
                  label: Text('settings.lang_system'.tr()),
                ),
                ButtonSegment(
                  value: AppLanguageMode.english,
                  label: Text('settings.lang_en'.tr()),
                ),
                ButtonSegment(
                  value: AppLanguageMode.arabic,
                  label: Text('settings.lang_ar'.tr()),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
