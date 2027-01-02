import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revio/core/app_cubit/app_cubit.dart';
import 'package:revio/features/settings/ui/settings_screen.dart';

import 'support/test_app.dart';

void main() {
  setUpAll(initTestLocalization);

  testWidgets('changes theme mode and daily goal from settings', (
    tester,
  ) async {
    final cubit = AppCubit();
    addTearDown(cubit.close);

    await pumpTestApp(
      tester,
      BlocProvider<AppCubit>.value(value: cubit, child: const SettingsScreen()),
    );

    final themeSelector = find.byKey(const ValueKey('theme_mode_selector'));
    await tester.tap(
      find.descendant(of: themeSelector, matching: find.text('System')),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(cubit.state.themeMode, ThemeMode.system);

    final goalSelector = find.byKey(const ValueKey('daily_goal_selector'));
    await tester.tap(
      find.descendant(of: goalSelector, matching: find.text('30')),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(cubit.state.dailyGoal, 30);
  });

  testWidgets('language selector persists system, English, and Arabic modes', (
    tester,
  ) async {
    final cubit = AppCubit();
    addTearDown(cubit.close);

    await pumpTestApp(
      tester,
      BlocProvider<AppCubit>.value(value: cubit, child: const SettingsScreen()),
      locale: const Locale('en'),
    );

    final languageSelector = find.byKey(
      const ValueKey('language_mode_selector'),
    );

    await tester.tap(
      find.descendant(of: languageSelector, matching: find.text('العربية')),
    );
    await tester.pump();
    expect(cubit.state.languageMode, AppLanguageMode.arabic);
    expect(cubit.state.languageMode.languageCode, 'ar');

    await tester.tap(
      find.descendant(of: languageSelector, matching: find.text('English')),
    );
    await tester.pump();
    expect(cubit.state.languageMode, AppLanguageMode.english);
    expect(cubit.state.languageMode.languageCode, 'en');

    await tester.tap(
      find.descendant(of: languageSelector, matching: find.text('System')),
    );
    await tester.pump();
    expect(cubit.state.languageMode, AppLanguageMode.system);
    expect(cubit.state.languageMode.languageCode, isNull);
  });

  testWidgets(
    'Arabic settings controls stay within compact width and text scale',
    (tester) async {
      await pumpTestApp(
        tester,
        BlocProvider<AppCubit>.value(
          value: AppCubit(),
          child: const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: SettingsScreen(),
          ),
        ),
        locale: const Locale('ar'),
      );

      expect(tester.takeException(), isNull);
      final languageSelector = find.byKey(
        const ValueKey('language_mode_selector'),
      );
      expect(
        find.descendant(of: languageSelector, matching: find.text('النظام')),
        findsOneWidget,
      );
    },
  );
}
