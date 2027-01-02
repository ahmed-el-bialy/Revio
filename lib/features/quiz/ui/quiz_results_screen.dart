import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_arguments.dart';
import '../../../core/routing/route_names.dart';
import '../../../core/theming/app_sizes.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/theming/app_text_styles.dart';
import '../../../core/theming/app_theme_extension.dart';
import '../../../core/widgets/app_buttons.dart';
import 'widgets/quiz_results_stats_card.dart';
import 'widgets/score_ring_painter.dart';

class QuizResultsScreen extends StatelessWidget {
  const QuizResultsScreen({super.key, required this.args});

  final QuizResultsArgs args;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pct = args.totalQuestions > 0
        ? (args.correctCount / args.totalQuestions) * 100
        : 0.0;
    final roundedPct = pct.round();
    final ringColor = roundedPct >= 80
        ? colors.success
        : (roundedPct >= 50 ? colors.warning : colors.error);

    final summaryText = roundedPct == 100
        ? 'results.perfect'.tr()
        : (roundedPct >= 70 ? 'results.solid'.tr() : 'results.keep_going'.tr());

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('results.title'.tr(), style: AppTextStyles.title(context)),
        centerTitle: true,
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
                16.h,
                AppSizes.pagePadding,
                24.h,
              ),
              children: [
                Center(
                  child: SizedBox(
                    width: 144.r,
                    height: 144.r,
                    child: CustomPaint(
                      painter: ScoreRingPainter(
                        percentage: pct,
                        activeColor: ringColor,
                        trackColor: colors.elevatedSurface,
                        strokeWidth: 10,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$roundedPct%',
                              style: AppTextStyles.statNumber(
                                context,
                                size: 30,
                                color: colors.textPrimary,
                              ),
                            ),
                            Text(
                              'results.score_label'.tr(),
                              style: AppTextStyles.caption(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                AppSpacing.vLg,
                Text(
                  summaryText,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body(
                    context,
                    color: colors.textSecondary,
                  ),
                ),
                AppSpacing.vXl,
                QuizResultsStatsCard(
                  correctCount: args.correctCount,
                  wrongCount: args.wrongCount,
                  totalQuestions: args.totalQuestions,
                  mode: args.mode,
                  topics: args.topics,
                ),
                AppSpacing.vXl,
                if (args.missedCards.isNotEmpty) ...[
                  AppSecondaryButton(
                    label: 'results.review_mistakes'.tr(),
                    icon: CupertinoIcons.exclamationmark_circle,
                    onPressed: () => context.goNamed(
                      RouteNames.study,
                      extra: StudyRouteArgs(
                        cardIds: args.missedCards.map((c) => c.id).toList(),
                        dueOnly: false,
                      ),
                    ),
                  ),
                  AppSpacing.vSm,
                ],
                AppPrimaryButton(
                  label: 'results.retake'.tr(),
                  icon: CupertinoIcons.arrow_counterclockwise,
                  onPressed: () => context.pop(),
                ),
                AppSpacing.vSm,
                AppSecondaryButton(
                  label: 'results.back_home'.tr(),
                  icon: CupertinoIcons.house,
                  onPressed: () => context.goNamed(RouteNames.home),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
