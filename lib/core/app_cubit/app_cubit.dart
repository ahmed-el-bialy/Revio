import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

part 'app_state.dart';

/// Holds app-wide preferences such as [ThemeMode] and daily goal,
/// persisted in the `app_settings_box` Hive box.
class AppCubit extends Cubit<AppState> {
  AppCubit({Box<dynamic>? settingsBox})
    : _settingsBox = settingsBox,
      super(
        AppState(
          themeMode: _readInitialTheme(settingsBox),
          languageMode: _readInitialLanguage(settingsBox),
          dailyGoal: _readInitialDailyGoal(settingsBox),
        ),
      );

  final Box<dynamic>? _settingsBox;

  Box<dynamic>? get _box {
    if (_settingsBox != null) return _settingsBox;
    if (Hive.isBoxOpen(AppConstants.appSettingsBox)) {
      return Hive.box<dynamic>(AppConstants.appSettingsBox);
    }
    return null;
  }

  static Box<dynamic>? _resolveBox(Box<dynamic>? box) {
    if (box != null) return box;
    if (Hive.isBoxOpen(AppConstants.appSettingsBox)) {
      return Hive.box<dynamic>(AppConstants.appSettingsBox);
    }
    return null;
  }

  static ThemeMode _readInitialTheme(Box<dynamic>? box) {
    final raw = _resolveBox(box)?.get(AppConstants.themeModeKey) as String?;
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
  }

  static AppLanguageMode _readInitialLanguage(Box<dynamic>? box) {
    final raw = _resolveBox(box)?.get(AppConstants.languageModeKey) as String?;
    return AppLanguageMode.fromStorage(raw);
  }

  static int _readInitialDailyGoal(Box<dynamic>? box) {
    final raw = _resolveBox(box)?.get(AppConstants.dailyGoalKey);
    final value = raw is num ? raw.toInt() : null;
    if (value != null && AppConstants.dailyGoalOptions.contains(value)) {
      return value;
    }
    return AppConstants.defaultDailyGoal;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final serialized = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    emit(state.copyWith(themeMode: mode));
    await _box?.put(AppConstants.themeModeKey, serialized);
  }

  Future<void> setLanguageMode(AppLanguageMode mode) async {
    emit(state.copyWith(languageMode: mode));
    await _box?.put(AppConstants.languageModeKey, mode.storageValue);
  }

  Future<void> setDailyGoal(int goal) async {
    if (!AppConstants.dailyGoalOptions.contains(goal)) return;
    emit(state.copyWith(dailyGoal: goal));
    await _box?.put(AppConstants.dailyGoalKey, goal);
  }

  Future<void> toggleTheme() async {
    final next = state.themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(next);
  }
}
