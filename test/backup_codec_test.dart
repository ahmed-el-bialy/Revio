import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revio/core/constants/app_constants.dart';
import 'package:revio/features/cards/data/models/card_model.dart';
import 'package:revio/features/settings/backup/backup_codec.dart';
import 'package:revio/features/settings/backup/backup_data.dart';

BackupData _sampleData() {
  return BackupData(
    cards: [
      CardModel(
        id: 'card-1',
        category: 'Science',
        front: 'What is H2O?',
        hint: 'A liquid',
        back: 'Water',
        isFavorite: true,
        difficulty: 2,
        createdAt: DateTime.utc(2026, 1, 2, 10, 30),
      ),
      CardModel(
        id: 'card-2',
        front: '2 + 2',
        back: '4',
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    ],
    fsrsState: {
      'card-1': {
        'cardId': 123,
        'due': '2026-01-05T10:00:00.000Z',
        'stability': 2.5,
        'difficulty': 5.1,
      },
      '__reviewed_days__': ['2026-01-01', '2026-01-02'],
      '__today_count_2026-1-2': 4,
    },
    customCategories: ['Biology', 'Chemistry'],
    deletedCoreCategories: ['Math'],
    quizHistory: [
      {
        'id': 'quiz-1',
        'modeName': 'Multiple Choice',
        'totalCards': 10,
        'correctCount': 8,
        'wrongCount': 1,
        'skippedCount': 1,
        'timeTakenSeconds': 95,
        'timestamp': '2026-01-02T12:00:00.000Z',
      },
    ],
  );
}

String _checksum(Object? payload) =>
    'sha256:${sha256.convert(utf8.encode(BackupCodec.canonicalJson(payload)))}';

String _rewrap(
  String encoded, {
  Object? payload,
  Object? checksum,
  Object? formatVersion,
  Object? schemaVersion,
  Object? format,
}) {
  final envelope = jsonDecode(encoded) as Map<String, dynamic>;
  if (payload != null) envelope['payload'] = payload;
  if (formatVersion != null) envelope['formatVersion'] = formatVersion;
  if (schemaVersion != null) envelope['schemaVersion'] = schemaVersion;
  if (format != null) envelope['format'] = format;
  if (checksum != null) {
    envelope['checksum'] = checksum;
  } else if (payload != null) {
    envelope['checksum'] = _checksum(payload);
  }
  return jsonEncode(envelope);
}

Matcher _throwsBackup(BackupErrorCode code) =>
    throwsA(isA<BackupException>().having((e) => e.code, 'code', code));

void main() {
  const codec = BackupCodec();
  final now = DateTime.utc(2026, 1, 2, 15, 0);

  test('encode writes the versioned checksummed envelope', () {
    final encoded = codec.encode(_sampleData(), nowUtc: now);
    final envelope = jsonDecode(encoded) as Map<String, dynamic>;

    expect(envelope['format'], 'revio.backup');
    expect(envelope['formatVersion'], 2);
    expect(envelope['schemaVersion'], AppConstants.backupSchemaVersion);
    expect(envelope['appVersion'], AppConstants.appVersion);
    expect(envelope['exportedAtUtc'], now.toIso8601String());
    expect(envelope['checksum'], startsWith('sha256:'));
    expect(envelope['checksum'], _checksum(envelope['payload']));
  });

  test('round-trips all fields exactly', () {
    final decoded = codec.decode(codec.encode(_sampleData(), nowUtc: now));

    expect(decoded.cards, hasLength(2));
    expect(decoded.cards.first.id, 'card-1');
    expect(decoded.cards.first.category, 'Science');
    expect(decoded.cards.first.front, 'What is H2O?');
    expect(decoded.cards.first.hint, 'A liquid');
    expect(decoded.cards.first.back, 'Water');
    expect(decoded.cards.first.isFavorite, isTrue);
    expect(decoded.cards.first.difficulty, 2);
    expect(decoded.cards.first.createdAt, DateTime.utc(2026, 1, 2, 10, 30));
    expect(decoded.cards.last.category, isNull);
    expect(decoded.cards.last.isFavorite, isNull);

    expect(decoded.fsrsState['__reviewed_days__'], [
      '2026-01-01',
      '2026-01-02',
    ]);
    expect(decoded.fsrsState['__today_count_2026-1-2'], 4);
    expect((decoded.fsrsState['card-1'] as Map)['stability'], 2.5);
    expect(decoded.customCategories, ['Biology', 'Chemistry']);
    expect(decoded.deletedCoreCategories, ['Math']);
    expect(decoded.quizHistory.single['id'], 'quiz-1');
    expect(decoded.quizHistory.single['modeName'], 'Multiple Choice');
    expect(decoded.quizHistory.single['correctCount'], 8);
  });

  test('checksum ignores payload map insertion order', () {
    final encoded = codec.encode(_sampleData(), nowUtc: now);
    final envelope = jsonDecode(encoded) as Map<String, dynamic>;
    final payload = Map<String, dynamic>.from(envelope['payload'] as Map);
    final reversed = Map<String, dynamic>.fromEntries(
      payload.entries.toList().reversed,
    );
    final reordered = _rewrap(encoded, payload: reversed);

    expect(codec.decode(reordered).cards, hasLength(2));
  });

  test('detects payload tampering', () {
    final encoded = codec.encode(_sampleData(), nowUtc: now);
    final envelope = jsonDecode(encoded) as Map<String, dynamic>;
    final payload = Map<String, dynamic>.from(envelope['payload'] as Map);
    final cards = [...(payload['cards'] as List)];
    final firstCard = Map<String, dynamic>.from(cards.first as Map);
    firstCard['back'] = 'Tampered';
    cards[0] = firstCard;
    payload['cards'] = cards;
    final tampered = _rewrap(
      encoded,
      payload: payload,
      checksum: envelope['checksum'],
    );

    expect(
      () => codec.decode(tampered),
      _throwsBackup(BackupErrorCode.corrupt),
    );
  });

  test('reports unreadable input', () {
    expect(() => codec.decode(''), _throwsBackup(BackupErrorCode.unreadable));
    expect(
      () => codec.decode('   '),
      _throwsBackup(BackupErrorCode.unreadable),
    );
    expect(
      () => codec.decode('{not json'),
      _throwsBackup(BackupErrorCode.unreadable),
    );
  });

  test('reports foreign formats', () {
    expect(
      () => codec.decode('[]'),
      _throwsBackup(BackupErrorCode.notOurFormat),
    );
    expect(
      () => codec.decode('{"format":"other"}'),
      _throwsBackup(BackupErrorCode.notOurFormat),
    );
  });

  test('rejects unsupported format versions', () {
    final encoded = codec.encode(_sampleData(), nowUtc: now);
    final newer = _rewrap(encoded, formatVersion: 3);
    expect(
      () => codec.decode(newer),
      _throwsBackup(BackupErrorCode.unsupportedFormatVersion),
    );
    final invalid = _rewrap(encoded, formatVersion: '2');
    expect(
      () => codec.decode(invalid),
      _throwsBackup(BackupErrorCode.unsupportedFormatVersion),
    );
  });

  test('rejects backups from a newer app schema', () {
    final encoded = codec.encode(_sampleData(), nowUtc: now);
    final newer = _rewrap(
      encoded,
      schemaVersion: AppConstants.backupSchemaVersion + 1,
    );
    expect(
      () => codec.decode(newer),
      _throwsBackup(BackupErrorCode.newerThanApp),
    );
  });

  test('rejects malformed payloads after checksum validation', () {
    final encoded = codec.encode(_sampleData(), nowUtc: now);
    final envelope = jsonDecode(encoded) as Map<String, dynamic>;
    final payload = Map<String, dynamic>.from(envelope['payload'] as Map);

    final missing = Map<String, dynamic>.from(payload)..remove('quizHistory');
    expect(
      () => codec.decode(_rewrap(encoded, payload: missing)),
      _throwsBackup(BackupErrorCode.malformedPayload),
    );

    final duplicateCards = Map<String, dynamic>.from(payload);
    final cards = [...(payload['cards'] as List)];
    cards.add(Map<String, dynamic>.from(cards.first as Map));
    duplicateCards['cards'] = cards;
    expect(
      () => codec.decode(_rewrap(encoded, payload: duplicateCards)),
      _throwsBackup(BackupErrorCode.malformedPayload),
    );

    final badFsrs = Map<String, dynamic>.from(payload)
      ..['fsrs'] = {
        'card-1': {'bad': true},
      };
    expect(
      () => codec.decode(_rewrap(encoded, payload: badFsrs)),
      isNot(throwsA(anything)),
    );

    final badHistory = Map<String, dynamic>.from(payload);
    final history = [...(payload['quizHistory'] as List)];
    final entry = Map<String, dynamic>.from(history.first as Map)
      ..['timestamp'] = 'not-a-date';
    history[0] = entry;
    badHistory['quizHistory'] = history;
    expect(
      () => codec.decode(_rewrap(encoded, payload: badHistory)),
      _throwsBackup(BackupErrorCode.malformedPayload),
    );

    final emptyCard = Map<String, dynamic>.from(payload);
    final emptyCards = [...(payload['cards'] as List)];
    emptyCards[0] = Map<String, dynamic>.from(emptyCards[0] as Map)
      ..['id'] = ' ';
    emptyCard['cards'] = emptyCards;
    expect(
      () => codec.decode(_rewrap(encoded, payload: emptyCard)),
      _throwsBackup(BackupErrorCode.malformedPayload),
    );
  });

  test('drops protected No Topic from deleted categories', () {
    final data = BackupData(
      cards: const [],
      fsrsState: const {},
      customCategories: const [],
      deletedCoreCategories: const ['No Topic', 'Science'],
      quizHistory: const [],
    );
    final decoded = codec.decode(codec.encode(data, nowUtc: now));
    expect(decoded.deletedCoreCategories, ['Science']);
  });

  test('canonical JSON sorts object keys recursively', () {
    expect(
      BackupCodec.canonicalJson({
        'b': 1,
        'a': {'z': 2, 'y': 3},
      }),
      '{"a":{"y":3,"z":2},"b":1}',
    );
  });
}
