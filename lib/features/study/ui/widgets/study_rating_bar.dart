import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/press_scale_widget.dart';
import '../../data/fsrs_repo.dart';

class StudyRatingBar extends StatelessWidget {
  const StudyRatingBar({
    super.key,
    required this.cardId,
    required this.fsrsRepo,
    required this.onRate,
  });

  final String cardId;
  final FsrsRepo fsrsRepo;
  final ValueChanged<fsrs.Rating> onRate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'study.rate_prompt'.tr(),
          style: AppTextStyles.caption(context, color: colors.textSecondary),
        ),
        AppSpacing.vSm,
        Row(
          children: [
            Expanded(
              child: _RateButton(
                label: 'study.again'.tr(),
                interval: fsrsRepo.previewInterval(cardId, fsrs.Rating.again),
                color: colors.error,
                onTap: () => onRate(fsrs.Rating.again),
              ),
            ),
            AppSpacing.hSm,
            Expanded(
              child: _RateButton(
                label: 'study.hard'.tr(),
                interval: fsrsRepo.previewInterval(cardId, fsrs.Rating.hard),
                color: colors.warning,
                onTap: () => onRate(fsrs.Rating.hard),
              ),
            ),
            AppSpacing.hSm,
            Expanded(
              child: _RateButton(
                label: 'study.good'.tr(),
                interval: fsrsRepo.previewInterval(cardId, fsrs.Rating.good),
                color: colors.accent,
                onTap: () => onRate(fsrs.Rating.good),
              ),
            ),
            AppSpacing.hSm,
            Expanded(
              child: _RateButton(
                label: 'study.easy'.tr(),
                interval: fsrsRepo.previewInterval(cardId, fsrs.Rating.easy),
                color: colors.success,
                onTap: () => onRate(fsrs.Rating.easy),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RateButton extends StatelessWidget {
  const _RateButton({
    required this.label,
    required this.interval,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String interval;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScaleWidget(
      onTap: onTap,
      child: Container(
        padding: EdgeInsetsDirectional.symmetric(
          vertical: 10.h,
          horizontal: 4.w,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label(context, color: color),
            ),
            AppSpacing.vXs,
            Text(
              interval,
              style: AppTextStyles.caption(
                context,
                color: color.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
