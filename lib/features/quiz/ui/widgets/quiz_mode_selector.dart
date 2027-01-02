import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../logic/quiz_state.dart';
import 'quiz_mode_card.dart';

/// Mode title plus the two supported quiz formats.
class QuizModeSelector extends StatelessWidget {
  const QuizModeSelector({
    super.key,
    required this.mode,
    required this.onModeChanged,
  });

  final QuizMode mode;
  final ValueChanged<QuizMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: 'quiz.mode_title'.tr()),
        AppSpacing.vSm,
        QuizModeCard(
          icon: CupertinoIcons.list_bullet,
          title: 'quiz.mode_mcq'.tr(),
          description: 'quiz.mode_mcq_desc'.tr(),
          isSelected: mode == QuizMode.multipleChoice,
          onTap: () => onModeChanged(QuizMode.multipleChoice),
        ),
        AppSpacing.vSm,
        QuizModeCard(
          icon: CupertinoIcons.keyboard,
          title: 'quiz.mode_typing'.tr(),
          description: 'quiz.mode_typing_desc'.tr(),
          isSelected: mode == QuizMode.typing,
          onTap: () => onModeChanged(QuizMode.typing),
        ),
      ],
    );
  }
}
