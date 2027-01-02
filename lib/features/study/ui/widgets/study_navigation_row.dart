import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/theming/app_theme_extension.dart';

class StudyNavigationRow extends StatelessWidget {
  const StudyNavigationRow({
    super.key,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    required this.onReveal,
  });

  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    final prevIcon = context.isRtl
        ? CupertinoIcons.chevron_right
        : CupertinoIcons.chevron_left;
    final nextIcon = context.isRtl
        ? CupertinoIcons.chevron_left
        : CupertinoIcons.chevron_right;

    return Row(
      children: [
        AppIconSquareButton(
          icon: prevIcon,
          tooltip: 'common.previous'.tr(),
          size: AppSizes.buttonHeightSm,
          color: canGoPrevious
              ? context.colors.textPrimary
              : context.colors.textMuted,
          onPressed: canGoPrevious ? onPrevious : () {},
        ),
        AppSpacing.hMd,
        Expanded(
          child: AppPrimaryButton(
            label: 'study.back'.tr(),
            icon: CupertinoIcons.arrow_2_circlepath,
            height: AppSizes.buttonHeightSm,
            onPressed: onReveal,
          ),
        ),
        AppSpacing.hMd,
        AppIconSquareButton(
          icon: nextIcon,
          tooltip: 'common.next'.tr(),
          size: AppSizes.buttonHeightSm,
          color: canGoNext
              ? context.colors.textPrimary
              : context.colors.textMuted,
          onPressed: canGoNext ? onNext : () {},
        ),
      ],
    );
  }
}
