import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/helpers/topic_localizer.dart';
import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../cards/data/models/card_model.dart';

class LibraryCardTile extends StatelessWidget {
  const LibraryCardTile({
    super.key,
    required this.card,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onDelete,
  });

  final CardModel card;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isFav = card.isFavorite ?? false;
    final dotColor = AppColors.dotForCategory(card.category, colors.accent);

    return AppCard(
      onTap: onTap,
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 8.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.categoryDot,
                height: AppSizes.categoryDot,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: Text(
                  localizeTopic(card.category),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(
                    context,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              IconButton(
                onPressed: onToggleFavorite,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.all(6.r),
                icon: Icon(
                  isFav ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                  size: AppSizes.iconSm,
                  color: isFav ? colors.accent : colors.textMuted,
                ),
              ),
              IconButton(
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.all(6.r),
                icon: Icon(
                  CupertinoIcons.trash,
                  size: AppSizes.iconXs + 2,
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
          AppSpacing.vXs,
          Padding(
            padding: EdgeInsetsDirectional.only(end: 6.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.front,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.subtitle(context),
                ),
                AppSpacing.vXs,
                Text(
                  card.back,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.secondary(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
