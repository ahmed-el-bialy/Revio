enum MatchType { exact, numeric, partial, fuzzy, alternative, wrong }

class AnswerResult {
  const AnswerResult({
    required this.isCorrect,
    required this.matchType,
    required this.similarity,
  });

  final bool isCorrect;
  final MatchType matchType;
  final double similarity;
}

/// Domain-aware answer matcher for Arabic/English flashcards.
///
/// A generic similarity package (for example Levenshtein/Dice helpers) would
/// only replace one internal distance calculation. Revio also needs Arabic
/// digit and letter normalization, diacritic/tatweel removal, Arabic/English
/// alternatives, number words, negation conflicts, and conservative partial
/// matching. Keeping those rules in one tested matcher avoids adding a package
/// that does not model the flashcard domain.
class AnswerMatcher {
  const AnswerMatcher._();

  static const _englishArticles = {'a', 'an', 'the'};
  static const _splitPattern = r'\s*(?:/|\||;|،|,|\bor\b|\bأو\b|\bاو\b)\s*';

  static final RegExp _arabicDiacritics = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]',
  );
  static final RegExp _nonWordUnicode = RegExp(
    r'[^\p{L}\p{N}\s]',
    unicode: true,
  );
  static final RegExp _multiSpace = RegExp(r'\s+');
  static final RegExp _splitNonWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  static const Map<String, String> _arabicDigits = {
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
    '۰': '0',
    '۱': '1',
    '۲': '2',
    '۳': '3',
    '۴': '4',
    '۵': '5',
    '۶': '6',
    '۷': '7',
    '۸': '8',
    '۹': '9',
  };

  static bool isCorrect({
    required String userAnswer,
    required String correctAnswer,
  }) {
    return match(userAnswer, correctAnswer).isCorrect;
  }

  static AnswerResult match(String userAnswer, String correctAnswer) {
    final user = _normalize(userAnswer);
    final correct = _normalize(correctAnswer);

    if (user.isEmpty || correct.isEmpty) {
      return const AnswerResult(
        isCorrect: false,
        matchType: MatchType.wrong,
        similarity: 0.0,
      );
    }

    if (user == correct) {
      return const AnswerResult(
        isCorrect: true,
        matchType: MatchType.exact,
        similarity: 1.0,
      );
    }

    final alternatives = _splitAlternatives(correctAnswer)
        .map(_normalize)
        .where((value) => value.isNotEmpty);
    for (final alternative in alternatives) {
      if (user == alternative) {
        return const AnswerResult(
          isCorrect: true,
          matchType: MatchType.alternative,
          similarity: 1.0,
        );
      }
    }

    final userNum = _extractPureNumber(user);
    final correctNum = _extractPureNumber(correct);
    if (userNum != null && correctNum != null && userNum == correctNum) {
      return const AnswerResult(
        isCorrect: true,
        matchType: MatchType.numeric,
        similarity: 1.0,
      );
    }

    final shorterLen = user.length < correct.length
        ? user.length
        : correct.length;
    final longerLen = user.length > correct.length
        ? user.length
        : correct.length;

    if ((user.contains(correct) || correct.contains(user)) &&
        !_hasNegationConflict(user, correct)) {
      if (shorterLen >= 3 && (shorterLen / longerLen >= 0.45)) {
        return const AnswerResult(
          isCorrect: true,
          matchType: MatchType.partial,
          similarity: 0.8,
        );
      }
    }

    final distance = _levenshtein(user, correct);
    final similarity = (longerLen - distance) / longerLen;
    final maxDistanceAllowed = longerLen <= 5 ? 0 : (longerLen <= 10 ? 1 : 2);

    if (distance <= maxDistanceAllowed && similarity >= 0.82) {
      return AnswerResult(
        isCorrect: true,
        matchType: MatchType.fuzzy,
        similarity: similarity,
      );
    }

    return const AnswerResult(
      isCorrect: false,
      matchType: MatchType.wrong,
      similarity: 0.0,
    );
  }

  static String _normalize(String str) {
    var value = str.toLowerCase().trim();
    value = _normalizeDigits(value);
    value = _normalizeArabic(value);
    value = value.replaceAll(_nonWordUnicode, ' ');
    value = value.replaceAll(_multiSpace, ' ').trim();

    final words = value.split(' ').where((word) => word.isNotEmpty).toList();
    if (words.length > 1 && _englishArticles.contains(words.first)) {
      words.removeAt(0);
    }
    final normalizedWords = words.map(_stripArabicDefiniteArticle).toList();
    return normalizedWords.join(' ');
  }

  static String _normalizeDigits(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      buffer.write(_arabicDigits[ch] ?? ch);
    }
    return buffer.toString();
  }

  static String _normalizeArabic(String input) {
    return input
        .replaceAll(_arabicDiacritics, '')
        .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي');
  }

  static String _stripArabicDefiniteArticle(String word) {
    if (word.startsWith('ال') && word.length > 4) {
      return word.substring(2);
    }
    return word;
  }

  static Iterable<String> _splitAlternatives(String raw) {
    return raw.split(
      RegExp(_splitPattern, caseSensitive: false, unicode: true),
    );
  }

  static num? _extractPureNumber(String str) {
    final parsed = num.tryParse(str);
    if (parsed != null) return parsed;

    const words = {
      'zero': 0,
      'one': 1,
      'two': 2,
      'three': 3,
      'four': 4,
      'five': 5,
      'six': 6,
      'seven': 7,
      'eight': 8,
      'nine': 9,
      'ten': 10,
      'صفر': 0,
      'واحد': 1,
      'اثنان': 2,
      'اثنين': 2,
      'تنين': 2,
      'ثلاثه': 3,
      'تلاته': 3,
      'اربعه': 4,
      'خمسه': 5,
      'سته': 6,
      'سبعه': 7,
      'ثمانيه': 8,
      'تسعه': 9,
      'عشره': 10,
    };

    return words[str];
  }

  static bool _hasNegationConflict(String s1, String s2) {
    const negations = {
      'not',
      'no',
      'never',
      'non',
      'without',
      'dont',
      'isnt',
      'arent',
      'cannot',
      'لا',
      'ليس',
      'ليست',
      'لم',
      'لن',
      'غير',
      'بدون',
      'مش',
      'ما',
    };
    final words1 = s1.split(_splitNonWord).where((w) => w.isNotEmpty).toSet();
    final words2 = s2.split(_splitNonWord).where((w) => w.isNotEmpty).toSet();

    final hasNeg1 = words1.any(negations.contains);
    final hasNeg2 = words2.any(negations.contains);

    return hasNeg1 != hasNeg2;
  }

  static int _levenshtein(String s1, String s2) {
    if (s1 == s2) return 0;
    if (s1.isEmpty) return s2.length;
    if (s2.isEmpty) return s1.length;

    var v0 = List<int>.generate(s2.length + 1, (i) => i);
    var v1 = List<int>.filled(s2.length + 1, 0);

    for (var i = 0; i < s1.length; i++) {
      v1[0] = i + 1;

      for (var j = 0; j < s2.length; j++) {
        final cost = s1[i] == s2[j] ? 0 : 1;
        v1[j + 1] = _min3(v1[j] + 1, v0[j + 1] + 1, v0[j] + cost);
      }

      final temp = v0;
      v0 = v1;
      v1 = temp;
    }

    return v0[s2.length];
  }

  static int _min3(int a, int b, int c) {
    return (a < b) ? (a < c ? a : c) : (b < c ? b : c);
  }
}
