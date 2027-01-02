import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../theming/app_sizes.dart';
import '../theming/app_spacing.dart';
import '../theming/app_text_styles.dart';
import '../theming/app_theme_extension.dart';

Future<T?> showAppSheet<T>({
  required BuildContext context,
  required String title,
  required Widget child,
  String? subtitle,
  Widget? headerTrailing,
}) {
  final colors = context.colors;

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusXl),
      ),
      side: BorderSide(color: colors.hairline, width: AppSizes.hairlineWidth),
    ),
    builder: (sheetContext) {
      final viewInsets = MediaQuery.viewInsetsOf(sheetContext);
      final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.88;

      return Padding(
        padding: EdgeInsets.only(bottom: viewInsets.bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSpacing.vSm,
                Center(
                  child: Container(
                    width: 36.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: colors.hairline,
                      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    20.w,
                    12.h,
                    12.w,
                    8.h,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: AppTextStyles.title(sheetContext),
                            ),
                            if (subtitle != null) ...[
                              AppSpacing.vXs,
                              Text(
                                subtitle,
                                style: AppTextStyles.caption(sheetContext),
                              ),
                            ],
                          ],
                        ),
                      ),
                      ?headerTrailing,
                      IconButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: Icon(
                          CupertinoIcons.xmark,
                          size: AppSizes.iconSm,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(color: colors.hairline),
                Flexible(child: child),
              ],
            ),
          ),
        ),
      );
    },
  );
}
