class AppConstants {
  const AppConstants._();

  static const String appName = 'Revio';
  static const String appVersion = 'v2.2.1';

  // Hive box names
  static const String cardsBox = 'flash_cards_box';
  static const String customCategoriesBox = 'custom_categories_box';
  static const String deletedCoreCategoriesBox = 'deleted_core_categories_box';
  static const String quizHistoryBox = 'quiz_history_box';
  static const String appSettingsBox = 'app_settings_box';
  static const String fsrsCardsBox = 'fsrs_cards_box';

  // Settings keys
  static const String themeModeKey = 'theme_mode';
  static const String languageModeKey = 'language_mode';
  static const String dailyGoalKey = 'daily_goal';
  static const int defaultDailyGoal = 20;
  static const List<int> dailyGoalOptions = [10, 20, 30, 50];

  // Topics
  static const String allFilter = 'All';
  static const String defaultTopic = 'No Topic';

  static const List<String> categories = [
    'No Topic',
    'General',
    'Science',
    'Math',
    'Language',
    'History',
    'Geography',
    'Technology',
  ];

  // Backup format
  static const int backupSchemaVersion = 1;
}
