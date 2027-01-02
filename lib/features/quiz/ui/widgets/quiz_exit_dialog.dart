import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_confirm_dialog.dart';

class QuizExitDialog {
  const QuizExitDialog._();

  static Future<bool> show(BuildContext context) {
    return showAppConfirmDialog(
      context: context,
      title: 'quiz.exit_title'.tr(),
      message: 'quiz.exit_message'.tr(),
      confirmLabel: 'quiz.leave'.tr(),
      cancelLabel: 'common.cancel'.tr(),
      isDestructive: true,
    );
  }
}
