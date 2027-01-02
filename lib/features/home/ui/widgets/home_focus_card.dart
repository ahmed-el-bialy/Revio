import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_card.dart';

/// Primary calm action card anchored on today's due FSRS queue.
class HomeFocusCard extends StatelessWidget {
  const HomeFocusCard({
    super.key,
    required this.totalCards,
    required this.dueCards,
    required this.onStudyPressed,
    required this.onAddCardPressed,
    required this.onQuizPressed,
  });

  final int totalCards;
  final int dueCards;
  final VoidCallback onStudyPressed;
  final VoidCallback onAddCardPressed;
  final VoidCallback onQuizPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (totalCards == 0) {
      return AppCard(
        padding: EdgeInsetsDirectional.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'home.no_cards_title'.tr(),
              style: AppTextStyles.title(context),
            ),
            AppSpacing.vXs,
            Text(
              'home.no_cards_subtitle'.tr(),
              style: AppTextStyles.secondary(context),
            ),
            AppSpacing.vLg,
            AppPrimaryButton(
              label: 'home.add_first_card'.tr(),
              icon: CupertinoIcons.plus,
              onPressed: onAddCardPressed,
            ),
          ],
        ),
      );
    }

    final hasDue = dueCards > 0;

    return AppCard(
      padding: EdgeInsetsDirectional.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'home.due_today'.tr(),
                style: AppTextStyles.label(
                  context,
                  color: colors.textSecondary,
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 8.w,
                  vertical: 3.h,
                ),
                decoration: BoxDecoration(
                  color: hasDue
                      ? colors.accentSoft
                      : colors.success.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                ),
                child: Text(
                  hasDue ? '$dueCards' : '✓',
                  style: AppTextStyles.statNumber(
                    context,
                    size: 12,
                    color: hasDue ? colors.accent : colors.success,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.vSm,
          Text(
            hasDue ? '$dueCards' : '0',
            style: AppTextStyles.statNumber(context, size: 36),
          ),
          AppSpacing.vXs,
          Text(
            hasDue
                ? 'home.study_card_desc'.tr(args: ['$dueCards', '$totalCards'])
                : 'home.all_caught_up'.tr(),
            style: AppTextStyles.secondary(context),
          ),
          AppSpacing.vLg,
          Row(
            children: [
              Expanded(
                flex: 3,
                child: AppPrimaryButton(
                  label: hasDue ? 'home.study_now'.tr() : 'home.study_all'.tr(),
                  icon: CupertinoIcons.book_fill,
                  height: AppSizes.buttonHeightSm,
                  onPressed: onStudyPressed,
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                flex: 2,
                child: AppSecondaryButton(
                  label: 'nav.quiz'.tr(),
                  icon: CupertinoIcons.checkmark_shield,
                  height: AppSizes.buttonHeightSm,
                  onPressed: onQuizPressed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
