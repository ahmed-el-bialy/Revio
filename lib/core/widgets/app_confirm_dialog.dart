import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../theming/app_sizes.dart';
import '../theming/app_spacing.dart';
import '../theming/app_text_styles.dart';
import '../theming/app_theme_extension.dart';
import 'app_buttons.dart';

Future<bool> showAppConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool isDestructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AppConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel ?? 'common.confirm'.tr(),
      cancelLabel: cancelLabel ?? 'common.cancel'.tr(),
      isDestructive: isDestructive,
    ),
  );
  return result ?? false;
}

class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    this.isDestructive = false,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Padding(
        padding: EdgeInsetsDirectional.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: AppTextStyles.title(context)),
            AppSpacing.vSm,
            Text(message, style: AppTextStyles.secondary(context)),
            AppSpacing.vXl,
            Row(
              children: [
                Expanded(
                  child: AppSecondaryButton(
                    label: cancelLabel,
                    height: AppSizes.buttonHeightSm,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                AppSpacing.hMd,
                Expanded(
                  child: AppPrimaryButton(
                    label: confirmLabel,
                    height: AppSizes.buttonHeightSm,
                    backgroundColor: isDestructive
                        ? colors.error
                        : colors.accent,
                    foregroundColor: isDestructive
                        ? colors.onDanger
                        : colors.onAccent,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
