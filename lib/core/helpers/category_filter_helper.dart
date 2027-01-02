import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/cards/data/models/card_model.dart';
import '../widgets/app_sheet.dart';
import 'category_filter/category_filter_sheet_body.dart';

class CategoryFilterHelper {
  const CategoryFilterHelper._();

  static void showCategoryFilterModal({
    required BuildContext context,
    required Set<String> selectedCategories,
    required List<CardModel> cards,
    required ValueChanged<Set<String>> onCategoriesChanged,
    bool onlyFavorites = false,
    ValueChanged<bool>? onFavoritesToggled,
    bool? onlyDue,
    ValueChanged<bool>? onDueToggled,
    VoidCallback? onResetFilters,
  }) {
    showAppSheet<void>(
      context: context,
      title: 'library.filter_title'.tr(),
      child: CategoryFilterSheetBody(
        selectedCategories: selectedCategories,
        cards: cards,
        onCategoriesChanged: onCategoriesChanged,
        onlyFavorites: onlyFavorites,
        onFavoritesToggled: onFavoritesToggled,
        onlyDue: onlyDue,
        onDueToggled: onDueToggled,
        onResetFilters: onResetFilters,
      ),
    );
  }
}
