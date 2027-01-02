import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

part 'app_state.dart';

/// Holds app-wide preferences such as [ThemeMode], persisted in Hive.
class AppCubit extends Cubit<AppState> {
  AppCubit({Box<dynamic>? settingsBox})
    : _settingsBox = settingsBox,
      super(AppInitial(themeMode: _readInitialTheme(settingsBox)));

  final Box<dynamic>? _settingsBox;

  Box<dynamic>? get _box {
    if (_settingsBox != null) return _settingsBox;
    if (Hive.isBoxOpen(AppConstants.appSettingsBox)) {
      return Hive.box<dynamic>(AppConstants.appSettingsBox);
    }
    return null;
  }

  static ThemeMode _readInitialTheme(Box<dynamic>? box) {
    final target =
        box ??
        (Hive.isBoxOpen(AppConstants.appSettingsBox)
            ? Hive.box<dynamic>(AppConstants.appSettingsBox)
            : null);
    final raw = target?.get(AppConstants.themeModeKey) as String?;
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final serialized = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _box?.put(AppConstants.themeModeKey, serialized);
    emit(AppThemeChanged(themeMode: mode));
  }

  Future<void> toggleTheme() async {
    final next = state.themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(next);
  }
}
