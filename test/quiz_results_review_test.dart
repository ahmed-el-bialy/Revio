import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revio/core/routing/route_arguments.dart';
import 'package:revio/core/routing/route_names.dart';
import 'package:revio/core/routing/route_paths.dart';
import 'package:revio/features/cards/data/models/card_model.dart';
import 'package:revio/features/quiz/logic/quiz_cubit.dart';
import 'package:revio/features/quiz/ui/quiz_results_screen.dart';

import 'support/test_app.dart';

CardModel _card(String id) =>
    CardModel(id: id, front: 'Front $id', back: 'Back $id');

QuizResultsArgs _args({List<CardModel> missedCards = const []}) {
  return QuizResultsArgs(
    totalQuestions: 3,
    correctCount: 3 - missedCards.length,
    wrongCount: missedCards.length,
    mode: QuizMode.typing,
    topics: const {'General'},
    missedCards: missedCards,
  );
}

void main() {
  testWidgets('review mistakes opens focused study with missed card ids', (
    tester,
  ) async {
    Object? capturedExtra;
    final router = GoRouter(
      initialLocation: RoutePaths.quizResults,
      routes: [
        GoRoute(
          path: RoutePaths.quizResults,
          name: RouteNames.quizResults,
          builder: (context, state) => QuizResultsScreen(
            args: _args(missedCards: [_card('a'), _card('b')]),
          ),
        ),
        GoRoute(
          path: RoutePaths.study,
          name: RouteNames.study,
          builder: (context, state) {
            capturedExtra = state.extra;
            return const Scaffold(body: Text('Study destination'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpTestRouterApp(tester, router);

    expect(find.text('Review mistakes'), findsOneWidget);
    await tester.tap(find.text('Review mistakes'));
    await tester.pumpAndSettle();

    expect(find.text('Study destination'), findsOneWidget);
    expect(capturedExtra, isA<StudyRouteArgs>());
    final args = capturedExtra! as StudyRouteArgs;
    expect(args.cardIds, ['a', 'b']);
    expect(args.dueOnly, isFalse);
  });

  testWidgets('review mistakes is hidden when there are no missed cards', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: RoutePaths.quizResults,
      routes: [
        GoRoute(
          path: RoutePaths.quizResults,
          name: RouteNames.quizResults,
          builder: (context, state) => QuizResultsScreen(args: _args()),
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpTestRouterApp(tester, router);

    expect(find.text('Review mistakes'), findsNothing);
    expect(find.text('New quiz'), findsOneWidget);
  });
}
