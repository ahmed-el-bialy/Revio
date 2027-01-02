import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_card.dart';

class HomeStatStrip extends StatelessWidget {
  const HomeStatStrip({
    super.key,
    required this.totalCards,
    required this.favoritesCount,
    required this.streakDays,
  });

  final int totalCards;
  final int favoritesCount;
  final int streakDays;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      padding: EdgeInsetsDirectional.symmetric(vertical: 14.h, horizontal: 8.w),
      child: Row(
        children: [
          Expanded(
            child: _StatCell(
              value: '$totalCards',
              label: 'home.total_cards'.tr(),
            ),
          ),
          Container(width: 1, height: 28.h, color: colors.hairline),
          Expanded(
            child: _StatCell(
              value: '$favoritesCount',
              label: 'home.favorites'.tr(),
            ),
          ),
          Container(width: 1, height: 28.h, color: colors.hairline),
          Expanded(
            child: _StatCell(
              value: 'home.days'.tr(args: ['$streakDays']),
              label: 'home.streak'.tr(),
              highlight: streakDays > 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.value,
    required this.label,
    this.highlight = false,
  });

  final String value;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: AppTextStyles.statNumber(
            context,
            size: 20,
            color: highlight ? colors.accent : colors.textPrimary,
          ),
        ),
        AppSpacing.vXs,
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption(context),
        ),
      ],
    );
  }
}
