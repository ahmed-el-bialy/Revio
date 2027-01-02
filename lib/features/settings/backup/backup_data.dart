import '../../cards/data/models/card_model.dart';

/// Portable, machine-round-trippable snapshot of all Revio user data.
class BackupData {
  const BackupData({
    required this.cards,
    required this.fsrsState,
    required this.customCategories,
    required this.deletedCoreCategories,
    required this.quizHistory,
  });

  final List<CardModel> cards;
  final Map<String, dynamic> fsrsState;
  final List<String> customCategories;
  final List<String> deletedCoreCategories;
  final List<Map<String, dynamic>> quizHistory;

  Map<String, dynamic> toPayload() {
    final sortedCards = [...cards]..sort((a, b) => a.id.compareTo(b.id));
    final sortedHistory = [...quizHistory]
      ..sort(
        (a, b) =>
            (a['id']?.toString() ?? '').compareTo(b['id']?.toString() ?? ''),
      );
    final sortedCustom = [...customCategories]..sort();
    final sortedDeleted = [...deletedCoreCategories]..sort();
    return <String, dynamic>{
      'cards': sortedCards.map(_cardToJson).toList(),
      'fsrs': Map<String, dynamic>.from(fsrsState),
      'customCategories': sortedCustom,
      'deletedCoreCategories': sortedDeleted,
      'quizHistory': sortedHistory
          .map((entry) => Map<String, dynamic>.from(entry))
          .toList(),
    };
  }

  static Map<String, dynamic> _cardToJson(CardModel card) {
    return <String, dynamic>{
      'id': card.id,
      'category': card.category,
      'front': card.front,
      'hint': card.hint,
      'back': card.back,
      'isFavorite': card.isFavorite,
      'difficulty': card.difficulty,
      'createdAt': card.createdAt?.toUtc().toIso8601String(),
    };
  }
}
