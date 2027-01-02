import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/genre_chip_picker.dart';

class FlashcardFormFields extends StatelessWidget {
  const FlashcardFormFields({
    super.key,
    required this.frontController,
    required this.backController,
    required this.hintController,
    required this.selectedCategory,
    required this.isFavorite,
    required this.onCategoryChanged,
    required this.onFavoriteChanged,
    this.frontError,
    this.backError,
  });

  final TextEditingController frontController;
  final TextEditingController backController;
  final TextEditingController hintController;
  final String selectedCategory;
  final bool isFavorite;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<bool> onFavoriteChanged;
  final String? frontError;
  final String? backError;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('card_form.front_label'.tr(), style: AppTextStyles.label(context)),
        AppSpacing.vSm,
        TextField(
          controller: frontController,
          minLines: 2,
          maxLines: 4,
          style: AppTextStyles.body(context),
          decoration: InputDecoration(
            hintText: 'card_form.front_hint'.tr(),
            errorText: frontError,
          ),
        ),
        AppSpacing.vLg,
        Text('card_form.back_label'.tr(), style: AppTextStyles.label(context)),
        AppSpacing.vSm,
        TextField(
          controller: backController,
          minLines: 2,
          maxLines: 4,
          style: AppTextStyles.body(context),
          decoration: InputDecoration(
            hintText: 'card_form.back_hint'.tr(),
            errorText: backError,
          ),
        ),
        AppSpacing.vLg,
        Text('card_form.hint_label'.tr(), style: AppTextStyles.label(context)),
        AppSpacing.vSm,
        TextField(
          controller: hintController,
          maxLines: 2,
          style: AppTextStyles.body(context),
          decoration: InputDecoration(hintText: 'card_form.hint_hint'.tr()),
        ),
        AppSpacing.vLg,
        Text('card_form.topic_label'.tr(), style: AppTextStyles.label(context)),
        AppSpacing.vSm,
        GenreChipPicker(
          selectedCategory: selectedCategory,
          onSelected: onCategoryChanged,
        ),
        AppSpacing.vLg,
        AppCard(
          onTap: () => onFavoriteChanged(!isFavorite),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              Container(
                width: AppSizes.minTapTarget,
                height: AppSizes.minTapTarget,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isFavorite ? colors.favoriteSoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: Icon(
                  isFavorite ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                  size: AppSizes.iconSm,
                  color: isFavorite ? colors.favorite : colors.textSecondary,
                ),
              ),
              AppSpacing.hMd,
              Expanded(
                child: Text(
                  'card_form.favorite_label'.tr(),
                  style: AppTextStyles.body(context, weight: FontWeight.w500),
                ),
              ),
              Switch.adaptive(value: isFavorite, onChanged: onFavoriteChanged),
            ],
          ),
        ),
      ],
    );
  }
}
