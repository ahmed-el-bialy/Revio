import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/topic_localizer.dart';
import '../theming/app_sizes.dart';
import '../theming/app_spacing.dart';
import '../theming/app_text_styles.dart';
import '../theming/app_theme_extension.dart';
import 'press_scale_widget.dart';

class ActiveFilterBanner extends StatelessWidget {
  const ActiveFilterBanner({
    super.key,
    required this.selectedCategories,
    required this.onlyFavorites,
    this.onlyDue = false,
    required this.onClear,
  });

  final Set<String> selectedCategories;
  final bool onlyFavorites;
  final bool onlyDue;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final hasCategories =
        selectedCategories.isNotEmpty && !selectedCategories.contains('All');
    if (!hasCategories && !onlyFavorites && !onlyDue) {
      return const SizedBox.shrink();
    }

    final colors = context.colors;
    final tags = <String>[
      if (onlyDue) 'common.due_only'.tr(),
      if (onlyFavorites) 'common.favorites_only'.tr(),
      if (hasCategories) ...selectedCategories.map(localizeTopic),
    ];

    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: 10.h),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final tag in tags) ...[
                    Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: colors.accentSoft,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        border: Border.all(
                          color: colors.accent.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        tag,
                        style: AppTextStyles.caption(
                          context,
                          color: colors.accent,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                    AppSpacing.hSm,
                  ],
                ],
              ),
            ),
          ),
          PressScaleWidget(
            onTap: onClear,
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: 8.w,
                vertical: 4.h,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.xmark_circle_fill,
                    size: AppSizes.iconXs,
                    color: colors.textMuted,
                  ),
                  AppSpacing.hXs,
                  Text(
                    'common.reset'.tr(),
                    style: AppTextStyles.caption(
                      context,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
