import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../theming/app_sizes.dart';
import '../theming/app_spacing.dart';
import '../theming/app_text_styles.dart';
import '../theming/app_theme_extension.dart';
import 'app_buttons.dart';

Future<String?> showAppTextDialog({
  required BuildContext context,
  required String title,
  required String hintText,
  String initialValue = '',
  String? confirmLabel,
  String? Function(String value)? validator,
  int maxLines = 1,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => AppTextDialog(
      title: title,
      hintText: hintText,
      initialValue: initialValue,
      confirmLabel: confirmLabel ?? 'common.save'.tr(),
      validator: validator,
      maxLines: maxLines,
    ),
  );
}

class AppTextDialog extends StatefulWidget {
  const AppTextDialog({
    super.key,
    required this.title,
    required this.hintText,
    required this.confirmLabel,
    this.initialValue = '',
    this.validator,
    this.maxLines = 1,
  });

  final String title;
  final String hintText;
  final String initialValue;
  final String confirmLabel;
  final String? Function(String value)? validator;
  final int maxLines;

  @override
  State<AppTextDialog> createState() => _AppTextDialogState();
}

class _AppTextDialogState extends State<AppTextDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    final error = widget.validator?.call(trimmed);
    if (error != null) {
      setState(() => _errorText = error);
      return;
    }
    if (trimmed.isEmpty) return;
    Navigator.of(context).pop(trimmed);
  }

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
            Text(widget.title, style: AppTextStyles.title(context)),
            AppSpacing.vLg,
            TextField(
              controller: _controller,
              autofocus: true,
              maxLines: widget.maxLines,
              style: AppTextStyles.body(context),
              textInputAction: widget.maxLines == 1
                  ? TextInputAction.done
                  : TextInputAction.newline,
              onSubmitted: widget.maxLines == 1 ? (_) => _submit() : null,
              onChanged: (_) {
                if (_errorText != null) setState(() => _errorText = null);
              },
              decoration: InputDecoration(
                hintText: widget.hintText,
                errorText: _errorText,
                errorStyle: AppTextStyles.caption(context, color: colors.error),
              ),
            ),
            AppSpacing.vXl,
            Row(
              children: [
                Expanded(
                  child: AppSecondaryButton(
                    label: 'common.cancel'.tr(),
                    height: AppSizes.buttonHeightSm,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                AppSpacing.hMd,
                Expanded(
                  child: AppPrimaryButton(
                    label: widget.confirmLabel,
                    height: AppSizes.buttonHeightSm,
                    onPressed: _submit,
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
