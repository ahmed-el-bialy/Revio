part of 'app_cubit.dart';

/// Locale preference. [system] follows the operating-system language.
enum AppLanguageMode {
  system,
  english,
  arabic;

  String? get languageCode => switch (this) {
    AppLanguageMode.system => null,
    AppLanguageMode.english => 'en',
    AppLanguageMode.arabic => 'ar',
  };

  static AppLanguageMode fromStorage(String? raw) => switch (raw) {
    'en' || 'english' => AppLanguageMode.english,
    'ar' || 'arabic' => AppLanguageMode.arabic,
    _ => AppLanguageMode.system,
  };

  String get storageValue => switch (this) {
    AppLanguageMode.system => 'system',
    AppLanguageMode.english => 'en',
    AppLanguageMode.arabic => 'ar',
  };
}

/// Immutable app-wide preferences exposed by [AppCubit].
@immutable
class AppState {
  const AppState({
    this.themeMode = ThemeMode.dark,
    this.languageMode = AppLanguageMode.system,
    this.dailyGoal = AppConstants.defaultDailyGoal,
  });

  final ThemeMode themeMode;
  final AppLanguageMode languageMode;
  final int dailyGoal;

  AppState copyWith({
    ThemeMode? themeMode,
    AppLanguageMode? languageMode,
    int? dailyGoal,
  }) {
    return AppState(
      themeMode: themeMode ?? this.themeMode,
      languageMode: languageMode ?? this.languageMode,
      dailyGoal: dailyGoal ?? this.dailyGoal,
    );
  }
}
