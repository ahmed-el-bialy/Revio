import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../theming/app_sizes.dart';
import '../../theming/app_spacing.dart';
import '../../theming/app_text_styles.dart';
import '../../theming/app_theme_extension.dart';
import '../../widgets/press_scale_widget.dart';

class FilterOptionTile extends StatelessWidget {
  const FilterOptionTile({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.subtitle,
    this.count,
    this.dotColor,
    this.leadingIcon,
  });

  final String label;
  final String? subtitle;
  final int? count;
  final Color? dotColor;
  final IconData? leadingIcon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScaleWidget(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: 14.w,
          vertical: 12.h,
        ),
        decoration: BoxDecoration(
          color: isSelected ? colors.accentSoft : colors.cardSurface,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: isSelected ? colors.accent : colors.hairline,
            width: isSelected
                ? AppSizes.selectedBorderWidth
                : AppSizes.hairlineWidth,
          ),
        ),
        child: Row(
          children: [
            if (leadingIcon != null)
              Icon(
                leadingIcon,
                size: AppSizes.iconSm,
                color: isSelected ? colors.accent : colors.textSecondary,
              )
            else if (dotColor != null)
              Container(
                width: AppSizes.categoryDot + 2,
                height: AppSizes.categoryDot + 2,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            AppSpacing.hMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.subtitle(
                      context,
                      color: isSelected
                          ? colors.textPrimary
                          : colors.textSecondary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    AppSpacing.vXs,
                    Text(subtitle!, style: AppTextStyles.caption(context)),
                  ],
                ],
              ),
            ),
            if (count != null) ...[
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 8.w,
                  vertical: 2.h,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? colors.accent.withValues(alpha: 0.16)
                      : colors.elevatedSurface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                ),
                child: Text(
                  '$count',
                  style: AppTextStyles.statNumber(
                    context,
                    size: 12,
                    color: isSelected ? colors.accent : colors.textSecondary,
                  ),
                ),
              ),
              AppSpacing.hSm,
            ],
            Icon(
              isSelected
                  ? CupertinoIcons.checkmark_alt_circle_fill
                  : CupertinoIcons.circle,
              size: AppSizes.iconSm,
              color: isSelected ? colors.accent : colors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
