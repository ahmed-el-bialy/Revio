import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../theming/app_sizes.dart';
import '../theming/app_spacing.dart';
import '../theming/app_text_styles.dart';
import '../theming/app_theme_extension.dart';

class SnackBarHelper {
  const SnackBarHelper._();

  static void showSuccess(BuildContext context, String message) {
    _show(
      context,
      message,
      icon: CupertinoIcons.check_mark_circled_solid,
      accentColor: context.colors.success,
    );
  }

  static void showError(BuildContext context, String message) {
    _show(
      context,
      message,
      icon: CupertinoIcons.exclamationmark_circle_fill,
      accentColor: context.colors.error,
    );
  }

  static void showInfo(BuildContext context, String message) {
    _show(
      context,
      message,
      icon: CupertinoIcons.info_circle_fill,
      accentColor: context.colors.accent,
    );
  }

  static void _show(
    BuildContext context,
    String message, {
    required IconData icon,
    required Color accentColor,
  }) {
    final colors = context.colors;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: accentColor, size: AppSizes.iconSm),
            AppSpacing.hMd,
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.body(context, weight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: colors.elevatedSurface,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 16.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          side: BorderSide(color: colors.hairline),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
