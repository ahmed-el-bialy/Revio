import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/helpers/category_filter_helper.dart';
import '../../../../core/helpers/snackbar_helper.dart';
import '../../../../core/helpers/topic_localizer.dart';
import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/app_text_styles.dart';
import '../../../../core/theming/app_theme_extension.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../cards/data/models/card_model.dart';
import '../../logic/quiz_state.dart';
import 'quiz_mode_card.dart';

class QuizSetupView extends StatefulWidget {
  const QuizSetupView({
    super.key,
    required this.cards,
    required this.onStartQuiz,
  });

  final List<CardModel> cards;
  final void Function(
    QuizMode mode,
    List<CardModel> filtered,
    Set<String> topics,
  )
  onStartQuiz;

  @override
  State<QuizSetupView> createState() => _QuizSetupViewState();
}

class _QuizSetupViewState extends State<QuizSetupView> {
  QuizMode _mode = QuizMode.multipleChoice;
  Set<String> _selectedTopics = {'All'};
  bool _favoritesOnly = false;

  List<CardModel> get _filteredCards {
    final filterTopics =
        _selectedTopics.isNotEmpty && !_selectedTopics.contains('All');
    return widget.cards.where((c) {
      if (_favoritesOnly && !(c.isFavorite ?? false)) return false;
      if (filterTopics) {
        final cat = (c.category == null || c.category!.isEmpty)
            ? 'No Topic'
            : c.category!;
        if (!_selectedTopics.contains(cat)) return false;
      }
      return true;
    }).toList();
  }

  void _openTopicFilter() {
    CategoryFilterHelper.showCategoryFilterModal(
      context: context,
      selectedCategories: _selectedTopics,
      cards: widget.cards,
      onlyFavorites: _favoritesOnly,
      onCategoriesChanged: (next) => setState(() => _selectedTopics = next),
      onFavoritesToggled: (val) => setState(() => _favoritesOnly = val),
      onResetFilters: () => setState(() {
        _selectedTopics = {'All'};
        _favoritesOnly = false;
      }),
    );
  }

  void _handleStart() {
    final pool = _filteredCards;
    final minRequired = _mode == QuizMode.multipleChoice ? 3 : 1;
    if (pool.length < minRequired) {
      SnackBarHelper.showError(
        context,
        _mode == QuizMode.multipleChoice
            ? 'quiz.not_enough_mcq'.tr()
            : 'quiz.not_enough_typing'.tr(),
      );
      return;
    }
    widget.onStartQuiz(_mode, pool, Set<String>.from(_selectedTopics));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pool = _filteredCards;
    final favCount = widget.cards.where((c) => c.isFavorite ?? false).length;
    final topicsLabel =
        _selectedTopics.contains('All') || _selectedTopics.isEmpty
        ? 'quiz.all_topics'.tr()
        : _selectedTopics.map(localizeTopic).join('، ');
    final chevron = context.isRtl
        ? CupertinoIcons.chevron_left
        : CupertinoIcons.chevron_right;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: AppShellScaffold.openDrawer,
          icon: const Icon(CupertinoIcons.line_horizontal_3),
        ),
        title: Text('quiz.title'.tr(), style: AppTextStyles.title(context)),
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
                8.h,
                AppSizes.pagePadding,
                24.h,
              ),
              children: [
                Text(
                  'quiz.setup_subtitle'.tr(),
                  style: AppTextStyles.secondary(context),
                ),
                AppSpacing.vXl,
                AppSectionHeader(title: 'quiz.mode_title'.tr()),
                AppSpacing.vSm,
                QuizModeCard(
                  icon: CupertinoIcons.list_bullet,
                  title: 'quiz.mode_mcq'.tr(),
                  description: 'quiz.mode_mcq_desc'.tr(),
                  isSelected: _mode == QuizMode.multipleChoice,
                  onTap: () => setState(() => _mode = QuizMode.multipleChoice),
                ),
                AppSpacing.vSm,
                QuizModeCard(
                  icon: CupertinoIcons.keyboard,
                  title: 'quiz.mode_typing'.tr(),
                  description: 'quiz.mode_typing_desc'.tr(),
                  isSelected: _mode == QuizMode.typing,
                  onTap: () => setState(() => _mode = QuizMode.typing),
                ),
                AppSpacing.vXl,
                AppSectionHeader(title: 'quiz.topics_title'.tr()),
                AppSpacing.vSm,
                AppCard(
                  onTap: _openTopicFilter,
                  padding: EdgeInsetsDirectional.all(14.w),
                  child: Row(
                    children: [
                      Icon(
                        CupertinoIcons.tag,
                        size: AppSizes.iconSm,
                        color: colors.textSecondary,
                      ),
                      AppSpacing.hMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              topicsLabel,
                              style: AppTextStyles.subtitle(context),
                            ),
                            AppSpacing.vXs,
                            Text(
                              pool.length == 1
                                  ? 'common.card_singular'.tr()
                                  : 'common.cards_count'.tr(
                                      args: ['${pool.length}'],
                                    ),
                              style: AppTextStyles.caption(context),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        chevron,
                        size: AppSizes.iconXs,
                        color: colors.textMuted,
                      ),
                    ],
                  ),
                ),
                AppSpacing.vSm,
                AppCard(
                  onTap: () => setState(() => _favoritesOnly = !_favoritesOnly),
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 14.w,
                    vertical: 10.h,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: AppSizes.minTapTarget,
                        height: AppSizes.minTapTarget,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _favoritesOnly
                              ? colors.favoriteSoft
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusMd,
                          ),
                        ),
                        child: Icon(
                          _favoritesOnly
                              ? CupertinoIcons.heart_fill
                              : CupertinoIcons.heart,
                          size: AppSizes.iconSm,
                          color: _favoritesOnly
                              ? colors.favorite
                              : colors.textSecondary,
                        ),
                      ),
                      AppSpacing.hMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'quiz.favorites_only'.tr(),
                              style: AppTextStyles.subtitle(context),
                            ),
                            Text(
                              'quiz.favorites_only_desc'.tr(
                                args: ['$favCount'],
                              ),
                              style: AppTextStyles.caption(context),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: _favoritesOnly,
                        onChanged: (v) => setState(() => _favoritesOnly = v),
                      ),
                    ],
                  ),
                ),
                AppSpacing.vXxl,
                AppPrimaryButton(
                  label: 'quiz.start_button'.tr(),
                  icon: CupertinoIcons.play_fill,
                  height: AppSizes.buttonHeight,
                  onPressed: _handleStart,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
