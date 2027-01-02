import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_card.dart';

class QuizModeCard extends StatelessWidget {
  const QuizModeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      onTap: onTap,
      color: isSelected ? colors.accentSoft : colors.cardSurface,
      borderColor: isSelected ? colors.accent : colors.hairline,
      borderWidth: isSelected
          ? AppSizes.selectedBorderWidth
          : AppSizes.hairlineWidth,
      padding: EdgeInsetsDirectional.all(14.w),
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: isSelected
                  ? colors.accent.withValues(alpha: 0.16)
                  : colors.elevatedSurface,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
            child: Icon(
              icon,
              size: AppSizes.iconMd,
              color: isSelected ? colors.accent : colors.textSecondary,
            ),
          ),
          AppSpacing.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.subtitle(context)),
                AppSpacing.vXs,
                Text(description, style: AppTextStyles.caption(context)),
              ],
            ),
          ),
          AppSpacing.hSm,
          Icon(
            isSelected
                ? CupertinoIcons.checkmark_alt_circle_fill
                : CupertinoIcons.circle,
            size: AppSizes.iconSm,
            color: isSelected ? colors.accent : colors.textMuted,
          ),
        ],
      ),
    );
  }
}
