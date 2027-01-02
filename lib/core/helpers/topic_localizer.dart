import 'package:easy_localization/easy_localization.dart';

/// Maps built-in topic identifiers stored in Hive to localized display labels.
/// Custom user-created topic names are returned as-is.
String localizeTopic(String? topic) {
  if (topic == null || topic.trim().isEmpty) {
    return 'topics.no_topic'.tr();
  }
  return switch (topic) {
    'All' => 'topics.all'.tr(),
    'No Topic' => 'topics.no_topic'.tr(),
    'General' => 'topics.general'.tr(),
    'Science' => 'topics.science'.tr(),
    'Math' => 'topics.math'.tr(),
    'Language' => 'topics.language'.tr(),
    'History' => 'topics.history'.tr(),
    'Geography' => 'topics.geography'.tr(),
    'Technology' => 'topics.technology'.tr(),
    _ => topic,
  };
}
