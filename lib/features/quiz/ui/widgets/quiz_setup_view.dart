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
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../cards/data/models/card_model.dart';
import '../../logic/quiz_state.dart';
import 'quiz_favorites_filter_card.dart';
import 'quiz_mode_selector.dart';
import 'quiz_topic_filter_card.dart';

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
    final pool = _filteredCards;
    final favoriteCount = widget.cards
        .where((c) => c.isFavorite ?? false)
        .length;
    final topicsLabel =
        _selectedTopics.contains('All') || _selectedTopics.isEmpty
        ? 'quiz.all_topics'.tr()
        : _selectedTopics.map(localizeTopic).join('، ');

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
                QuizModeSelector(
                  mode: _mode,
                  onModeChanged: (mode) => setState(() => _mode = mode),
                ),
                AppSpacing.vXl,
                QuizTopicFilterCard(
                  topicsLabel: topicsLabel,
                  cardCount: pool.length,
                  onTap: _openTopicFilter,
                ),
                AppSpacing.vSm,
                QuizFavoritesFilterCard(
                  favoritesOnly: _favoritesOnly,
                  favoriteCount: favoriteCount,
                  onChanged: (value) => setState(() => _favoritesOnly = value),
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
