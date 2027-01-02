import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../cards/data/models/card_model.dart';
import 'library_card_tile.dart';
import 'library_empty_state.dart';

/// Scrollable library results, including empty and no-match states.
class LibraryCardList extends StatelessWidget {
  const LibraryCardList({
    super.key,
    required this.cards,
    required this.hasAnyCards,
    required this.onAddCard,
    required this.onResetFilters,
    required this.onEdit,
    required this.onToggleFavorite,
    required this.onDelete,
  });

  final List<CardModel> cards;
  final bool hasAnyCards;
  final VoidCallback onAddCard;
  final VoidCallback onResetFilters;
  final ValueChanged<CardModel> onEdit;
  final ValueChanged<CardModel> onToggleFavorite;
  final ValueChanged<CardModel> onDelete;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: cards.isEmpty
          ? LibraryEmptyState(
              hasCards: hasAnyCards,
              onAddCard: onAddCard,
              onResetFilters: onResetFilters,
            )
          : ListView.separated(
              padding: EdgeInsetsDirectional.only(bottom: 24.h),
              itemCount: cards.length,
              separatorBuilder: (_, _) => AppSpacing.vSm,
              itemBuilder: (context, index) {
                final card = cards[index];
                return LibraryCardTile(
                  card: card,
                  onTap: () => onEdit(card),
                  onToggleFavorite: () => onToggleFavorite(card),
                  onDelete: () => onDelete(card),
                );
              },
            ),
    );
  }
}
