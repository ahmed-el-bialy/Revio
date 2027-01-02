import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/topic_localizer.dart';
import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_action_icon_button.dart';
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
    final dotColor = context.topicColor(card.category);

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
              AppActionIconButton(
                onPressed: onToggleFavorite,
                tooltip: isFav
                    ? 'common.remove_from_favorites'.tr()
                    : 'common.add_to_favorites'.tr(),
                color: isFav ? colors.favorite : colors.textSecondary,
                backgroundColor: isFav ? colors.favoriteSoft : null,
                icon: isFav ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
              ),
              AppActionIconButton(
                onPressed: onDelete,
                tooltip: 'common.delete'.tr(),
                color: colors.error,
                icon: CupertinoIcons.trash,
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
