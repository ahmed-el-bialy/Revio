import 'package:material_ui/material_ui.dart';

import '../theming/app_sizes.dart';

/// Compact card/row action with a guaranteed 44px hit target.
///
/// The visual icon stays small while the tap area remains accessible. A soft
/// [backgroundColor] can communicate state without relying on color alone.
class AppActionIconButton extends StatelessWidget {
  const AppActionIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.color,
    this.backgroundColor,
    this.iconSize = 18,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color color;
  final Color? backgroundColor;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      iconSize: iconSize,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints.tightFor(
        width: AppSizes.minTapTarget,
        height: AppSizes.minTapTarget,
      ),
      style: IconButton.styleFrom(
        backgroundColor: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
      ),
      icon: Icon(icon, color: color),
    );
  }
}
