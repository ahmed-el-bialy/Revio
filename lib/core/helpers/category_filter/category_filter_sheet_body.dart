import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../features/cards/data/models/card_model.dart';
import '../../theming/app_colors.dart';
import '../../theming/app_spacing.dart';
import '../../theming/app_text_styles.dart';
import '../../theming/app_theme_extension.dart';
import '../../widgets/app_buttons.dart';
import '../category_manager.dart';
import '../topic_localizer.dart';
import 'filter_option_tile.dart';

class CategoryFilterSheetBody extends StatefulWidget {
  const CategoryFilterSheetBody({
    super.key,
    required this.selectedCategories,
    required this.cards,
    required this.onCategoriesChanged,
    this.onlyFavorites = false,
    this.onFavoritesToggled,
    this.onlyDue,
    this.onDueToggled,
    this.onResetFilters,
  });

  final Set<String> selectedCategories;
  final List<CardModel> cards;
  final ValueChanged<Set<String>> onCategoriesChanged;
  final bool onlyFavorites;
  final ValueChanged<bool>? onFavoritesToggled;
  final bool? onlyDue;
  final ValueChanged<bool>? onDueToggled;
  final VoidCallback? onResetFilters;

  @override
  State<CategoryFilterSheetBody> createState() =>
      _CategoryFilterSheetBodyState();
}

class _CategoryFilterSheetBodyState extends State<CategoryFilterSheetBody> {
  late Set<String> _selected;
  late bool _favorites;
  late bool _dueOnly;

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(
      widget.selectedCategories.isEmpty ? {'All'} : widget.selectedCategories,
    );
    _favorites = widget.onlyFavorites;
    _dueOnly = widget.onlyDue ?? false;
  }

  List<String> _allCategories() {
    final core = CategoryManager.getActiveCoreCategories();
    final custom = CategoryManager.getCustomCategories();
    final fromCards = widget.cards
        .map((c) => c.category ?? 'No Topic')
        .where((cat) => cat.trim().isNotEmpty && cat != 'All')
        .toSet()
        .toList();
    return {
      'All',
      ...core,
      ...custom,
      ...fromCards.where((c) => !core.contains(c) && !custom.contains(c)),
    }.toList();
  }

  int _countFor(String cat) {
    if (cat == 'All') return widget.cards.length;
    if (cat == 'No Topic') {
      return widget.cards
          .where((c) =>
              c.category == null ||
              c.category!.isEmpty ||
              c.category == 'No Topic')
          .length;
    }
    return widget.cards.where((c) => c.category == cat).length;
  }

  void _toggleCategory(String cat) {
    setState(() {
      if (cat == 'All') {
        _selected = {'All'};
      } else {
        _selected.remove('All');
        if (_selected.contains(cat)) {
          _selected.remove(cat);
          if (_selected.isEmpty) _selected.add('All');
        } else {
          _selected.add(cat);
        }
      }
    });
    widget.onCategoriesChanged(Set<String>.from(_selected));
  }

  void _resetAll() {
    setState(() {
      _selected = {'All'};
      _favorites = false;
      _dueOnly = false;
    });
    widget.onResetFilters?.call();
    widget.onCategoriesChanged({'All'});
    widget.onFavoritesToggled?.call(false);
    widget.onDueToggled?.call(false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final categories = _allCategories();
    final favCount = widget.cards.where((c) => c.isFavorite ?? false).length;
    final hasActive =
        (!_selected.contains('All') && _selected.isNotEmpty) ||
        _favorites ||
        (widget.onDueToggled != null && _dueOnly);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsetsDirectional.fromSTEB(20.w, 14.h, 20.w, 8.h),
            children: [
              if (widget.onDueToggled != null) ...[
                FilterOptionTile(
                  label: 'common.due_only'.tr(),
                  leadingIcon: CupertinoIcons.clock,
                  isSelected: _dueOnly,
                  onTap: () {
                    setState(() => _dueOnly = !_dueOnly);
                    widget.onDueToggled!(_dueOnly);
                  },
                ),
                AppSpacing.vSm,
              ],
              if (widget.onFavoritesToggled != null) ...[
                FilterOptionTile(
                  label: 'common.favorites_only'.tr(),
                  subtitle: 'library.starred_subtitle'.tr(args: ['$favCount']),
                  leadingIcon: _favorites
                      ? CupertinoIcons.heart_fill
                      : CupertinoIcons.heart,
                  isSelected: _favorites,
                  onTap: () {
                    setState(() => _favorites = !_favorites);
                    widget.onFavoritesToggled!(_favorites);
                  },
                ),
                AppSpacing.vLg,
              ],
              Text(
                'library.select_multiple_topics'.tr(),
                style: AppTextStyles.label(context),
              ),
              AppSpacing.vSm,
              for (final cat in categories) ...[
                FilterOptionTile(
                  label: localizeTopic(cat),
                  dotColor: cat == 'All'
                      ? colors.accent
                      : AppColors.dotForCategory(cat, colors.accent),
                  count: _countFor(cat),
                  isSelected: _selected.contains(cat),
                  onTap: () => _toggleCategory(cat),
                ),
                AppSpacing.vSm,
              ],
            ],
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(20.w, 8.h, 20.w, 16.h),
          child: Row(
            children: [
              if (hasActive) ...[
                Expanded(
                  child: AppSecondaryButton(
                    label: 'common.reset'.tr(),
                    onPressed: _resetAll,
                  ),
                ),
                AppSpacing.hMd,
              ],
              Expanded(
                flex: 2,
                child: AppPrimaryButton(
                  label: 'common.done'.tr(),
                  onPressed: () {
                    widget.onCategoriesChanged(Set<String>.from(_selected));
                    widget.onFavoritesToggled?.call(_favorites);
                    widget.onDueToggled?.call(_dueOnly);
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
