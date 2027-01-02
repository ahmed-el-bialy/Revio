import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../../core/constants/app_constants.dart';
import '../../cards/data/models/card_model.dart';
import '../../quiz/data/models/quiz_result_model.dart';
import 'backup_data.dart';

enum BackupErrorCode {
  unreadable,
  notOurFormat,
  unsupportedFormatVersion,
  corrupt,
  newerThanApp,
  malformedPayload,
  writeFailed,
}

class BackupException implements Exception {
  const BackupException(this.code, {this.detail});

  final BackupErrorCode code;
  final String? detail;

  @override
  String toString() {
    return 'BackupException($code${detail == null ? '' : ': $detail'})';
  }
}

/// Encodes and verifies the versioned, checksummed Revio backup envelope.
class BackupCodec {
  const BackupCodec();

  static const String format = 'revio.backup';
  static const int formatVersion = 2;

  String encode(BackupData data, {DateTime? nowUtc}) {
    final payload = _jsonSafeMap(data.toPayload());
    final checksum = _checksumFor(payload);
    final envelope = <String, dynamic>{
      'format': format,
      'formatVersion': formatVersion,
      'schemaVersion': AppConstants.backupSchemaVersion,
      'appVersion': AppConstants.appVersion,
      'exportedAtUtc': (nowUtc ?? DateTime.now()).toUtc().toIso8601String(),
      'checksum': 'sha256:$checksum',
      'payload': payload,
    };
    return const JsonEncoder.withIndent('  ').convert(envelope);
  }

  BackupData decode(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw const BackupException(BackupErrorCode.unreadable);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(trimmed);
    } on FormatException catch (error) {
      throw BackupException(BackupErrorCode.unreadable, detail: error.message);
    }

    if (decoded is! Map) {
      throw const BackupException(BackupErrorCode.notOurFormat);
    }
    final envelope = Map<String, dynamic>.from(decoded);
    if (envelope['format'] != format) {
      throw const BackupException(BackupErrorCode.notOurFormat);
    }

    final rawFormatVersion = envelope['formatVersion'];
    if (rawFormatVersion is! int || rawFormatVersion != formatVersion) {
      throw BackupException(
        BackupErrorCode.unsupportedFormatVersion,
        detail: '$rawFormatVersion',
      );
    }

    final rawChecksum = envelope['checksum'];
    final payload = envelope['payload'];
    if (rawChecksum is! String || !rawChecksum.startsWith('sha256:')) {
      throw const BackupException(BackupErrorCode.corrupt);
    }
    final expected = 'sha256:${_checksumFor(payload)}';
    if (rawChecksum != expected) {
      throw const BackupException(BackupErrorCode.corrupt);
    }

    final rawSchemaVersion = envelope['schemaVersion'];
    if (rawSchemaVersion is! int || rawSchemaVersion < 1) {
      throw const BackupException(BackupErrorCode.malformedPayload);
    }
    if (rawSchemaVersion > AppConstants.backupSchemaVersion) {
      throw BackupException(
        BackupErrorCode.newerThanApp,
        detail: '$rawSchemaVersion',
      );
    }

    if (payload is! Map) {
      throw const BackupException(BackupErrorCode.malformedPayload);
    }
    return _parsePayload(Map<String, dynamic>.from(payload));
  }

  BackupData _parsePayload(Map<String, dynamic> payload) {
    final rawCards = payload['cards'];
    final rawFsrs = payload['fsrs'];
    final rawCustom = payload['customCategories'];
    final rawDeleted = payload['deletedCoreCategories'];
    final rawHistory = payload['quizHistory'];
    if (rawCards is! List ||
        rawFsrs is! Map ||
        rawCustom is! List ||
        rawDeleted is! List ||
        rawHistory is! List) {
      throw const BackupException(BackupErrorCode.malformedPayload);
    }

    final cards = <CardModel>[];
    final cardIds = <String>{};
    for (final item in rawCards) {
      if (item is! Map) {
        throw const BackupException(BackupErrorCode.malformedPayload);
      }
      final card = _parseCard(Map<String, dynamic>.from(item));
      if (!cardIds.add(card.id)) {
        throw const BackupException(BackupErrorCode.malformedPayload);
      }
      cards.add(card);
    }

    final fsrs = _parseJsonMap(rawFsrs);

    final customCategories = _parseCategories(rawCustom);
    final deletedCategories = _parseCategories(rawDeleted)
        .where((category) => category.toLowerCase() != 'no topic')
        .toList();

    final quizHistory = <Map<String, dynamic>>[];
    final historyIds = <String>{};
    for (final item in rawHistory) {
      if (item is! Map) {
        throw const BackupException(BackupErrorCode.malformedPayload);
      }
      final result = _parseQuizResult(Map<String, dynamic>.from(item));
      if (!historyIds.add(result.id)) {
        throw const BackupException(BackupErrorCode.malformedPayload);
      }
      quizHistory.add(result.toMap());
    }

    return BackupData(
      cards: cards,
      fsrsState: fsrs,
      customCategories: customCategories,
      deletedCoreCategories: deletedCategories,
      quizHistory: quizHistory,
    );
  }

  CardModel _parseCard(Map<String, dynamic> map) {
    final id = map['id'];
    final front = map['front'];
    final back = map['back'];
    final category = map['category'];
    final hint = map['hint'];
    final isFavorite = map['isFavorite'];
    final difficulty = map['difficulty'];
    final rawCreatedAt = map['createdAt'];

    if (id is! String ||
        id.trim().isEmpty ||
        front is! String ||
        front.trim().isEmpty ||
        back is! String ||
        back.trim().isEmpty ||
        (category != null && category is! String) ||
        (hint != null && hint is! String) ||
        (isFavorite != null && isFavorite is! bool) ||
        (difficulty != null && difficulty is! int) ||
        (rawCreatedAt != null && rawCreatedAt is! String)) {
      throw const BackupException(BackupErrorCode.malformedPayload);
    }

    DateTime? createdAt;
    if (rawCreatedAt is String) {
      createdAt = DateTime.tryParse(rawCreatedAt)?.toUtc();
      if (createdAt == null) {
        throw const BackupException(BackupErrorCode.malformedPayload);
      }
    }

    return CardModel(
      id: id,
      category: category as String?,
      front: front,
      hint: hint as String?,
      back: back,
      isFavorite: isFavorite as bool?,
      difficulty: difficulty as int?,
      createdAt: createdAt,
    );
  }

  List<String> _parseCategories(List<dynamic> raw) {
    final seen = <String>{};
    final categories = <String>[];
    for (final item in raw) {
      if (item is! String || item.trim().isEmpty) {
        throw const BackupException(BackupErrorCode.malformedPayload);
      }
      final category = item.trim();
      if (seen.add(category.toLowerCase())) {
        categories.add(category);
      }
    }
    return categories;
  }

  QuizResultModel _parseQuizResult(Map<String, dynamic> map) {
    final id = map['id'];
    final modeName = map['modeName'];
    final totalCards = map['totalCards'];
    final correctCount = map['correctCount'];
    final wrongCount = map['wrongCount'];
    final skippedCount = map['skippedCount'];
    final timeTakenSeconds = map['timeTakenSeconds'];
    final rawTimestamp = map['timestamp'];

    bool isCount(Object? value) => value is int && value >= 0;

    if (id is! String ||
        id.trim().isEmpty ||
        modeName is! String ||
        modeName.trim().isEmpty ||
        !isCount(totalCards) ||
        !isCount(correctCount) ||
        !isCount(wrongCount) ||
        !isCount(skippedCount) ||
        !isCount(timeTakenSeconds) ||
        rawTimestamp is! String) {
      throw const BackupException(BackupErrorCode.malformedPayload);
    }
    final timestamp = DateTime.tryParse(rawTimestamp);
    if (timestamp == null) {
      throw const BackupException(BackupErrorCode.malformedPayload);
    }
    return QuizResultModel(
      id: id,
      modeName: modeName,
      totalCards: totalCards as int,
      correctCount: correctCount as int,
      wrongCount: wrongCount as int,
      skippedCount: skippedCount as int,
      timeTakenSeconds: timeTakenSeconds as int,
      timestamp: timestamp,
    );
  }

  Map<String, dynamic> _parseJsonMap(Map<dynamic, dynamic> raw) {
    final result = <String, dynamic>{};
    for (final entry in raw.entries) {
      if (entry.key is! String || !_isJsonValue(entry.value)) {
        throw const BackupException(BackupErrorCode.malformedPayload);
      }
      result[entry.key as String] = _copyJsonValue(entry.value);
    }
    return result;
  }

  Map<String, dynamic> _jsonSafeMap(Map<String, dynamic> raw) {
    return _parseJsonMap(raw);
  }

  bool _isJsonValue(Object? value) {
    if (value == null || value is num || value is bool || value is String) {
      return true;
    }
    if (value is List) return value.every(_isJsonValue);
    if (value is Map) {
      return value.entries.every(
        (entry) => entry.key is String && _isJsonValue(entry.value),
      );
    }
    return false;
  }

  Object? _copyJsonValue(Object? value) {
    if (value is Map) {
      return <String, dynamic>{
        for (final entry in value.entries)
          entry.key as String: _copyJsonValue(entry.value),
      };
    }
    if (value is List) return value.map(_copyJsonValue).toList();
    return value;
  }

  String _checksumFor(Object? payload) {
    final canonical = canonicalJson(payload);
    return sha256.convert(utf8.encode(canonical)).toString();
  }

  /// Canonical JSON sorts object keys recursively so checksums do not depend on
  /// map insertion order.
  static String canonicalJson(Object? value) {
    return jsonEncode(_canonicalize(value));
  }

  static Object? _canonicalize(Object? value) {
    if (value is Map) {
      final keys = value.keys.map((key) => key.toString()).toList()..sort();
      final sorted = <String, Object?>{};
      for (final key in keys) {
        sorted[key] = _canonicalize(value[key]);
      }
      return sorted;
    }
    if (value is List) {
      return value.map(_canonicalize).toList();
    }
    return value;
  }
}
