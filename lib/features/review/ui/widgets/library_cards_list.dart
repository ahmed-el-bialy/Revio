import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../cards/data/models/card_model.dart';
import '../../../cards/logic/get_all_cards_cubit.dart';
import 'edit_card_bottom_sheet.dart';
import 'library_card_tile.dart';
import 'library_empty_state.dart';

class LibraryCardsList extends StatelessWidget {
  const LibraryCardsList({
    super.key,
    required this.filteredCards,
    required this.hasCardsOverall,
    required this.onAddCard,
    required this.onResetFilters,
    required this.onDeleteCard,
  });

  final List<CardModel> filteredCards;
  final bool hasCardsOverall;
  final VoidCallback onAddCard;
  final VoidCallback onResetFilters;
  final ValueChanged<CardModel> onDeleteCard;

  @override
  Widget build(BuildContext context) {
    if (filteredCards.isEmpty) {
      return LibraryEmptyState(
        hasCards: hasCardsOverall,
        onAddCard: onAddCard,
        onResetFilters: onResetFilters,
      );
    }

    return ListView.separated(
      padding: EdgeInsetsDirectional.only(bottom: 24.h),
      itemCount: filteredCards.length,
      separatorBuilder: (_, _) => AppSpacing.vSm,
      itemBuilder: (context, index) {
        final card = filteredCards[index];
        return LibraryCardTile(
          card: card,
          onTap: () => showEditCardSheet(context, card),
          onToggleFavorite: () =>
              context.read<GetAllCardsCubit>().toggleFavorite(card.id),
          onDelete: () => onDeleteCard(card),
        );
      },
    );
  }
}
