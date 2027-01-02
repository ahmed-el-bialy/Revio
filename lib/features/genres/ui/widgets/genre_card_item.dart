import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/topic_localizer.dart';
import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_action_icon_button.dart';
import '../../../../core/widgets/app_card.dart';

class GenreCardItem extends StatelessWidget {
  const GenreCardItem({
    super.key,
    required this.category,
    required this.cardCount,
    required this.isSystemDefault,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  final String category;
  final int cardCount;
  final bool isSystemDefault;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dotColor = context.topicColor(category);
    final countText = cardCount == 1
        ? 'common.card_singular'.tr()
        : 'common.cards_count'.tr(args: ['$cardCount']);

    return AppCard(
      onTap: onTap,
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 6.w, 12.h),
      child: Row(
        children: [
          Container(
            width: 10.r,
            height: 10.r,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          AppSpacing.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizeTopic(category),
                  style: AppTextStyles.subtitle(context),
                ),
                AppSpacing.vXs,
                Text(countText, style: AppTextStyles.caption(context)),
              ],
            ),
          ),
          if (!isSystemDefault) ...[
            AppActionIconButton(
              onPressed: onRename,
              tooltip: 'common.rename'.tr(),
              color: colors.textSecondary,
              icon: CupertinoIcons.pencil,
            ),
            AppActionIconButton(
              onPressed: onDelete,
              tooltip: 'common.delete'.tr(),
              color: colors.error,
              icon: CupertinoIcons.trash,
            ),
          ] else
            Padding(
              padding: EdgeInsetsDirectional.only(end: 8.w),
              child: Icon(
                context.isRtl
                    ? CupertinoIcons.chevron_left
                    : CupertinoIcons.chevron_right,
                size: AppSizes.iconXs,
                color: colors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}
