import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flip_card_plus/flip_card_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/helpers/category_filter_helper.dart';
import '../../../core/theming/app_sizes.dart';
import '../../../core/theming/app_text_styles.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_shell_scaffold.dart';
import '../../cards/data/models/card_model.dart';
import '../../cards/logic/get_all_cards_cubit.dart';
import '../../cards/logic/get_all_cards_state.dart';
import '../logic/study_cubit.dart';
import 'widgets/study_session_view.dart';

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
                          child: StudySessionView(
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
