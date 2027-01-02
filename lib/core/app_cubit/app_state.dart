part of 'app_cubit.dart';

/// Immutable app-wide preferences exposed by [AppCubit].
@immutable
class AppState {
  const AppState({
    this.themeMode = ThemeMode.dark,
    this.dailyGoal = AppConstants.defaultDailyGoal,
  });

  final ThemeMode themeMode;
  final int dailyGoal;

  AppState copyWith({ThemeMode? themeMode, int? dailyGoal}) {
    return AppState(
      themeMode: themeMode ?? this.themeMode,
      dailyGoal: dailyGoal ?? this.dailyGoal,
    );
  }
}
