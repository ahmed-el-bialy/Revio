import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theming/app_sizes.dart';
import '../theming/app_spacing.dart';
import '../theming/app_text_styles.dart';
import '../theming/app_theme_extension.dart';
import 'press_scale_widget.dart';

class AppDrawerTile extends StatelessWidget {
  const AppDrawerTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final chevronIcon = context.isRtl
        ? CupertinoIcons.chevron_left
        : CupertinoIcons.chevron_right;

    return PressScaleWidget(
      onTap: onTap,
      child: Container(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: 12.w,
          vertical: 12.h,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        child: Row(
          children: [
            Icon(icon, size: AppSizes.iconMd, color: colors.textSecondary),
            AppSpacing.hMd,
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.body(context, weight: FontWeight.w500),
              ),
            ),
            trailing ??
                Icon(
                  chevronIcon,
                  size: AppSizes.iconXs,
                  color: colors.textMuted,
                ),
          ],
        ),
      ),
    );
  }
}
