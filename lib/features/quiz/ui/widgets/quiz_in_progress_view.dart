import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_card.dart';
import '../../logic/quiz_cubit.dart';
import 'quiz_exit_dialog.dart';
import 'quiz_options_view.dart';
import 'typing_quiz_input.dart';

class QuizInProgressView extends StatelessWidget {
  const QuizInProgressView({super.key, required this.state});

  final QuizInProgress state;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final card = state.currentCard;
    final isMcq = state.quizMode == QuizMode.multipleChoice;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(CupertinoIcons.xmark),
          onPressed: () async {
            final leave = await QuizExitDialog.show(context);
            if (leave && context.mounted) {
              context.read<QuizCubit>().emitShowTopicSelection();
            }
          },
        ),
        title: Text(
          'quiz.question_of'.tr(
            args: ['${state.currentIndex + 1}', '${state.cards.length}'],
          ),
          style: AppTextStyles.subtitle(context),
        ),
        centerTitle: true,
        actions: [
          if (!state.isCurrentAnswered)
            TextButton(
              onPressed: () => context.read<QuizCubit>().emitSkipCard(),
              child: Text(
                'common.next'.tr(),
                style: AppTextStyles.label(
                  context,
                  color: colors.textSecondary,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSizes.pagePadding,
                4.h,
                AppSizes.pagePadding,
                24.h,
              ),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  child: LinearProgressIndicator(
                    value: state.progress,
                    minHeight: 4.h,
                    backgroundColor: colors.elevatedSurface,
                    valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
                  ),
                ),
                AppSpacing.vXl,
                AppCard(
                  padding: EdgeInsetsDirectional.all(22.w),
                  child: Text(
                    card.front,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.cardBody(context, size: 21),
                  ),
                ),
                AppSpacing.vXl,
                if (isMcq)
                  QuizOptionsView(
                    options: state.currentOptions ?? const [],
                    correctAnswer: card.back,
                    selectedOption: state.selectedOption,
                    isAnswered: state.isCurrentAnswered,
                    onSelect: (opt) =>
                        context.read<QuizCubit>().emitSubmitAnswer(opt),
                  )
                else
                  TypingQuizInput(
                    cardId: card.id,
                    isAnswered: state.isCurrentAnswered,
                    onSubmit: (answer) =>
                        context.read<QuizCubit>().emitSubmitAnswer(answer),
                  ),
                if (state.isCurrentAnswered && state.showCorrectAnswer) ...[
                  AppSpacing.vMd,
                  Container(
                    padding: EdgeInsetsDirectional.all(14.w),
                    decoration: BoxDecoration(
                      color: colors.elevatedSurface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      border: Border.all(color: colors.hairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'quiz.correct_answer_label'.tr(),
                          style: AppTextStyles.caption(
                            context,
                            color: colors.textSecondary,
                          ),
                        ),
                        AppSpacing.vXs,
                        Text(
                          state.lastCorrectAnswer ?? card.back,
                          style: AppTextStyles.subtitle(
                            context,
                            color: colors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
