import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../quiz/data/models/quiz_result_model.dart';
import '../../../quiz/ui/helpers/quiz_mode_label.dart';

class HomeRecentQuizCard extends StatelessWidget {
  const HomeRecentQuizCard({
    super.key,
    required this.result,
    required this.onTap,
  });

  final QuizResultModel result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pct = result.scorePercentage.round();
    final chevron = context.isRtl
        ? CupertinoIcons.chevron_left
        : CupertinoIcons.chevron_right;
    final dateStr = DateFormat.MMMd(context.locale.languageCode)
        .format(result.timestamp);
    final scoreColor = pct >= 80
        ? colors.success
        : (pct >= 50 ? colors.warning : colors.error);

    return AppCard(
      onTap: onTap,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: 16.w,
        vertical: 14.h,
      ),
      child: Row(
        children: [
          Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: scoreColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: Center(
              child: Text(
                '$pct%',
                style: AppTextStyles.statNumber(
                  context,
                  size: 14,
                  color: scoreColor,
                ),
              ),
            ),
          ),
          AppSpacing.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizedQuizModeName(result.modeName),
                  style: AppTextStyles.subtitle(context),
                ),
                AppSpacing.vXs,
                Text(
                  '${'home.score_summary'.tr(args: ['${result.correctCount}', '${result.totalCards}'])} · $dateStr',
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          Icon(chevron, size: AppSizes.iconXs, color: colors.textMuted),
        ],
      ),
    );
  }
}
