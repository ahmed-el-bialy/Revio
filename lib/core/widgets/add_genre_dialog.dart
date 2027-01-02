import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/category_manager.dart';
import 'app_text_dialog.dart';

Future<String?> showAddGenreDialog(
  BuildContext context, {
  required List<String> existingCategories,
}) {
  return showAppTextDialog(
    context: context,
    title: 'topics.add_topic'.tr(),
    hintText: 'topics.topic_name_hint'.tr(),
    confirmLabel: 'common.save'.tr(),
    validator: (value) {
      if (value.isEmpty) return 'topics.topic_name_hint'.tr();
      if (CategoryManager.categoryExists(value, existingCategories)) {
        return 'topics.topic_exists'.tr();
      }
      return null;
    },
  );
}
