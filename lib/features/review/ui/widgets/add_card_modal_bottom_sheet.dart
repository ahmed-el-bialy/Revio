import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/helpers/snackbar_helper.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../cards/data/models/card_model.dart';
import '../../../cards/data/repo/cards_repo.dart';
import 'flashcard_form_fields.dart';

Future<void> showAddCardSheet(BuildContext context, {String? initialCategory}) {
  return showAppSheet<void>(
    context: context,
    title: 'card_form.title_add'.tr(),
    child: AddCardModalBottomSheet(initialCategory: initialCategory),
  );
}

class AddCardModalBottomSheet extends StatefulWidget {
  final String? initialCategory;

  const AddCardModalBottomSheet({super.key, this.initialCategory});

  @override
  State<AddCardModalBottomSheet> createState() =>
      _AddCardModalBottomSheetState();
}

class _AddCardModalBottomSheetState extends State<AddCardModalBottomSheet> {
  final TextEditingController _frontCtrl = TextEditingController();
  final TextEditingController _backCtrl = TextEditingController();
  final TextEditingController _hintCtrl = TextEditingController();
  late String _category;
  bool _isFavorite = false;
  String? _frontError;
  String? _backError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _category =
        widget.initialCategory != null &&
            widget.initialCategory != 'All' &&
            widget.initialCategory!.isNotEmpty
        ? widget.initialCategory!
        : AppConstants.defaultTopic;
  }

  @override
  void dispose() {
    _frontCtrl.dispose();
    _backCtrl.dispose();
    _hintCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveCard() async {
    final front = _frontCtrl.text.trim();
    final back = _backCtrl.text.trim();
    setState(() {
      _frontError = front.isEmpty ? 'card_form.front_required'.tr() : null;
      _backError = back.isEmpty ? 'card_form.back_required'.tr() : null;
    });
    if (front.isEmpty || back.isEmpty || _isSaving) return;

    setState(() => _isSaving = true);

    final newCard = CardModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      category: _category,
      front: front,
      hint: _hintCtrl.text.trim().isEmpty ? null : _hintCtrl.text.trim(),
      back: back,
      isFavorite: _isFavorite,
      createdAt: DateTime.now(),
    );

    try {
      await CardsRepo().saveCard(newCard);
      if (!mounted) return;
      Navigator.of(context).pop();
      SnackBarHelper.showSuccess(context, 'library.card_added'.tr());
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      SnackBarHelper.showError(context, 'common.error_generic'.tr());
    }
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
        AppPrimaryButton(
          label: 'card_form.save_card'.tr(),
          isLoading: _isSaving,
          onPressed: _saveCard,
        ),
      ],
    );
  }
}
