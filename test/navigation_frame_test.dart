import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revio/core/widgets/app_navigation_frame.dart';

import 'support/test_app.dart';

Widget _harness({
  required int currentIndex,
  required ValueChanged<int> onDestinationSelected,
  VoidCallback? onOpenDrawer,
  double textScale = 1.0,
}) {
  return Builder(
    builder: (context) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(textScaler: TextScaler.linear(textScale)),
        child: AppNavigationFrame(
          currentIndex: currentIndex,
          onDestinationSelected: onDestinationSelected,
          onOpenDrawer: onOpenDrawer ?? () {},
          child: const SizedBox.expand(child: Text('Content')),
        ),
      );
    },
  );
}

void main() {
  testWidgets('uses a bottom NavigationBar on compact widths', (tester) async {
    await pumpTestApp(
      tester,
      _harness(currentIndex: 0, onDestinationSelected: (_) {}),
      size: const Size(390, 800),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Study'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
  });

  testWidgets('uses a compact NavigationRail on medium widths', (tester) async {
    await pumpTestApp(
      tester,
      _harness(currentIndex: 0, onDestinationSelected: (_) {}),
      size: const Size(900, 800),
    );

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isFalse);
    expect(rail.labelType, NavigationRailLabelType.all);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('uses an extended NavigationRail on large widths', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      _harness(currentIndex: 0, onDestinationSelected: (_) {}),
      size: const Size(1300, 800),
    );

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isTrue);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('destination taps report the selected index', (tester) async {
    var selected = -1;
    await pumpTestApp(
      tester,
      _harness(
        currentIndex: 0,
        onDestinationSelected: (index) => selected = index,
      ),
      size: const Size(390, 800),
    );

    await tester.tap(find.text('Study'));
    await tester.pump();
    expect(selected, 1);

    await tester.tap(find.text('Library'));
    await tester.pump();
    expect(selected, 3);
  });

  testWidgets('wide navigation reports destination taps and opens drawer', (
    tester,
  ) async {
    var selected = -1;
    var opened = 0;
    await pumpTestApp(
      tester,
      _harness(
        currentIndex: 0,
        onDestinationSelected: (index) => selected = index,
        onOpenDrawer: () => opened++,
      ),
      size: const Size(900, 800),
    );

    await tester.tap(find.text('Quiz'));
    await tester.pump();
    expect(selected, 2);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pump();
    expect(opened, 1);
  });

  testWidgets('compact navigation does not overflow at 360px and 1.3 scale', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      _harness(currentIndex: 1, onDestinationSelected: (_) {}, textScale: 1.3),
      size: const Size(360, 640),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
