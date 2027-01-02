import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_card.dart';

/// App version and scheduling engine information.
class AboutSettingsSection extends StatelessWidget {
  const AboutSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('settings.about'.tr(), style: AppTextStyles.title(context)),
          AppSpacing.vMd,
          Row(
            children: [
              Expanded(
                child: Text(
                  'settings.version'.tr(),
                  style: AppTextStyles.secondary(context),
                ),
              ),
              Text(
                AppConstants.appVersion,
                style: AppTextStyles.body(context, color: colors.textPrimary),
              ),
            ],
          ),
          AppSpacing.vSm,
          Row(
            children: [
              Expanded(
                child: Text(
                  'settings.engine'.tr(),
                  style: AppTextStyles.secondary(context),
                ),
              ),
              Text(
                'settings.engine_value'.tr(),
                style: AppTextStyles.caption(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
