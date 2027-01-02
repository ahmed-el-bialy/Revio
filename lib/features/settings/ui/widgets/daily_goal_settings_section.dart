import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_cubit/app_cubit.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theming/app_spacing.dart';
import 'settings_label.dart';
import 'settings_section_card.dart';

/// Daily review-goal selector.
class DailyGoalSettingsSection extends StatelessWidget {
  const DailyGoalSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppCubit, AppState>(
      buildWhen: (previous, next) => previous.dailyGoal != next.dailyGoal,
      builder: (context, state) {
        return SettingsSectionCard(
          title: 'home.daily_goal'.tr(),
          children: [
            SettingsLabel(
              icon: CupertinoIcons.flag,
              label: 'home.daily_goal'.tr(),
            ),
            AppSpacing.vSm,
            SegmentedButton<int>(
              key: const ValueKey('daily_goal_selector'),
              showSelectedIcon: false,
              selected: {state.dailyGoal},
              onSelectionChanged: (selection) {
                context.read<AppCubit>().setDailyGoal(selection.first);
              },
              segments: [
                for (final goal in AppConstants.dailyGoalOptions)
                  ButtonSegment(value: goal, label: Text('$goal')),
              ],
            ),
          ],
        );
      },
    );
  }
}
