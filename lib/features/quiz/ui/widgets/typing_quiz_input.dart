import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_buttons.dart';

class TypingQuizInput extends StatefulWidget {
  const TypingQuizInput({
    super.key,
    required this.cardId,
    required this.isAnswered,
    required this.onSubmit,
  });

  final String cardId;
  final bool isAnswered;
  final ValueChanged<String> onSubmit;

  @override
  State<TypingQuizInput> createState() => _TypingQuizInputState();
}

class _TypingQuizInputState extends State<TypingQuizInput> {
  final TextEditingController _controller = TextEditingController();

  @override
  void didUpdateWidget(covariant TypingQuizInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cardId != widget.cardId) {
      _controller.clear();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (value.isEmpty || widget.isAnswered) return;
    widget.onSubmit(value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          enabled: !widget.isAnswered,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          style: AppTextStyles.body(context),
          decoration: InputDecoration(
            hintText: 'quiz.type_answer_hint'.tr(),
            fillColor: context.colors.cardSurface,
          ),
        ),
        AppSpacing.vMd,
        AppPrimaryButton(
          label: 'quiz.submit_answer'.tr(),
          onPressed: widget.isAnswered ? null : _submit,
        ),
      ],
    );
  }
}
