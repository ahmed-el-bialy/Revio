import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/helpers/topic_localizer.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';

Future<bool> showDeleteGenreDialog(
  BuildContext context, {
  required String topicName,
}) {
  return showAppConfirmDialog(
    context: context,
    title: 'topics.delete_topic'.tr(),
    message: 'topics.delete_topic_confirm'.tr(args: [localizeTopic(topicName)]),
    confirmLabel: 'common.delete'.tr(),
    isDestructive: true,
  );
}
