import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flip_card_plus/flip_card_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/card_model.dart';
import 'card_face.dart';

class FlashCard extends StatelessWidget {
  final CardModel cardModel;
  final bool isInQuiz;
  final bool showHint;
  final FlipCardPlusController? flipController;
  final double? cardHeight;

  const FlashCard({
    super.key,
    required this.cardModel,
    required this.isInQuiz,
    this.showHint = false,
    this.flipController,
    this.cardHeight,
  });

  @override
  Widget build(BuildContext context) {
    final double resolvedHeight = cardHeight ?? 220.h;
    final controller = flipController ?? FlipCardPlusController();

    return FlipCardPlus(
      key: ValueKey('flashcard_${cardModel.id}'),
      controller: controller,
      fill: Fill.back,
      direction: Axis.horizontal,
      initialSide: CardSide.front,
      rtlAware: true,
      useRepaintBoundary: true,
      borderRadius: BorderRadius.circular(22.r),
      clipBehavior: Clip.antiAlias,
      duration: const Duration(milliseconds: 360),
      front: CardFace(
        cardHeight: resolvedHeight,
        cardModel: cardModel,
        isInQuiz: isInQuiz,
        isFront: true,
        showHint: showHint,
      ),
      back: CardFace(
        cardHeight: resolvedHeight,
        cardModel: cardModel,
        isInQuiz: isInQuiz,
        isFront: false,
        showHint: showHint,
      ),
    );
  }
}
