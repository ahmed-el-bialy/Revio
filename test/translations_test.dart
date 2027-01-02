import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _loadLocale(String code) {
  final file = File('assets/translations/$code.json');
  return jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
}

Map<String, String> _flatten(
  Map<String, Object?> source, [
  String prefix = '',
]) {
  final result = <String, String>{};
  source.forEach((key, value) {
    final path = prefix.isEmpty ? key : '$prefix.$key';
    if (value is Map<String, Object?>) {
      result.addAll(_flatten(value, path));
    } else {
      result[path] = value.toString();
    }
  });
  return result;
}

void main() {
  test('English and Arabic translation trees have identical keys', () {
    final english = _flatten(_loadLocale('en'));
    final arabic = _flatten(_loadLocale('ar'));

    final missingInArabic = english.keys
        .toSet()
        .difference(arabic.keys.toSet())
        .toList()
      ..sort();
    final missingInEnglish = arabic.keys
        .toSet()
        .difference(english.keys.toSet())
        .toList()
      ..sort();

    expect(
      missingInArabic,
      isEmpty,
      reason: 'Missing Arabic keys: $missingInArabic',
    );
    expect(
      missingInEnglish,
      isEmpty,
      reason: 'Missing English keys: $missingInEnglish',
    );
  });

  test('all translation values are non-empty', () {
    for (final code in ['en', 'ar']) {
      final values = _flatten(_loadLocale(code));
      final empty = values.entries
          .where((entry) => entry.value.trim().isEmpty)
          .map((entry) => entry.key)
          .toList();
      expect(empty, isEmpty, reason: '$code has empty keys: $empty');
    }
  });

  test('MCQ minimum and favorite actions are translated', () {
    final english = _flatten(_loadLocale('en'));
    final arabic = _flatten(_loadLocale('ar'));

    expect(english['quiz.not_enough_mcq'], contains('3'));
    expect(arabic['quiz.not_enough_mcq'], contains('3'));
    for (final values in [english, arabic]) {
      expect(values['common.add_to_favorites'], isNotEmpty);
      expect(values['common.remove_from_favorites'], isNotEmpty);
      expect(values['settings.lang_system'], isNotEmpty);
      expect(values['settings.share_subject'], isNotEmpty);
    }
  });
}
