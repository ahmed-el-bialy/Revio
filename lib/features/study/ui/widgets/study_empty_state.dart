import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_empty_state.dart';

class StudyEmptyState extends StatelessWidget {
  const StudyEmptyState({
    super.key,
    required this.onlyDue,
    required this.hasCards,
    required this.onShowAll,
    required this.onAddCard,
  });

  final bool onlyDue;
  final bool hasCards;
  final VoidCallback onShowAll;
  final VoidCallback onAddCard;

  @override
  Widget build(BuildContext context) {
    if (!hasCards) {
      return AppEmptyState(
        icon: CupertinoIcons.rectangle_stack,
        title: 'home.no_cards_title'.tr(),
        subtitle: 'home.no_cards_subtitle'.tr(),
        actionLabel: 'home.add_first_card'.tr(),
        actionIcon: CupertinoIcons.plus,
        onAction: onAddCard,
      );
    }

    return AppEmptyState(
      icon: CupertinoIcons.check_mark_circled,
      title: 'study.empty_title'.tr(),
      subtitle: onlyDue
          ? 'study.empty_due_subtitle'.tr()
          : 'study.empty_all_subtitle'.tr(),
      actionLabel: 'study.show_all_cards'.tr(),
      onAction: onShowAll,
    );
  }
}
