import 'package:revio/core/helpers/answer_matcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('App smoke test - AnswerMatcher initialization', () {
    final result = AnswerMatcher.match('hello', 'hello');
    expect(result.isCorrect, isTrue);
  });
}
