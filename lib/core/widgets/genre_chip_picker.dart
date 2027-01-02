import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/category_manager.dart';
import '../helpers/topic_localizer.dart';
import '../theming/app_colors.dart';
import '../theming/app_sizes.dart';
import '../theming/app_spacing.dart';
import '../theming/app_text_styles.dart';
import '../theming/app_theme_extension.dart';
import 'add_genre_dialog.dart';
import 'press_scale_widget.dart';

/// Compact horizontal topic selector with small dot indicators and inline "+".
class GenreChipPicker extends StatefulWidget {
  const GenreChipPicker({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
    this.extraCategories = const [],
    this.allowAdd = true,
  });

  final String selectedCategory;
  final ValueChanged<String> onSelected;
  final List<String> extraCategories;
  final bool allowAdd;

  @override
  State<GenreChipPicker> createState() => _GenreChipPickerState();
}

class _GenreChipPickerState extends State<GenreChipPicker> {
  List<String> _buildList() {
    final core = CategoryManager.getActiveCoreCategories();
    final custom = CategoryManager.getCustomCategories();
    return {
      ...core,
      ...custom,
      ...widget.extraCategories.where((c) => c.trim().isNotEmpty && c != 'All'),
    }.toList();
  }

  Future<void> _onAddPressed(List<String> existing) async {
    final added = await showAddGenreDialog(
      context,
      existingCategories: existing,
    );
    if (added == null || !mounted) return;
    final ok = await CategoryManager.addCustomCategory(added);
    if (ok && mounted) {
      setState(() {});
      widget.onSelected(added);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final categories = _buildList();

    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        for (final cat in categories)
          _TopicChip(
            label: localizeTopic(cat),
            dotColor: AppColors.dotForCategory(cat, colors.accent),
            isSelected: widget.selectedCategory == cat,
            onTap: () => widget.onSelected(cat),
          ),
        if (widget.allowAdd)
          PressScaleWidget(
            onTap: () => _onAddPressed(categories),
            child: Container(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: 12.w,
                vertical: 8.h,
              ),
              decoration: BoxDecoration(
                color: colors.elevatedSurface,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                border: Border.all(color: colors.hairline),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.add,
                    size: AppSizes.iconXs,
                    color: colors.accent,
                  ),
                  AppSpacing.hXs,
                  Text(
                    'topics.add_topic'.tr(),
                    style: AppTextStyles.label(context, color: colors.accent),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _TopicChip extends StatelessWidget {
  const _TopicChip({
    required this.label,
    required this.dotColor,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final Color dotColor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScaleWidget(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: EdgeInsetsDirectional.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? colors.accentSoft : colors.elevatedSurface,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(
            color: isSelected ? colors.accent : colors.hairline,
            width: isSelected
                ? AppSizes.selectedBorderWidth
                : AppSizes.hairlineWidth,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSizes.categoryDot,
              height: AppSizes.categoryDot,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            AppSpacing.hSm,
            Text(
              label,
              style: AppTextStyles.label(
                context,
                color: isSelected ? colors.textPrimary : colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
