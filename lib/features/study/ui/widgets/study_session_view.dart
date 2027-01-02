import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flip_card_plus/flip_card_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/snackbar_helper.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/active_filter_banner.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../cards/data/models/card_model.dart';
import '../../../cards/logic/get_all_cards_cubit.dart';
import '../../../quiz/logic/quiz_history_cubit.dart';
import '../../logic/study_cubit.dart';
import 'study_empty_state.dart';
import 'study_flash_card.dart';
import 'study_navigation_row.dart';
import 'study_progress_row.dart';
import 'study_rating_bar.dart';

/// The three study states: completed summary, empty deck, and active deck.
class StudySessionView extends StatelessWidget {
  const StudySessionView({
    super.key,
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
