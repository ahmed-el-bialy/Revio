import 'package:material_ui/material_ui.dart';

import '../theming/app_sizes.dart';
import '../theming/app_theme_extension.dart';
import 'press_scale_widget.dart';

/// Quiet hairline-bordered surface container used across both Dark and Light modes.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding,
    this.color,
    this.borderColor,
    this.borderRadius,
    this.borderWidth = AppSizes.hairlineWidth,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final double? borderRadius;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = borderRadius ?? AppSizes.radiusLg;

    final surface = Container(
      padding: padding ?? EdgeInsetsDirectional.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: color ?? colors.cardSurface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? colors.hairline,
          width: borderWidth,
        ),
      ),
      child: child,
    );

    if (onTap == null && onLongPress == null) {
      return surface;
    }

    return PressScaleWidget(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(radius),
      child: surface,
    );
  }
}
