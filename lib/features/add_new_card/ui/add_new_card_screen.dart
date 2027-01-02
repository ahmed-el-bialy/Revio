import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/helpers/snackbar_helper.dart';
import '../../../core/theming/app_sizes.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/theming/app_text_styles.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../cards/data/models/card_model.dart';
import '../../cards/data/repo/cards_repo.dart';
import '../../review/ui/widgets/flashcard_form_fields.dart';

class AddNewCardScreen extends StatefulWidget {
  const AddNewCardScreen({super.key});

  @override
  State<AddNewCardScreen> createState() => _AddNewCardScreenState();
}

class _AddNewCardScreenState extends State<AddNewCardScreen> {
  final TextEditingController _frontCtrl = TextEditingController();
  final TextEditingController _backCtrl = TextEditingController();
  final TextEditingController _hintCtrl = TextEditingController();

  String _category = AppConstants.defaultTopic;
  bool _isFavorite = false;
  String? _frontError;
  String? _backError;
  bool _isSaving = false;

  bool get _hasUnsavedChanges =>
      _frontCtrl.text.trim().isNotEmpty ||
      _backCtrl.text.trim().isNotEmpty ||
      _hintCtrl.text.trim().isNotEmpty;

  @override
  void dispose() {
    _frontCtrl.dispose();
    _backCtrl.dispose();
    _hintCtrl.dispose();
    super.dispose();
  }

  Future<bool> _confirmDiscard() {
    return showAppConfirmDialog(
      context: context,
      title: 'card_form.discard_title'.tr(),
      message: 'card_form.discard_message'.tr(),
      confirmLabel: 'common.discard'.tr(),
      cancelLabel: 'common.keep_editing'.tr(),
      isDestructive: true,
    );
  }

  Future<void> _cancel() async {
    if (_isSaving) return;
    if (!_hasUnsavedChanges) {
      context.pop();
      return;
    }
    final discard = await _confirmDiscard();
    if (discard && mounted && context.mounted) {
      context.pop();
    }
  }

  Future<void> _save({required bool addAnother}) async {
    final front = _frontCtrl.text.trim();
    final back = _backCtrl.text.trim();
    setState(() {
      _frontError = front.isEmpty ? 'card_form.front_required'.tr() : null;
      _backError = back.isEmpty ? 'card_form.back_required'.tr() : null;
    });
    if (front.isEmpty || back.isEmpty) return;

    setState(() => _isSaving = true);
    final card = CardModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      category: _category,
      front: front,
      hint: _hintCtrl.text.trim().isEmpty ? null : _hintCtrl.text.trim(),
      back: back,
      isFavorite: _isFavorite,
      difficulty: 0,
      createdAt: DateTime.now(),
    );

    await CardsRepo().saveCard(card);
    if (!mounted) return;
    setState(() => _isSaving = false);
    SnackBarHelper.showSuccess(context, 'library.card_added'.tr());

    if (addAnother) {
      _frontCtrl.clear();
      _backCtrl.clear();
      _hintCtrl.clear();
      setState(() => _isFavorite = false);
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && context.mounted) {
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'card_form.title_add'.tr(),
            style: AppTextStyles.title(context),
          ),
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
                          onPressed: _isSaving ? null : _cancel,
                        ),
                      ),
                      AppSpacing.hMd,
                      Expanded(
                        flex: 2,
                        child: AppPrimaryButton(
                          label: 'card_form.save_card'.tr(),
                          height: AppSizes.buttonHeightSm,
                          isLoading: _isSaving,
                          onPressed: () => _save(addAnother: false),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.vSm,
                  AppSecondaryButton(
                    label: 'card_form.save_and_add'.tr(),
                    height: AppSizes.buttonHeightSm,
                    onPressed: _isSaving ? null : () => _save(addAnother: true),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
