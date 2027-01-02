import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/helpers/snackbar_helper.dart';
import '../../../../core/theming/app_sizes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../cards/data/models/card_model.dart';
import '../../../cards/data/repo/cards_repo.dart';
import 'flashcard_form_fields.dart';

Future<void> showEditCardSheet(BuildContext context, CardModel card) {
  return showAppSheet<void>(
    context: context,
    title: 'card_form.title_edit'.tr(),
    child: _EditCardSheetBody(card: card),
  );
}

class _EditCardSheetBody extends StatefulWidget {
  const _EditCardSheetBody({required this.card});

  final CardModel card;

  @override
  State<_EditCardSheetBody> createState() => _EditCardSheetBodyState();
}

class _EditCardSheetBodyState extends State<_EditCardSheetBody> {
  late final TextEditingController _frontCtrl;
  late final TextEditingController _backCtrl;
  late final TextEditingController _hintCtrl;
  late String _category;
  late bool _isFavorite;
  String? _frontError;
  String? _backError;

  @override
  void initState() {
    super.initState();
    _frontCtrl = TextEditingController(text: widget.card.front);
    _backCtrl = TextEditingController(text: widget.card.back);
    _hintCtrl = TextEditingController(text: widget.card.hint ?? '');
    _category = (widget.card.category == null || widget.card.category!.isEmpty)
        ? AppConstants.defaultTopic
        : widget.card.category!;
    _isFavorite = widget.card.isFavorite ?? false;
  }

  @override
  void dispose() {
    _frontCtrl.dispose();
    _backCtrl.dispose();
    _hintCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final front = _frontCtrl.text.trim();
    final back = _backCtrl.text.trim();
    setState(() {
      _frontError = front.isEmpty ? 'card_form.front_required'.tr() : null;
      _backError = back.isEmpty ? 'card_form.back_required'.tr() : null;
    });
    if (front.isEmpty || back.isEmpty) return;

    final updated = CardModel(
      id: widget.card.id,
      category: _category,
      front: front,
      hint: _hintCtrl.text.trim().isEmpty ? null : _hintCtrl.text.trim(),
      back: back,
      isFavorite: _isFavorite,
      difficulty: widget.card.difficulty,
      createdAt: widget.card.createdAt,
    );
    await CardsRepo().updateCard(updated);
    if (!mounted) return;
    Navigator.of(context).pop();
    SnackBarHelper.showSuccess(context, 'library.card_updated'.tr());
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: EdgeInsetsDirectional.fromSTEB(20.w, 16.h, 20.w, 20.h),
      children: [
        FlashcardFormFields(
          frontController: _frontCtrl,
          backController: _backCtrl,
          hintController: _hintCtrl,
          selectedCategory: _category,
          isFavorite: _isFavorite,
          frontError: _frontError,
          backError: _backError,
          onCategoryChanged: (c) => setState(() => _category = c),
          onFavoriteChanged: (f) => setState(() => _isFavorite = f),
        ),
        AppSpacing.vXl,
        Row(
          children: [
            Expanded(
              child: AppSecondaryButton(
                label: 'common.cancel'.tr(),
                height: AppSizes.buttonHeightSm,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            AppSpacing.hMd,
            Expanded(
              flex: 2,
              child: AppPrimaryButton(
                label: 'card_form.save_changes'.tr(),
                height: AppSizes.buttonHeightSm,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
