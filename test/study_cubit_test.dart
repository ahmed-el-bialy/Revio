import 'package:revio/features/cards/data/models/card_model.dart';
import 'package:revio/features/study/logic/study_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

CardModel _card(String id) =>
    CardModel(id: id, front: 'Front $id', back: 'Back $id');

void main() {
  test('initialCardIds restricts the deck and survives restarting', () {
    final cubit = StudyCubit(initialDueOnly: false, initialCardIds: ['a']);
    addTearDown(cubit.close);
    cubit.syncCards([_card('a'), _card('b'), _card('c')], resetSession: true);

    expect(cubit.state.deck.map((card) => card.id), ['a']);

    cubit.restartSession();
    expect(cubit.state.deck.map((card) => card.id), ['a']);
  });

  test('empty initialCardIds does not filter the deck', () {
    final cubit = StudyCubit(initialDueOnly: false, initialCardIds: const []);
    addTearDown(cubit.close);
    cubit.syncCards([_card('a'), _card('b'), _card('c')], resetSession: true);

    expect(cubit.state.deck.map((card) => card.id), ['a', 'b', 'c']);
  });
}
