import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../theming/app_sizes.dart';
import '../theming/app_spacing.dart';
import '../theming/app_text_styles.dart';
import '../theming/app_theme_extension.dart';
import 'app_buttons.dart';

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Center(
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: 28.w,
          vertical: 24.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56.r,
              height: 56.r,
              decoration: BoxDecoration(
                color: colors.elevatedSurface,
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(color: colors.hairline),
              ),
              child: Icon(icon, size: 26.sp, color: colors.textMuted),
            ),
            AppSpacing.vLg,
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.title(context),
            ),
            AppSpacing.vSm,
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.secondary(context),
            ),
            if (actionLabel != null && onAction != null) ...[
              AppSpacing.vXl,
              AppPrimaryButton(
                label: actionLabel!,
                icon: actionIcon,
                fullWidth: false,
                height: AppSizes.buttonHeightSm,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
