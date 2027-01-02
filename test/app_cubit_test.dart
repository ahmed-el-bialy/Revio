import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revio/core/app_cubit/app_cubit.dart';
import 'package:revio/core/constants/app_constants.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('revio_app_cubit_test');
    Hive.init(tempDir.path);
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  Future<Box<dynamic>> openBox() {
    final name =
        'settings_${DateTime.now().microsecondsSinceEpoch}_${identityHashCode(Object())}';
    return Hive.openBox<dynamic>(name);
  }

  test('defaults to dark theme and a 20-card daily goal', () async {
    final box = await openBox();
    addTearDown(box.close);

    final cubit = AppCubit(settingsBox: box);
    addTearDown(cubit.close);

    expect(cubit.state.themeMode, ThemeMode.dark);
    expect(cubit.state.dailyGoal, 20);
  });

  test('reads persisted theme, language, and daily goal', () async {
    final box = await openBox();
    addTearDown(box.close);
    await box.put(AppConstants.themeModeKey, 'system');
    await box.put(AppConstants.languageModeKey, 'ar');
    await box.put(AppConstants.dailyGoalKey, 30);

    final cubit = AppCubit(settingsBox: box);
    addTearDown(cubit.close);

    expect(cubit.state.themeMode, ThemeMode.system);
    expect(cubit.state.languageMode, AppLanguageMode.arabic);
    expect(cubit.state.dailyGoal, 30);
  });

  test('unknown language preference falls back to system', () async {
    final box = await openBox();
    addTearDown(box.close);
    await box.put(AppConstants.languageModeKey, 'fr');

    final cubit = AppCubit(settingsBox: box);
    addTearDown(cubit.close);

    expect(cubit.state.languageMode, AppLanguageMode.system);
  });

  test('invalid persisted daily goal falls back to default', () async {
    final box = await openBox();
    addTearDown(box.close);
    await box.put(AppConstants.dailyGoalKey, 999);

    final cubit = AppCubit(settingsBox: box);
    addTearDown(cubit.close);

    expect(cubit.state.dailyGoal, AppConstants.defaultDailyGoal);
  });

  test('setThemeMode persists and emits system mode', () async {
    final box = await openBox();
    addTearDown(box.close);
    final cubit = AppCubit(settingsBox: box);
    addTearDown(cubit.close);

    await cubit.setThemeMode(ThemeMode.system);

    expect(cubit.state.themeMode, ThemeMode.system);
    expect(box.get(AppConstants.themeModeKey), 'system');
  });

  test('setLanguageMode persists the selected preference', () async {
    final box = await openBox();
    addTearDown(box.close);
    final cubit = AppCubit(settingsBox: box);
    addTearDown(cubit.close);

    await cubit.setLanguageMode(AppLanguageMode.english);
    expect(cubit.state.languageMode, AppLanguageMode.english);
    expect(box.get(AppConstants.languageModeKey), 'en');

    await cubit.setLanguageMode(AppLanguageMode.system);
    expect(cubit.state.languageMode, AppLanguageMode.system);
    expect(box.get(AppConstants.languageModeKey), 'system');
  });

  test('setDailyGoal persists valid values and rejects invalid ones', () async {
    final box = await openBox();
    addTearDown(box.close);
    final cubit = AppCubit(settingsBox: box);
    addTearDown(cubit.close);

    await cubit.setDailyGoal(50);

    expect(cubit.state.dailyGoal, 50);
    expect(box.get(AppConstants.dailyGoalKey), 50);

    await cubit.setDailyGoal(999);

    expect(cubit.state.dailyGoal, 50);
    expect(box.get(AppConstants.dailyGoalKey), 50);
  });

  test('toggleTheme switches dark to light and back', () async {
    final box = await openBox();
    addTearDown(box.close);
    final cubit = AppCubit(settingsBox: box);
    addTearDown(cubit.close);

    await cubit.toggleTheme();
    expect(cubit.state.themeMode, ThemeMode.light);

    await cubit.toggleTheme();
    expect(cubit.state.themeMode, ThemeMode.dark);
  });
}
