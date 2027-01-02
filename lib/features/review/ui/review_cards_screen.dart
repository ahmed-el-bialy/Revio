import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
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
import '../../../core/theming/app_theme_extension.dart';
import '../../../core/widgets/active_filter_banner.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_shell_scaffold.dart';
import '../../cards/data/models/card_model.dart';
import '../../cards/data/repo/cards_repo.dart';
import '../../cards/logic/get_all_cards_cubit.dart';
import '../../cards/logic/get_all_cards_state.dart';
import '../../study/data/fsrs_repo.dart';
import 'widgets/card_search_bar.dart';
import 'widgets/edit_card_bottom_sheet.dart';
import 'widgets/library_card_tile.dart';
import 'widgets/library_empty_state.dart';

class ReviewCardsScreen extends StatefulWidget {
  const ReviewCardsScreen({super.key, this.initialCategory});

  final String? initialCategory;

  @override
  State<ReviewCardsScreen> createState() => _ReviewCardsScreenState();
}

class _ReviewCardsScreenState extends State<ReviewCardsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  late Set<String> _selectedCategories;
  bool _favoritesOnly = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedCategories =
        (widget.initialCategory != null && widget.initialCategory!.isNotEmpty)
        ? {widget.initialCategory!}
        : {'All'};
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<CardModel> _filter(List<CardModel> cards) {
    final q = _query.trim().toLowerCase();
    final filterCat =
        _selectedCategories.isNotEmpty && !_selectedCategories.contains('All');

    return cards.where((card) {
      if (_favoritesOnly && !(card.isFavorite ?? false)) return false;
      if (filterCat) {
        final cat = (card.category == null || card.category!.isEmpty)
            ? 'No Topic'
            : card.category!;
        if (!_selectedCategories.contains(cat)) return false;
      }
      if (q.isNotEmpty) {
        return card.front.toLowerCase().contains(q) ||
            card.back.toLowerCase().contains(q) ||
            (card.hint?.toLowerCase().contains(q) ?? false) ||
            (card.category?.toLowerCase().contains(q) ?? false);
      }
      return true;
    }).toList();
  }

  Future<void> _confirmDelete(CardModel card) async {
    final ok = await showAppConfirmDialog(
      context: context,
      title: 'library.delete_title'.tr(),
      message: 'library.delete_message'.tr(),
      confirmLabel: 'common.delete'.tr(),
      isDestructive: true,
    );
    if (!ok || !mounted) return;
    await CardsRepo().deleteCard(card.id);
    await FsrsRepo().deleteSchedule(card.id);
    if (mounted) {
      SnackBarHelper.showInfo(context, 'library.card_deleted'.tr());
    }
  }

  void _resetFilters() {
    setState(() {
      _selectedCategories = {'All'};
      _favoritesOnly = false;
      _query = '';
      _searchCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetAllCardsCubit, GetAllCardsState>(
      builder: (context, state) {
        final allCards = state is CardsLoadedSuccess
            ? state.cards
            : <CardModel>[];
        final filtered = _filter(allCards);
        final hasActiveFilter =
            _favoritesOnly ||
            (_selectedCategories.isNotEmpty &&
                !_selectedCategories.contains('All'));

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: AppShellScaffold.openDrawer,
              icon: const Icon(CupertinoIcons.line_horizontal_3),
            ),
            title: Text(
              'library.title'.tr(),
              style: AppTextStyles.title(context),
            ),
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
                    4.h,
                    AppSizes.pagePadding,
                    0,
                  ),
                  child: Column(
                    children: [
                      CardSearchBar(
                        controller: _searchCtrl,
                        hasActiveFilter: hasActiveFilter,
                        onChanged: (v) => setState(() => _query = v),
                        onClear: () => setState(() {
                          _searchCtrl.clear();
                          _query = '';
                        }),
                        onFilterTap: () =>
                            CategoryFilterHelper.showCategoryFilterModal(
                              context: context,
                              selectedCategories: _selectedCategories,
                              cards: allCards,
                              onlyFavorites: _favoritesOnly,
                              onCategoriesChanged: (next) =>
                                  setState(() => _selectedCategories = next),
                              onFavoritesToggled: (val) =>
                                  setState(() => _favoritesOnly = val),
                              onResetFilters: _resetFilters,
                            ),
                      ),
                      AppSpacing.vMd,
                      ActiveFilterBanner(
                        selectedCategories: _selectedCategories,
                        onlyFavorites: _favoritesOnly,
                        onClear: _resetFilters,
                      ),
                      Expanded(
                        child: filtered.isEmpty
                            ? LibraryEmptyState(
                                hasCards: allCards.isNotEmpty,
                                onAddCard: () =>
                                    context.pushNamed(RouteNames.addCard),
                                onResetFilters: _resetFilters,
                              )
                            : ListView.separated(
                                padding: EdgeInsetsDirectional.only(
                                  bottom: 24.h,
                                ),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) => AppSpacing.vSm,
                                itemBuilder: (context, index) {
                                  final card = filtered[index];
                                  return LibraryCardTile(
                                    card: card,
                                    onTap: () =>
                                        showEditCardSheet(context, card),
                                    onToggleFavorite: () => context
                                        .read<GetAllCardsCubit>()
                                        .toggleFavorite(card.id),
                                    onDelete: () => _confirmDelete(card),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
