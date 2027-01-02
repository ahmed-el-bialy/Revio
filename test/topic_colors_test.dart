import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

    const fallback = Color(0xFF000000);
    final dark = topics
        .map((topic) => AppColors.dotForCategory(topic, fallback))
        .toSet();
    final light = topics
        .map(
          (topic) => AppColors.dotForCategory(topic, fallback, isDark: false),
        )
        .toSet();

    expect(dark.length, topics.length);
    expect(light.length, topics.length);
  });

  test('custom topic colors are deterministic and theme-aware', () {
    const fallback = Color(0xFF000000);
    final first = AppColors.dotForCategory('Quantum Physics', fallback);
    final second = AppColors.dotForCategory('Quantum Physics', fallback);
    final light = AppColors.dotForCategory(
      'Quantum Physics',
      fallback,
      isDark: false,
    );

    expect(first, second);
    expect(light, isNot(first));
  });

  test('empty and null categories use the provided fallback', () {
    const fallback = Color(0xFF123456);
    expect(AppColors.dotForCategory(null, fallback), fallback);
    expect(AppColors.dotForCategory('   ', fallback), fallback);
  });
}
