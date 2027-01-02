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

    await tester.tap(find.text('System'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(cubit.state.themeMode, ThemeMode.system);

    await tester.tap(find.text('30'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(cubit.state.dailyGoal, 30);
  });
}
