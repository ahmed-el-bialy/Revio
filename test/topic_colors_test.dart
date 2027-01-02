import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revio/core/theming/app_colors.dart';

void main() {
  test('built-in topics use distinct colors in each theme', () {
    const topics = [
      'Science',
      'Math',
      'Language',
      'History',
      'Geography',
      'Technology',
    ];

    final dark = topics
        .map(
          (topic) => AppColors.dotForCategory(topic, const Color(0xff000000)),
        )
        .toSet();
    final light = topics
        .map(
          (topic) => AppColors.dotForCategory(
            topic,
            const Color(0xff000000),
            isDark: false,
          ),
        )
        .toSet();

    expect(dark.length, topics.length);
    expect(light.length, topics.length);
  });

  test('custom topic colors are deterministic and theme-aware', () {
    final first = AppColors.dotForCategory('Quantum Physics', const Color(0));
    final second = AppColors.dotForCategory('Quantum Physics', const Color(0));
    final light = AppColors.dotForCategory(
      'Quantum Physics',
      const Color(0),
      isDark: false,
    );

    expect(first, second);
    expect(light, isNot(first));
  });

  test('empty and null categories use the provided fallback', () {
    const fallback = Color(0xff123456);
    expect(AppColors.dotForCategory(null, fallback), fallback);
    expect(AppColors.dotForCategory('   ', fallback), fallback);
  });
}
