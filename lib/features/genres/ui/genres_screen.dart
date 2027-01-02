import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/helpers/category_manager.dart';
import '../../../core/helpers/snackbar_helper.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/routing/route_names.dart';
import '../../../core/theming/app_sizes.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/theming/app_text_styles.dart';
import '../../../core/theming/app_theme_extension.dart';
import '../../../core/widgets/add_genre_dialog.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../cards/data/models/card_model.dart';
import '../../cards/logic/get_all_cards_cubit.dart';
import '../../cards/logic/get_all_cards_state.dart';
import 'widgets/delete_genre_dialog.dart';
import 'widgets/genre_card_item.dart';
import 'widgets/rename_genre_dialog.dart';

class GenresScreen extends StatefulWidget {
  const GenresScreen({super.key});

  @override
  State<GenresScreen> createState() => _GenresScreenState();
}

class _GenresScreenState extends State<GenresScreen> {
  List<String> _topics(List<CardModel> cards) {
    final core = CategoryManager.getActiveCoreCategories();
    final custom = CategoryManager.getCustomCategories();
    final fromCards = cards
        .map((c) => c.category ?? 'No Topic')
        .where((cat) => cat.trim().isNotEmpty && cat != 'All')
        .toSet()
        .toList();
    return {
      ...core,
      ...custom,
      ...fromCards.where((c) => !core.contains(c) && !custom.contains(c)),
    }.toList();
  }

  int _countFor(List<CardModel> cards, String topic) {
    if (topic == 'No Topic') {
      return cards
          .where(
            (c) =>
                c.category == null ||
                c.category!.isEmpty ||
                c.category == 'No Topic',
          )
          .length;
    }
    return cards.where((c) => c.category == topic).length;
  }

  Future<void> _addTopic(List<String> existing) async {
    final name = await showAddGenreDialog(
      context,
      existingCategories: existing,
    );
    if (name == null || !mounted) return;
    final added = await CategoryManager.addCustomCategory(name);
    if (!mounted) return;
    if (added) {
      setState(() {});
      SnackBarHelper.showSuccess(context, 'topics.topic_added'.tr());
    } else {
      SnackBarHelper.showError(context, 'topics.topic_exists'.tr());
    }
  }

  Future<void> _renameTopic(String current, List<String> existing) async {
    final next = await showRenameGenreDialog(
      context,
      currentName: current,
      existingCategories: existing,
    );
    if (next == null || !mounted) return;
    final ok = await CategoryManager.renameCategory(current, next);
    if (!mounted) return;
    if (ok) {
      setState(() {});
      SnackBarHelper.showSuccess(context, 'topics.topic_renamed'.tr());
    }
  }

  Future<void> _deleteTopic(String topic) async {
    final ok = await showDeleteGenreDialog(context, topicName: topic);
    if (!ok || !mounted) return;
    await CategoryManager.deleteCategoryAndReassignCards(topic);
    if (!mounted) return;
    setState(() {});
    SnackBarHelper.showInfo(context, 'topics.topic_deleted'.tr());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetAllCardsCubit, GetAllCardsState>(
      builder: (context, state) {
        final cards = state is CardsLoadedSuccess ? state.cards : <CardModel>[];
        final topics = _topics(cards);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'topics.title'.tr(),
              style: AppTextStyles.title(context),
            ),
            actions: [
              Padding(
                padding: EdgeInsetsDirectional.only(end: 12.w),
                child: AppIconSquareButton(
                  icon: CupertinoIcons.plus,
                  tooltip: 'topics.add_topic'.tr(),
                  color: context.colors.accent,
                  backgroundColor: context.colors.accentSoft,
                  size: 38.r,
                  onPressed: () => _addTopic(topics),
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
                child: ListView.separated(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    AppSizes.pagePadding,
                    8.h,
                    AppSizes.pagePadding,
                    24.h,
                  ),
                  itemCount: topics.length,
                  separatorBuilder: (_, _) => AppSpacing.vSm,
                  itemBuilder: (context, index) {
                    final topic = topics[index];
                    final isDefault = topic.toLowerCase() == 'no topic';
                    return GenreCardItem(
                      category: topic,
                      cardCount: _countFor(cards, topic),
                      isSystemDefault: isDefault,
                      onTap: () => context.goNamed(
                        RouteNames.study,
                        extra: StudyRouteArgs(
                          initialCategory: topic,
                          dueOnly: false,
                        ),
                      ),
                      onRename: () => _renameTopic(topic, topics),
                      onDelete: () => _deleteTopic(topic),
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
