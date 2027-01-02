import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/helpers/snackbar_helper.dart';
import '../../../core/theming/app_sizes.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/theming/app_text_styles.dart';
import '../../../core/theming/app_theme_extension.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../data/models/quiz_result_model.dart';
import '../logic/quiz_history_cubit.dart';
import 'helpers/quiz_mode_label.dart';

class QuizHistoryScreen extends StatelessWidget {
  const QuizHistoryScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: 'history.clear_all'.tr(),
      message: 'history.clear_confirm'.tr(),
      confirmLabel: 'common.delete'.tr(),
      isDestructive: true,
    );
    if (confirmed && context.mounted) {
      await context.read<QuizHistoryCubit>().clearAll();
      if (context.mounted) {
        SnackBarHelper.showInfo(context, 'history.cleared'.tr());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuizHistoryCubit, QuizHistoryState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'history.title'.tr(),
              style: AppTextStyles.title(context),
            ),
            actions: [
              if (state.results.isNotEmpty)
                IconButton(
                  tooltip: 'history.clear_all'.tr(),
                  onPressed: () => _confirmClear(context),
                  icon: Icon(
                    CupertinoIcons.trash,
                    size: AppSizes.iconSm,
                    color: context.colors.error,
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: state.results.isEmpty
                ? AppEmptyState(
                    icon: CupertinoIcons.clock,
                    title: 'history.empty_title'.tr(),
                    subtitle: 'history.empty_subtitle'.tr(),
                  )
                : Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppSizes.maxContentWidth,
                      ),
                      child: ListView.separated(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          AppSizes.pagePadding,
                          8.h,
                          AppSizes.pagePadding,
                          24.h,
                        ),
                        itemCount: state.results.length,
                        separatorBuilder: (_, _) => AppSpacing.vSm,
                        itemBuilder: (context, index) {
                          final item = state.results[index];
                          return _HistoryItemTile(
                            result: item,
                            onDelete: () => context
                                .read<QuizHistoryCubit>()
                                .deleteResult(item.id),
                          );
                        },
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _HistoryItemTile extends StatelessWidget {
  const _HistoryItemTile({required this.result, required this.onDelete});

  final QuizResultModel result;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pct = result.scorePercentage.round();
    final scoreColor = pct >= 80
        ? colors.success
        : (pct >= 50 ? colors.warning : colors.error);
    final dateStr = DateFormat.yMMMd(context.locale.languageCode)
        .add_jm()
        .format(result.timestamp);

    return AppCard(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: 14.w,
        vertical: 12.h,
      ),
      child: Row(
        children: [
          Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: scoreColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: Center(
              child: Text(
                '$pct%',
                style: AppTextStyles.statNumber(
                  context,
                  size: 13.5,
                  color: scoreColor,
                ),
              ),
            ),
          ),
          AppSpacing.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizedQuizModeName(result.modeName),
                  style: AppTextStyles.subtitle(context),
                ),
                AppSpacing.vXs,
                Text(
                  '${'history.score_value'.tr(args: ['${result.correctCount}', '${result.totalCards}'])} · $dateStr',
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              CupertinoIcons.trash,
              size: AppSizes.iconXs + 2,
              color: colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
