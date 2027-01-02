import 'package:flutter_test/flutter_test.dart';
import 'package:revio/features/quiz/ui/helpers/quiz_mode_label.dart';

void main() {
  test('maps legacy and new quiz mode names', () {
    expect(quizModeLabelKey('Multiple Choice'), 'quiz.mode_mcq');
    expect(quizModeLabelKey('multiple_choice'), 'quiz.mode_mcq');
    expect(quizModeLabelKey('Smart Typing'), 'quiz.mode_typing');
    expect(quizModeLabelKey('smart_typing'), 'quiz.mode_typing');
    expect(quizModeLabelKey('Custom'), '');
  });
}
