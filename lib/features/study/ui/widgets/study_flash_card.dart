import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flip_card_plus/flip_card_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/helpers/topic_localizer.dart';
import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_action_icon_button.dart';
import '../../../cards/data/models/card_model.dart';

class StudyFlashCard extends StatelessWidget {
  const StudyFlashCard({
    super.key,
    required this.card,
    required this.controller,
    required this.showHint,
    required this.isDue,
    required this.onToggleHint,
    required this.onToggleFavorite,
    required this.onFlipDone,
  });

  final CardModel card;
  final FlipCardPlusController controller;
  final bool showHint;
  final bool isDue;
  final VoidCallback onToggleHint;
  final VoidCallback onToggleFavorite;
  final ValueChanged<bool> onFlipDone;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSizes.radiusXl);

    return FlipCardPlus(
      key: ValueKey(card.id),
      controller: controller,
      fill: Fill.back,
      direction: Axis.horizontal,
      initialSide: CardSide.front,
      rtlAware: true,
      useRepaintBoundary: true,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      duration: const Duration(milliseconds: 360),
      onFlipDone: (side) => onFlipDone(side == CardSide.back),
      front: _CardFaceView(
        card: card,
        sideLabel: 'study.front'.tr(),
        text: card.front,
        isDue: isDue,
        isBack: false,
        showHint: showHint,
        onToggleHint: onToggleHint,
        onToggleFavorite: onToggleFavorite,
      ),
      back: _CardFaceView(
        card: card,
        sideLabel: 'study.back'.tr(),
        text: card.back,
        isDue: isDue,
        isBack: true,
        showHint: false,
        onToggleHint: onToggleHint,
        onToggleFavorite: onToggleFavorite,
      ),
    );
  }
}

class _CardFaceView extends StatelessWidget {
  const _CardFaceView({
    required this.card,
    required this.sideLabel,
    required this.text,
    required this.isDue,
    required this.isBack,
    required this.showHint,
    required this.onToggleHint,
    required this.onToggleFavorite,
  });

  final CardModel card;
  final String sideLabel;
  final String text;
  final bool isDue;
  final bool isBack;
  final bool showHint;
  final VoidCallback onToggleHint;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasHint = (card.hint ?? '').trim().isNotEmpty;
    final isFav = card.isFavorite ?? false;
    final dotColor = context.topicColor(card.category);

    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.all(20.w),
      decoration: BoxDecoration(
        color: isBack ? colors.elevatedSurface : colors.cardSurface,
        borderRadius: BorderRadius.circular(AppSizes.radiusXl),
        border: Border.all(
          color: isBack
              ? colors.accent.withValues(alpha: 0.35)
              : colors.hairline,
          width: AppSizes.hairlineWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
              Flexible(
                child: Text(
                  localizeTopic(card.category),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(
                    context,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 8.w,
                  vertical: 3.h,
                ),
                decoration: BoxDecoration(
                  color: isBack ? colors.accentSoft : colors.scaffoldBg,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                ),
                child: Text(
                  sideLabel,
                  style: AppTextStyles.caption(
                    context,
                    color: isBack ? colors.accent : colors.textMuted,
                  ),
                ),
              ),
              AppSpacing.hXs,
              AppActionIconButton(
                onPressed: onToggleFavorite,
                tooltip: isFav
                    ? 'common.remove_from_favorites'.tr()
                    : 'common.add_to_favorites'.tr(),
                color: isFav ? colors.favorite : colors.textSecondary,
                backgroundColor: isFav ? colors.favoriteSoft : null,
                icon: isFav ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.cardBody(
                    context,
                    size: isBack ? 19 : 22,
                  ),
                ),
              ),
            ),
          ),
          if (!isBack && hasHint) ...[
            if (showHint)
              Container(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 12.w,
                  vertical: 8.h,
                ),
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                ),
                child: Text(
                  card.hint!.trim(),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.secondary(
                    context,
                    color: colors.textPrimary,
                  ),
                ),
              )
            else
              Center(
                child: TextButton.icon(
                  onPressed: onToggleHint,
                  icon: Icon(CupertinoIcons.lightbulb, size: AppSizes.iconXs),
                  label: Text('study.show_hint'.tr()),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.textSecondary,
                  ),
                ),
              ),
          ],
          if (!isBack) ...[
            AppSpacing.vSm,
            Text(
              'study.tap_to_flip'.tr(),
              textAlign: TextAlign.center,
              style: AppTextStyles.caption(context),
            ),
          ],
        ],
      ),
    );
  }
}
