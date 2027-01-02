import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';

/// Compact icon + title label used above settings controls.
class SettingsLabel extends StatelessWidget {
  const SettingsLabel({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Icon(icon, size: AppSizes.iconSm, color: colors.textSecondary),
        AppSpacing.hSm,
        Expanded(child: Text(label, style: AppTextStyles.body(context))),
      ],
    );
  }
}
