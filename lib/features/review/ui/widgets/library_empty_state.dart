import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_empty_state.dart';

class LibraryEmptyState extends StatelessWidget {
  const LibraryEmptyState({
    super.key,
    required this.hasCards,
    required this.onAddCard,
    required this.onResetFilters,
  });

  final bool hasCards;
  final VoidCallback onAddCard;
  final VoidCallback onResetFilters;

  @override
  Widget build(BuildContext context) {
    if (!hasCards) {
      return AppEmptyState(
        icon: CupertinoIcons.collections,
        title: 'library.empty_title'.tr(),
        subtitle: 'library.empty_subtitle'.tr(),
        actionLabel: 'home.add_first_card'.tr(),
        actionIcon: CupertinoIcons.plus,
        onAction: onAddCard,
      );
    }

    return AppEmptyState(
      icon: CupertinoIcons.search,
      title: 'library.no_matches_title'.tr(),
      subtitle: 'library.no_matches_subtitle'.tr(),
      actionLabel: 'common.reset'.tr(),
      onAction: onResetFilters,
    );
  }
}
