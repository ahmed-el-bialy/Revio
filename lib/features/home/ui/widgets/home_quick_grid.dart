import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_card.dart';

class HomeQuickGrid extends StatelessWidget {
  const HomeQuickGrid({
    super.key,
    required this.onTopicsTap,
    required this.onHistoryTap,
    required this.onLibraryTap,
  });

  final VoidCallback onTopicsTap;
  final VoidCallback onHistoryTap;
  final VoidCallback onLibraryTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickTile(
            icon: CupertinoIcons.tag,
            label: 'home.manage_topics'.tr(),
            onTap: onTopicsTap,
          ),
        ),
        AppSpacing.hSm,
        Expanded(
          child: _QuickTile(
            icon: CupertinoIcons.clock,
            label: 'home.view_history'.tr(),
            onTap: onHistoryTap,
          ),
        ),
        AppSpacing.hSm,
        Expanded(
          child: _QuickTile(
            icon: CupertinoIcons.collections,
            label: 'home.open_library'.tr(),
            onTap: onLibraryTap,
          ),
        ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsetsDirectional.symmetric(vertical: 14.h, horizontal: 8.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.iconMd, color: colors.textSecondary),
          AppSpacing.vSm,
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label(context, color: colors.textPrimary),
          ),
        ],
      ),
    );
  }
}
