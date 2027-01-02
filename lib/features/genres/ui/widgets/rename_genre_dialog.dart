import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/helpers/category_manager.dart';
import '../../../../core/widgets/app_text_dialog.dart';

Future<String?> showRenameGenreDialog(
  BuildContext context, {
  required String currentName,
  required List<String> existingCategories,
}) {
  return showAppTextDialog(
    context: context,
    title: 'topics.rename_topic'.tr(),
    hintText: 'topics.topic_name_hint'.tr(),
    initialValue: currentName,
    confirmLabel: 'common.rename'.tr(),
    validator: (value) {
      if (value.isEmpty) return 'topics.topic_name_hint'.tr();
      if (value.toLowerCase() != currentName.toLowerCase() &&
          CategoryManager.categoryExists(value, existingCategories)) {
        return 'topics.topic_exists'.tr();
      }
      return null;
    },
  );
}
