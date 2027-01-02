import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_buttons.dart';

class StudyProgressRow extends StatelessWidget {
  const StudyProgressRow({
    super.key,
    required this.currentIndex,
    required this.total,
    required this.canUndo,
    required this.onUndo,
    required this.onShuffle,
  });

  final int currentIndex;
  final int total;
  final bool canUndo;
  final VoidCallback onUndo;
  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final progress = total > 0
        ? ((currentIndex + 1) / total).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      children: [
        Row(
          children: [
            Text(
              'study.card_position'.tr(args: ['${currentIndex + 1}', '$total']),
              style: AppTextStyles.statNumber(
                context,
                size: 13,
                color: colors.textSecondary,
              ),
            ),
            const Spacer(),
            if (canUndo) ...[
              AppIconSquareButton(
                icon: CupertinoIcons.arrow_uturn_left,
                tooltip: 'study.undo'.tr(),
                size: 36.r,
                onPressed: onUndo,
              ),
              AppSpacing.hSm,
            ],
            if (total > 1)
              AppIconSquareButton(
                icon: CupertinoIcons.shuffle,
                tooltip: 'common.shuffle'.tr(),
                size: 36.r,
                onPressed: onShuffle,
              ),
          ],
        ),
        AppSpacing.vSm,
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 4.h,
            backgroundColor: colors.elevatedSurface,
            valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
          ),
        ),
      ],
    );
  }
}
