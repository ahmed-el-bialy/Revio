import 'package:easy_localization/easy_localization.dart';

/// Maps legacy and current persisted quiz mode names to a translation key.
String quizModeLabelKey(String modeName) {
  return switch (modeName.trim().toLowerCase()) {
    'multiple choice' || 'multiple_choice' || 'mcq' => 'quiz.mode_mcq',
    'smart typing' || 'smart_typing' || 'typing' => 'quiz.mode_typing',
    _ => '',
  };
}

/// Localized display name for a persisted quiz mode, falling back to raw text.
String localizedQuizModeName(String modeName) {
  final key = quizModeLabelKey(modeName);
  return key.isEmpty ? modeName : key.tr();
}
