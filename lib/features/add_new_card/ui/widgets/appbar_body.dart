import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/routing_extension.dart';
import '../../../../core/helpers/snackbar_helper.dart';
import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_styles.dart';
import '../../../cards/data/models/card_model.dart';
import '../../logic/add_card_cubit.dart';
import '../../logic/add_card_state.dart';

class AppbarBody extends StatelessWidget {
  const AppbarBody({
    super.key,
    required this._questionController,
    required this._hintController,
    required this._answerController,
    required this.selectedCategory,
    required this._formKey,
    required this.isFavorite,
  });

  final TextEditingController _questionController;
  final TextEditingController _hintController;
  final TextEditingController _answerController;
  final String selectedCategory;
  final GlobalKey<FormState> _formKey;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TextButton(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: () {
            FocusScope.of(context).unfocus();
            context.maybePop();
          },
          child: Text("Cancel", style: AppStyles.font16LavenderGrayBold),
        ),
        const Spacer(),
        Text("New Card", style: AppStyles.font18BoldIndigoAccent),
        const Spacer(),
        BlocConsumer<AddCardCubit, AddCardState>(
          listener: (context, state) {
            if (state is AddCardSuccess) {
              SnackBarHelper.showSuccess(
                context,
                'Card saved successfully! 🎉',
              );
              context.pop();
            } else if (state is AddCardError) {
              SnackBarHelper.showError(context, state.error);
            }
          },
          builder: (context, state) {
            return InkWell(
              borderRadius: BorderRadius.circular(12.r),
              onTap: state is AddCardLoading
                  ? null
                  : () {
                      if (_formKey.currentState!.validate()) {
                        final newCard = CardModel(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          category: selectedCategory,
                          front: _questionController.text.trim(),
                          hint: _hintController.text.trim().isEmpty
                              ? null
                              : _hintController.text.trim(),
                          back: _answerController.text.trim(),
                          isFavorite: isFavorite,
                          createdAt: DateTime.now(),
                        );
                        context.read<AddCardCubit>().emitSaveCard(newCard);
                      }
                    },
              child: Container(
                constraints: BoxConstraints(minWidth: 60.w),
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: AppColors.primaryTeal.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: state is AddCardLoading
                    ? SizedBox(
                        height: 16.h,
                        width: 16.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primaryTeal,
                          ),
                        ),
                      )
                    : Text(
                        "Save",
                        style: AppStyles.font14WhiteSemiBold.copyWith(
                          color: AppColors.primaryTeal,
                        ),
                      ),
              ),
            );
          },
        ),
      ],
    );
  }
}
