import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_card.dart';

/// Favorite-only quiz filter with a clearly selected favorite state.
class QuizFavoritesFilterCard extends StatelessWidget {
  const QuizFavoritesFilterCard({
    super.key,
    required this.favoritesOnly,
    required this.favoriteCount,
    required this.onChanged,
  });

  final bool favoritesOnly;
  final int favoriteCount;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      onTap: () => onChanged(!favoritesOnly),
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: 14.w,
        vertical: 10.h,
      ),
      child: Row(
        children: [
          Container(
            width: AppSizes.minTapTarget,
            height: AppSizes.minTapTarget,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: favoritesOnly ? colors.favoriteSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: Icon(
              favoritesOnly ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
              size: AppSizes.iconSm,
              color: favoritesOnly ? colors.favorite : colors.textSecondary,
            ),
          ),
          AppSpacing.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'quiz.favorites_only'.tr(),
                  style: AppTextStyles.subtitle(context),
                ),
                Text(
                  'quiz.favorites_only_desc'.tr(args: ['$favoriteCount']),
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          Switch.adaptive(value: favoritesOnly, onChanged: onChanged),
        ],
      ),
    );
  }
}
