import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/helpers/topic_localizer.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_card.dart';
import '../../logic/quiz_state.dart';

class QuizResultsStatsCard extends StatelessWidget {
  const QuizResultsStatsCard({
    super.key,
    required this.correctCount,
    required this.wrongCount,
    required this.totalQuestions,
    required this.mode,
    required this.topics,
  });

  final int correctCount;
  final int wrongCount;
  final int totalQuestions;
  final QuizMode mode;
  final Set<String> topics;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accuracy = totalQuestions > 0
        ? ((correctCount / totalQuestions) * 100).round()
        : 0;
    final modeLabel = mode == QuizMode.multipleChoice
        ? 'quiz.mode_mcq'.tr()
        : 'quiz.mode_typing'.tr();
    final topicLabel = topics.isEmpty || topics.contains('All')
        ? 'quiz.all_topics'.tr()
        : topics.map(localizeTopic).join('، ');

    return AppCard(
      padding: EdgeInsetsDirectional.all(16.w),
      child: Column(
        children: [
          _StatRow(
            label: 'results.correct_label'.tr(),
            value: '$correctCount',
            valueColor: colors.success,
          ),
          AppSpacing.vMd,
          Divider(color: colors.hairline),
          AppSpacing.vMd,
          _StatRow(
            label: 'results.wrong_label'.tr(),
            value: '$wrongCount',
            valueColor: wrongCount > 0 ? colors.error : colors.textPrimary,
          ),
          AppSpacing.vMd,
          Divider(color: colors.hairline),
          AppSpacing.vMd,
          _StatRow(
            label: 'results.accuracy_label'.tr(),
            value: '$accuracy%',
          ),
          AppSpacing.vMd,
          Divider(color: colors.hairline),
          AppSpacing.vMd,
          _StatRow(
            label: 'results.mode_label'.tr(),
            value: modeLabel,
          ),
          AppSpacing.vMd,
          Divider(color: colors.hairline),
          AppSpacing.vMd,
          _StatRow(
            label: 'results.topic_label'.tr(),
            value: topicLabel,
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Text(
          label,
          style: AppTextStyles.secondary(context, color: colors.textSecondary),
        ),
        AppSpacing.hMd,
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.subtitle(
              context,
              color: valueColor ?? colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
