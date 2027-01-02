part of 'study_cubit.dart';

class StudyUndoEntry {
  const StudyUndoEntry({
    required this.cardId,
    required this.previousFsrsMap,
    required this.previousIndex,
  });

  final String cardId;
  final Map<String, dynamic>? previousFsrsMap;
  final int previousIndex;
}

class StudyState {
  const StudyState({
    this.deck = const [],
    this.currentIndex = 0,
    this.selectedCategories = const {'All'},
    this.onlyFavorites = false,
    this.onlyDue = true,
    this.isFlipped = false,
    this.showHint = false,
    this.reviewedCount = 0,
    this.lastUndo,
    this.sessionCompleted = false,
  });

  final List<CardModel> deck;
  final int currentIndex;
  final Set<String> selectedCategories;
  final bool onlyFavorites;
  final bool onlyDue;
  final bool isFlipped;
  final bool showHint;
  final int reviewedCount;
  final StudyUndoEntry? lastUndo;
  final bool sessionCompleted;

  CardModel? get currentCard {
    if (deck.isEmpty || currentIndex < 0 || currentIndex >= deck.length) {
      return null;
    }
    return deck[currentIndex];
  }

  bool get canUndo => lastUndo != null;

  StudyState copyWith({
    List<CardModel>? deck,
    int? currentIndex,
    Set<String>? selectedCategories,
    bool? onlyFavorites,
    bool? onlyDue,
    bool? isFlipped,
    bool? showHint,
    int? reviewedCount,
    StudyUndoEntry? lastUndo,
    bool clearUndo = false,
    bool? sessionCompleted,
  }) {
    return StudyState(
      deck: deck ?? this.deck,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      onlyFavorites: onlyFavorites ?? this.onlyFavorites,
      onlyDue: onlyDue ?? this.onlyDue,
      isFlipped: isFlipped ?? this.isFlipped,
      showHint: showHint ?? this.showHint,
      reviewedCount: reviewedCount ?? this.reviewedCount,
      lastUndo: clearUndo ? null : (lastUndo ?? this.lastUndo),
      sessionCompleted: sessionCompleted ?? this.sessionCompleted,
    );
  }
}
