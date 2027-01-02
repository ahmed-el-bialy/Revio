import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/press_scale_widget.dart';

class QuizOptionsView extends StatelessWidget {
  const QuizOptionsView({
    super.key,
    required this.options,
    required this.correctAnswer,
    required this.selectedOption,
    required this.isAnswered,
    required this.onSelect,
  });

  final List<String> options;
  final String correctAnswer;
  final String? selectedOption;
  final bool isAnswered;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < options.length; i++) ...[
          Builder(
            builder: (context) {
              final opt = options[i];
              final isCorrect = opt.trim() == correctAnswer.trim();
              final isPicked = selectedOption?.trim() == opt.trim();

              var bg = colors.cardSurface;
              var border = colors.hairline;
              var fg = colors.textPrimary;
              IconData? statusIcon;
              Color? statusColor;

              if (isAnswered) {
                if (isCorrect) {
                  bg = colors.success.withValues(alpha: 0.14);
                  border = colors.success;
                  statusIcon = CupertinoIcons.check_mark_circled_solid;
                  statusColor = colors.success;
                } else if (isPicked) {
                  bg = colors.error.withValues(alpha: 0.14);
                  border = colors.error;
                  statusIcon = CupertinoIcons.xmark_circle_fill;
                  statusColor = colors.error;
                } else {
                  fg = colors.textMuted;
                }
              }

              return PressScaleWidget(
                onTap: isAnswered ? null : () => onSelect(opt),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 14.w,
                    vertical: 14.h,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(
                      color: border,
                      width: (isAnswered && (isCorrect || isPicked))
                          ? AppSizes.selectedBorderWidth
                          : AppSizes.hairlineWidth,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 24.r,
                        height: 24.r,
                        decoration: BoxDecoration(
                          color:
                              statusColor?.withValues(alpha: 0.16) ??
                              colors.elevatedSurface,
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusXs,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            String.fromCharCode(65 + i),
                            style: AppTextStyles.statNumber(
                              context,
                              size: 12,
                              color: statusColor ?? colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      AppSpacing.hMd,
                      Expanded(
                        child: Text(
                          opt,
                          style: AppTextStyles.body(
                            context,
                            color: fg,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (statusIcon != null) ...[
                        AppSpacing.hSm,
                        Icon(
                          statusIcon,
                          size: AppSizes.iconSm,
                          color: statusColor,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
          if (i + 1 < options.length) AppSpacing.vSm,
        ],
      ],
    );
  }
}
