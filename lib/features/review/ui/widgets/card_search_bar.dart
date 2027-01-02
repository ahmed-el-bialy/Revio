import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_buttons.dart';

class CardSearchBar extends StatelessWidget {
  const CardSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.onFilterTap,
    required this.hasActiveFilter,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onFilterTap;
  final bool hasActiveFilter;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 44.h,
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: AppTextStyles.body(context),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'library.search_hint'.tr(),
                fillColor: colors.cardSurface,
                contentPadding: EdgeInsetsDirectional.symmetric(
                  horizontal: 12.w,
                  vertical: 10.h,
                ),
                prefixIcon: Icon(
                  CupertinoIcons.search,
                  size: AppSizes.iconSm,
                  color: colors.textMuted,
                ),
                suffixIcon: controller.text.isNotEmpty
                    ? IconButton(
                        onPressed: onClear,
                        icon: Icon(
                          CupertinoIcons.xmark_circle_fill,
                          size: AppSizes.iconXs + 2,
                          color: colors.textMuted,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ),
        AppSpacing.hSm,
        AppIconSquareButton(
          icon: CupertinoIcons.line_horizontal_3_decrease,
          tooltip: 'library.filter'.tr(),
          size: 44.h,
          color: hasActiveFilter ? colors.accent : colors.textPrimary,
          backgroundColor: hasActiveFilter
              ? colors.accentSoft
              : colors.cardSurface,
          onPressed: onFilterTap,
        ),
      ],
    );
  }
}
