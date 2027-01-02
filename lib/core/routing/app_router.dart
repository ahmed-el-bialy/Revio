import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/add_new_card/ui/add_new_card_screen.dart';
import '../../features/genres/ui/genres_screen.dart';
import '../../features/home/ui/home_screen.dart';
import '../../features/quiz/ui/quiz_history_screen.dart';
import '../../features/quiz/ui/quiz_results_screen.dart';
import '../../features/quiz/ui/quiz_screen.dart';
import '../../features/review/ui/review_cards_screen.dart';
import '../../features/settings/ui/settings_screen.dart';
import '../../features/study/ui/study_screen.dart';
import '../widgets/app_shell_scaffold.dart';
import 'route_arguments.dart';
import 'route_names.dart';
import 'route_paths.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  const AppRouter._();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RoutePaths.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.home,
                name: RouteNames.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.study,
                name: RouteNames.study,
                builder: (context, state) {
                  final args = state.extra is StudyRouteArgs
                      ? state.extra as StudyRouteArgs
                      : null;
                  return StudyScreen(
                    key: ValueKey('study-${args?.cardIds.join(',') ?? ''}'),
                    initialCategory: args?.initialCategory,
                    initialFavoritesOnly: args?.favoritesOnly ?? false,
                    initialDueOnly: args?.dueOnly ?? true,
                    initialCardIds: args?.cardIds ?? const [],
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.quiz,
                name: RouteNames.quiz,
                builder: (context, state) => const QuizScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.library,
                name: RouteNames.library,
                builder: (context, state) {
                  final initialCategory = state.extra is String
                      ? state.extra as String
                      : null;
                  return ReviewCardsScreen(initialCategory: initialCategory);
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: RoutePaths.addCard,
        name: RouteNames.addCard,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AddNewCardScreen(),
      ),
      GoRoute(
        path: RoutePaths.topics,
        name: RouteNames.topics,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const GenresScreen(),
      ),
      GoRoute(
        path: RoutePaths.quizHistory,
        name: RouteNames.quizHistory,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const QuizHistoryScreen(),
      ),
      GoRoute(
        path: RoutePaths.quizResults,
        name: RouteNames.quizResults,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final args = state.extra is QuizResultsArgs
              ? state.extra as QuizResultsArgs
              : null;
          if (args == null) {
            return const HomeScreen();
          }
          return QuizResultsScreen(args: args);
        },
      ),
      GoRoute(
        path: RoutePaths.settings,
        name: RouteNames.settings,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
