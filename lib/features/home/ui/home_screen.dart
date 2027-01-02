import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_cubit/app_cubit.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/routing/route_names.dart';
import '../../../core/theming/app_sizes.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/theming/app_text_styles.dart';
import '../../../core/theming/app_theme_extension.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_section_header.dart';
import '../../../core/widgets/app_shell_scaffold.dart';
import '../../cards/data/models/card_model.dart';
import '../../cards/logic/get_all_cards_cubit.dart';
import '../../cards/logic/get_all_cards_state.dart';
import '../../quiz/logic/quiz_history_cubit.dart';
import '../../study/data/fsrs_repo.dart';
import 'widgets/home_daily_goal_card.dart';
import 'widgets/home_focus_card.dart';
import 'widgets/home_quick_grid.dart';
import 'widgets/home_recent_quiz_card.dart';
import 'widgets/home_stat_strip.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fsrsRepo = FsrsRepo();
    final dailyGoal = context.select<AppCubit, int>((c) => c.state.dailyGoal);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: AppShellScaffold.openDrawer,
          icon: const Icon(CupertinoIcons.line_horizontal_3),
        ),
        title: Text(AppConstants.appName, style: AppTextStyles.title(context)),
        actions: [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 12.w),
            child: AppIconSquareButton(
              icon: CupertinoIcons.plus,
              tooltip: 'nav.add_card'.tr(),
              color: context.colors.accent,
              backgroundColor: context.colors.accentSoft,
              size: 38.r,
              onPressed: () => context.pushNamed(RouteNames.addCard),
            ),
          ),
        ],
      ),
      body: BlocBuilder<GetAllCardsCubit, GetAllCardsState>(
        builder: (context, cardsState) {
          final cards = cardsState is CardsLoadedSuccess
              ? cardsState.cards
              : <CardModel>[];
          final totalCards = cards.length;
          final favoritesCount = cards
              .where((c) => c.isFavorite ?? false)
              .length;
          final dueCards = fsrsRepo.countDue(cards);
          final reviewedToday = fsrsRepo.getTodayReviewCount();

          return BlocBuilder<QuizHistoryCubit, QuizHistoryState>(
            builder: (context, historyState) {
              final latest = historyState.latestResult;

              return SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.maxContentWidth,
                    ),
                    child: ListView(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        AppSizes.pagePadding,
                        8.h,
                        AppSizes.pagePadding,
                        24.h,
                      ),
                      children: [
                        HomeFocusCard(
                          totalCards: totalCards,
                          dueCards: dueCards,
                          onStudyPressed: () => context.goNamed(
                            RouteNames.study,
                            extra: StudyRouteArgs(dueOnly: dueCards > 0),
                          ),
                          onAddCardPressed: () =>
                              context.pushNamed(RouteNames.addCard),
                          onQuizPressed: () => context.goNamed(RouteNames.quiz),
                        ),
                        AppSpacing.vMd,
                        HomeDailyGoalCard(
                          reviewedToday: reviewedToday,
                          targetGoal: dailyGoal,
                        ),
                        AppSpacing.vMd,
                        HomeStatStrip(
                          totalCards: totalCards,
                          favoritesCount: favoritesCount,
                          streakDays: historyState.streakDays,
                        ),
                        AppSpacing.vXl,
                        AppSectionHeader(title: 'home.quick_access'.tr()),
                        AppSpacing.vSm,
                        HomeQuickGrid(
                          onTopicsTap: () =>
                              context.pushNamed(RouteNames.topics),
                          onHistoryTap: () =>
                              context.pushNamed(RouteNames.quizHistory),
                          onLibraryTap: () =>
                              context.goNamed(RouteNames.library),
                        ),
                        if (latest != null) ...[
                          AppSpacing.vXl,
                          AppSectionHeader(
                            title: 'home.recent_quiz'.tr(),
                            actionLabel: 'home.view_history'.tr(),
                            onAction: () =>
                                context.pushNamed(RouteNames.quizHistory),
                          ),
                          AppSpacing.vSm,
                          HomeRecentQuizCard(
                            result: latest,
                            onTap: () =>
                                context.pushNamed(RouteNames.quizHistory),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
