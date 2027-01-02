import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revio/core/theming/app_sizes.dart';
import 'package:revio/core/widgets/app_buttons.dart';
import 'package:revio/features/home/ui/widgets/home_focus_card.dart';

import 'support/test_app.dart';

Widget _scaled(Widget child, {double textScale = 1.0}) {
  return Builder(
    builder: (context) {
      return MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: Center(child: child)),
      );
    },
  );
}

void main() {
  testWidgets('home CTAs stay compact at 360px with large text', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      _scaled(
        HomeFocusCard(
          totalCards: 10,
          dueCards: 4,
          onStudyPressed: () {},
          onAddCardPressed: () {},
          onQuizPressed: () {},
        ),
        textScale: 1.3,
      ),
      size: const Size(360, 800),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(AppPrimaryButton), findsOneWidget);
    expect(find.byType(AppSecondaryButton), findsOneWidget);
    expect(
      tester.getSize(find.byType(AppPrimaryButton)).height,
      lessThanOrEqualTo(AppSizes.buttonHeightSm + 0.1),
    );
    expect(
      tester.getSize(find.byType(AppSecondaryButton)).height,
      lessThanOrEqualTo(AppSizes.buttonHeightSm + 0.1),
    );
    expect(find.text('Study due cards'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
  });

  testWidgets('empty home shows only the add-first-card action', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      _scaled(
        HomeFocusCard(
          totalCards: 0,
          dueCards: 0,
          onStudyPressed: () {},
          onAddCardPressed: () {},
          onQuizPressed: () {},
        ),
      ),
      size: const Size(360, 800),
    );

    expect(find.byType(AppPrimaryButton), findsOneWidget);
    expect(find.byType(AppSecondaryButton), findsNothing);
    expect(find.text('Add first card'), findsOneWidget);
  });

  testWidgets('primary button renders without a colored drop shadow', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      _scaled(AppPrimaryButton(label: 'Start', onPressed: () {})),
      size: const Size(360, 800),
    );

    final containers = tester.widgetList<Container>(
      find.descendant(
        of: find.byType(AppPrimaryButton),
        matching: find.byType(Container),
      ),
    );
    for (final container in containers) {
      final decoration = container.decoration;
      if (decoration is BoxDecoration) {
        expect(decoration.boxShadow ?? const <BoxShadow>[], isEmpty);
      }
    }
  });
}
