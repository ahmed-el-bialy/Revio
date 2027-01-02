import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_card.dart';

/// Tappable summary card that opens the topic filter sheet.
class QuizTopicFilterCard extends StatelessWidget {
  const QuizTopicFilterCard({
    super.key,
    required this.topicsLabel,
    required this.cardCount,
    required this.onTap,
  });

  final String topicsLabel;
  final int cardCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final chevron = context.isRtl
        ? CupertinoIcons.chevron_left
        : CupertinoIcons.chevron_right;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsetsDirectional.all(14.w),
      child: Row(
        children: [
          Icon(
            CupertinoIcons.tag,
            size: AppSizes.iconSm,
            color: colors.textSecondary,
          ),
          AppSpacing.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(topicsLabel, style: AppTextStyles.subtitle(context)),
                AppSpacing.vXs,
                Text(
                  cardCount == 1
                      ? 'common.card_singular'.tr()
                      : 'common.cards_count'.tr(args: ['$cardCount']),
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
