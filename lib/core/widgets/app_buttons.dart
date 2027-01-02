import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../theming/app_sizes.dart';
import '../theming/app_spacing.dart';
import '../theming/app_text_styles.dart';
import '../theming/app_theme_extension.dart';
import 'press_scale_widget.dart';

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.height,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;
  final double? height;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null && !isLoading;
    final bg = backgroundColor ?? colors.accent;
    final fg = foregroundColor ?? colors.onAccent;

    final content = Container(
      height: height ?? AppSizes.buttonHeight,
      width: fullWidth ? double.infinity : null,
      padding: EdgeInsetsDirectional.symmetric(horizontal: 20.w),
      decoration: BoxDecoration(
        color: enabled ? bg : bg.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: bg.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading) ...[
            SizedBox(
              width: 16.r,
              height: 16.r,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(fg),
              ),
            ),
            AppSpacing.hSm,
          ] else if (icon != null) ...[
            Icon(icon, color: fg, size: AppSizes.iconSm),
            AppSpacing.hSm,
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.button(context, color: fg),
            ),
          ),
        ],
      ),
    );

    if (!enabled) return content;

    return PressScaleWidget(onTap: onPressed, child: content);
  }
}

class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
    this.height,
    this.textColor,
    this.borderColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;
  final double? height;
  final Color? textColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null;
    final fg = textColor ?? colors.textPrimary;

    final content = Container(
      height: height ?? AppSizes.buttonHeight,
      width: fullWidth ? double.infinity : null,
      padding: EdgeInsetsDirectional.symmetric(horizontal: 18.w),
      decoration: BoxDecoration(
        color: colors.elevatedSurface,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(
          color: borderColor ?? colors.hairline,
          width: AppSizes.hairlineWidth,
        ),
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, color: fg, size: AppSizes.iconSm),
            AppSpacing.hSm,
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.button(
                context,
                color: enabled ? fg : colors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );

    if (!enabled) return content;
    return PressScaleWidget(onTap: onPressed, child: content);
  }
}

class AppIconSquareButton extends StatelessWidget {
  const AppIconSquareButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.color,
    this.backgroundColor,
    this.size,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final Color? color;
  final Color? backgroundColor;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final button = PressScaleWidget(
      onTap: onPressed,
      child: Container(
        width: size ?? 40.r,
        height: size ?? 40.r,
        decoration: BoxDecoration(
          color: backgroundColor ?? colors.cardSurface,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: colors.hairline,
            width: AppSizes.hairlineWidth,
          ),
        ),
        child: Icon(
          icon,
          color: color ?? colors.textPrimary,
          size: AppSizes.iconSm,
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
