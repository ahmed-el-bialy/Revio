import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_card.dart';

class HomeDailyGoalCard extends StatelessWidget {
  const HomeDailyGoalCard({
    super.key,
    required this.reviewedToday,
    this.targetGoal = 20,
  });

  final int reviewedToday;
  final int targetGoal;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final progress = (targetGoal > 0 ? reviewedToday / targetGoal : 0.0).clamp(
      0.0,
      1.0,
    );
    final isCompleted = reviewedToday >= targetGoal && targetGoal > 0;

    return AppCard(
      padding: EdgeInsetsDirectional.all(16.w),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 44.r,
                height: 44.r,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 4.r,
                  backgroundColor: colors.hairline,
                  color: isCompleted ? colors.success : colors.accent,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Icon(
                isCompleted
                    ? CupertinoIcons.checkmark_seal_fill
                    : CupertinoIcons.flame_fill,
                size: 20.sp,
                color: isCompleted ? colors.success : colors.accent,
              ),
            ],
          ),
          AppSpacing.hLg,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'home.daily_goal'.tr(),
                      style: AppTextStyles.subtitle(context),
                    ),
                    Text(
                      '$reviewedToday / $targetGoal',
                      style: AppTextStyles.statNumber(
                        context,
                        size: 14,
                        color: isCompleted
                            ? colors.success
                            : colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                AppSpacing.vXs,
                Text(
                  isCompleted
                      ? 'home.goal_completed'.tr()
                      : 'home.goal_progress'.tr(
                          args: ['$reviewedToday', '$targetGoal'],
                        ),
                  style: AppTextStyles.caption(
                    context,
                    color: isCompleted ? colors.success : colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
