import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flip_card_plus/flip_card_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/helpers/category_filter_helper.dart';
import '../../../core/helpers/snackbar_helper.dart';
import '../../../core/routing/route_names.dart';
import '../../../core/theming/app_sizes.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/theming/app_text_styles.dart';
import '../../../core/widgets/active_filter_banner.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_shell_scaffold.dart';
import '../../cards/data/models/card_model.dart';
import '../../cards/logic/get_all_cards_cubit.dart';
import '../../cards/logic/get_all_cards_state.dart';
import '../../quiz/logic/quiz_history_cubit.dart';
import '../logic/study_cubit.dart';
import 'widgets/study_empty_state.dart';
import 'widgets/study_flash_card.dart';
import 'widgets/study_navigation_row.dart';
import 'widgets/study_progress_row.dart';
import 'widgets/study_rating_bar.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({
    super.key,
    this.initialCategory,
    this.initialFavoritesOnly = false,
    this.initialDueOnly = true,
    this.initialCardIds = const [],
  });

  final String? initialCategory;
  final bool initialFavoritesOnly;
  final bool initialDueOnly;
  final List<String> initialCardIds;

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  late final StudyCubit _studyCubit;
  final FlipCardPlusController _flipController = FlipCardPlusController();

  @override
  void initState() {
    super.initState();
    final initialCats =
        (widget.initialCategory != null && widget.initialCategory!.isNotEmpty)
        ? {widget.initialCategory!}
        : {'All'};
    _studyCubit = StudyCubit(
      initialCategories: initialCats,
      initialFavoritesOnly: widget.initialFavoritesOnly,
      initialDueOnly: widget.initialDueOnly,
      initialCardIds: List<String>.from(widget.initialCardIds),
    );

    final cardsState = context.read<GetAllCardsCubit>().state;
    if (cardsState is CardsLoadedSuccess) {
      _studyCubit.syncCards(cardsState.cards, resetSession: true);
    }
  }

  @override
  void dispose() {
    _studyCubit.close();
    super.dispose();
  }

  void _openFilterSheet(List<CardModel> allCards, StudyState state) {
    CategoryFilterHelper.showCategoryFilterModal(
      context: context,
      selectedCategories: state.selectedCategories,
      cards: allCards,
      onlyFavorites: state.onlyFavorites,
      onlyDue: state.onlyDue,
      onCategoriesChanged: _studyCubit.setCategories,
      onFavoritesToggled: _studyCubit.setFavoritesOnly,
      onDueToggled: _studyCubit.setDueOnly,
      onResetFilters: _studyCubit.resetFilters,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _studyCubit,
      child: BlocListener<GetAllCardsCubit, GetAllCardsState>(
        listener: (context, cardsState) {
          if (cardsState is CardsLoadedSuccess) {
            _studyCubit.syncCards(cardsState.cards);
          }
        },
        child: BlocBuilder<GetAllCardsCubit, GetAllCardsState>(
          builder: (context, cardsState) {
            final allCards = cardsState is CardsLoadedSuccess
                ? cardsState.cards
                : <CardModel>[];

            return BlocBuilder<StudyCubit, StudyState>(
              builder: (context, state) {
                return Scaffold(
                  appBar: AppBar(
                    leading: IconButton(
                      onPressed: AppShellScaffold.openDrawer,
                      icon: const Icon(CupertinoIcons.line_horizontal_3),
                    ),
                    title: Text(
                      'study.title'.tr(),
                      style: AppTextStyles.title(context),
                    ),
                    actions: [
                      Padding(
                        padding: EdgeInsetsDirectional.only(end: 12.w),
                        child: AppIconSquareButton(
                          icon: CupertinoIcons.line_horizontal_3_decrease,
                          tooltip: 'study.filter'.tr(),
                          size: 38.r,
                          onPressed: () => _openFilterSheet(allCards, state),
                        ),
                      ),
                    ],
                  ),
                  body: SafeArea(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSizes.maxContentWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            AppSizes.pagePadding,
                            8.h,
                            AppSizes.pagePadding,
                            16.h,
                          ),
                          child: _StudyContent(
                            allCards: allCards,
                            state: state,
                            studyCubit: _studyCubit,
                            flipController: _flipController,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _StudyContent extends StatelessWidget {
  const _StudyContent({
    required this.allCards,
    required this.state,
    required this.studyCubit,
    required this.flipController,
  });

  final List<CardModel> allCards;
  final StudyState state;
  final StudyCubit studyCubit;
  final FlipCardPlusController flipController;

  @override
  Widget build(BuildContext context) {
    if (state.sessionCompleted) {
      return AppEmptyState(
        icon: CupertinoIcons.check_mark_circled_solid,
        title: 'study.session_done_title'.tr(),
        subtitle: 'study.session_done_subtitle'.tr(
          args: ['${state.reviewedCount}'],
        ),
        actionLabel: 'study.restart_session'.tr(),
        actionIcon: CupertinoIcons.arrow_counterclockwise,
        onAction: () => studyCubit.setDueOnly(false),
      );
    }

    final current = state.currentCard;
    if (current == null) {
      return StudyEmptyState(
        onlyDue: state.onlyDue,
        hasCards: allCards.isNotEmpty,
        onShowAll: studyCubit.resetFilters,
        onAddCard: () => context.pushNamed(RouteNames.addCard),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ActiveFilterBanner(
          selectedCategories: state.selectedCategories,
          onlyFavorites: state.onlyFavorites,
          onlyDue: state.onlyDue,
          onClear: studyCubit.resetFilters,
        ),
        StudyProgressRow(
          currentIndex: state.currentIndex,
          total: state.deck.length,
          canUndo: state.canUndo,
          onUndo: studyCubit.undoLastRating,
          onShuffle: () {
            studyCubit.shuffleDeck();
            SnackBarHelper.showInfo(context, 'study.shuffled'.tr());
          },
        ),
        AppSpacing.vLg,
        Expanded(
          child: StudyFlashCard(
            card: current,
            controller: flipController,
            showHint: state.showHint,
            isDue: studyCubit.fsrsRepo.isDue(current.id),
            onToggleHint: studyCubit.toggleHint,
            onToggleFavorite: () =>
                context.read<GetAllCardsCubit>().toggleFavorite(current.id),
            onFlipDone: studyCubit.setFlipped,
          ),
        ),
        AppSpacing.vLg,
        if (state.isFlipped)
          StudyRatingBar(
            cardId: current.id,
            fsrsRepo: studyCubit.fsrsRepo,
            onRate: (rating) async {
              await studyCubit.rateCurrent(rating);
              if (context.mounted) {
                context.read<QuizHistoryCubit>().loadHistory();
              }
            },
          )
        else
          StudyNavigationRow(
            canGoPrevious: state.currentIndex > 0,
            canGoNext: state.currentIndex + 1 < state.deck.length,
            onPrevious: studyCubit.goPrevious,
            onNext: studyCubit.goNext,
            onReveal: flipController.flip,
          ),
      ],
    );
  }
}
