import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:revio/features/cards/data/models/card_model.dart';
import 'package:revio/features/settings/backup/backup_codec.dart';
import 'package:revio/features/settings/backup/backup_data.dart';
import 'package:revio/features/settings/backup/backup_repository.dart';
import 'package:revio/features/settings/backup/backup_store.dart';
import 'package:revio/features/settings/backup/hive_backup_store.dart';
import 'package:revio/hive_registrar.g.dart';

class _Boxes {
  _Boxes({
    required this.cards,
    required this.fsrs,
    required this.custom,
    required this.deleted,
    required this.history,
  });

  final Box<CardModel> cards;
  final Box<dynamic> fsrs;
  final Box<String> custom;
  final Box<String> deleted;
  final Box<dynamic> history;

  HiveBackupStore get store => HiveBackupStore(
    cardsBox: cards,
    fsrsBox: fsrs,
    customCategoriesBox: custom,
    deletedCoreCategoriesBox: deleted,
    quizHistoryBox: history,
  );

  Future<void> close() async {
    await cards.close();
    await fsrs.close();
    await custom.close();
    await deleted.close();
    await history.close();
  }
}

void main() {
  late Directory tempDir;
  var counter = 0;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('revio_hive_backup_test');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapters();
    }
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  Future<_Boxes> openBoxes() async {
    final suffix = '${DateTime.now().microsecondsSinceEpoch}_${counter++}';
    return _Boxes(
      cards: await Hive.openBox<CardModel>('cards_$suffix'),
      fsrs: await Hive.openBox<dynamic>('fsrs_$suffix'),
      custom: await Hive.openBox<String>('custom_$suffix'),
      deleted: await Hive.openBox<String>('deleted_$suffix'),
      history: await Hive.openBox<dynamic>('history_$suffix'),
    );
  }

  test('exports all boxes including FSRS scalars and reviewed days', () async {
    final boxes = await openBoxes();
    addTearDown(boxes.close);
    await boxes.cards.put(
      'card-1',
      CardModel(
        id: 'card-1',
        category: 'Science',
        front: 'Front',
        back: 'Back',
        isFavorite: true,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    );
    await boxes.fsrs.put('card-1', {'cardId': 1, 'stability': 2.5});
    await boxes.fsrs.put('__reviewed_days__', ['2026-01-01']);
    await boxes.fsrs.put('__today_count_2026-1-1', 3);
    await boxes.custom.addAll(['Biology']);
    await boxes.deleted.addAll(['Math', 'No Topic']);
    await boxes.history.put('quiz-1', {
      'id': 'quiz-1',
      'modeName': 'Multiple Choice',
      'totalCards': 4,
      'correctCount': 3,
      'wrongCount': 1,
      'skippedCount': 0,
      'timeTakenSeconds': 30,
      'timestamp': '2026-01-01T12:00:00.000Z',
    });

    final data = await boxes.store.read();

    expect(data.cards.single.id, 'card-1');
    expect(data.cards.single.isFavorite, isTrue);
    expect(data.fsrsState['card-1'], {'cardId': 1, 'stability': 2.5});
    expect(data.fsrsState['__reviewed_days__'], ['2026-01-01']);
    expect(data.fsrsState['__today_count_2026-1-1'], 3);
    expect(data.customCategories, ['Biology']);
    expect(data.deletedCoreCategories, ['Math']);
    expect(data.quizHistory.single['id'], 'quiz-1');
  });

  test('merge adds missing records and preserves existing ones', () async {
    final boxes = await openBoxes();
    addTearDown(boxes.close);
    await boxes.cards.put(
      'card-1',
      CardModel(id: 'card-1', front: 'Existing', back: 'Back'),
    );
    await boxes.fsrs.put('card-1', {'stability': 1.0});
    await boxes.fsrs.put('__reviewed_days__', ['2026-01-01']);
    await boxes.fsrs.put('__today_count_2026-1-2', 2);
    await boxes.custom.addAll(['Existing']);
    await boxes.deleted.addAll(['Math']);
    await boxes.history.put('quiz-1', {
      'id': 'quiz-1',
      'modeName': 'Multiple Choice',
      'totalCards': 1,
      'correctCount': 1,
      'wrongCount': 0,
      'skippedCount': 0,
      'timeTakenSeconds': 1,
      'timestamp': '2026-01-01T12:00:00.000Z',
    });

    final incoming = BackupData(
      cards: [
        CardModel(id: 'card-1', front: 'Duplicate', back: 'Back'),
        CardModel(id: 'card-2', front: 'New', back: 'Back'),
      ],
      fsrsState: {
        'card-1': {'stability': 9.0},
        'card-2': {'stability': 2.0},
        '__reviewed_days__': ['2026-01-02'],
        '__today_count_2026-1-2': 7,
        '__today_count_2026-1-3': 1,
      },
      customCategories: ['existing', 'Biology'],
      deletedCoreCategories: ['Science', 'No Topic'],
      quizHistory: [
        {
          'id': 'quiz-1',
          'modeName': 'Multiple Choice',
          'totalCards': 1,
          'correctCount': 1,
          'wrongCount': 0,
          'skippedCount': 0,
          'timeTakenSeconds': 1,
          'timestamp': '2026-01-01T12:00:00.000Z',
        },
        {
          'id': 'quiz-2',
          'modeName': 'Smart Typing',
          'totalCards': 2,
          'correctCount': 2,
          'wrongCount': 0,
          'skippedCount': 0,
          'timeTakenSeconds': 2,
          'timestamp': '2026-01-02T12:00:00.000Z',
        },
      ],
    );

    await boxes.store.apply(incoming, RestoreMode.merge);

    expect(boxes.cards.length, 2);
    expect(boxes.cards.get('card-1')!.front, 'Existing');
    expect(boxes.cards.get('card-2')!.front, 'New');
    final av = boxes.fsrs.get('card-1') as Map;
    expect(av['stability'], 1.0);
    expect(boxes.fsrs.get('card-2'), {'stability': 2.0});
    expect(boxes.fsrs.get('__reviewed_days__'), ['2026-01-01', '2026-01-02']);
    expect(boxes.fsrs.get('__today_count_2026-1-2'), 7);
    expect(boxes.fsrs.get('__today_count_2026-1-3'), 1);
    expect(boxes.custom.values.toList()..sort(), ['Biology', 'Existing']);
    expect(boxes.deleted.values.toList()..sort(), ['Math', 'Science']);
    expect(boxes.history.length, 2);
  });

  test('replace clears everything before writing the backup', () async {
    final boxes = await openBoxes();
    addTearDown(boxes.close);
    await boxes.cards.put(
      'old-card',
      CardModel(id: 'old-card', front: 'Old', back: 'Back'),
    );
    await boxes.fsrs.put('old-card', {'stability': 1.0});
    await boxes.fsrs.put('__reviewed_days__', ['2026-01-01']);
    await boxes.custom.add('Old');
    await boxes.deleted.add('Math');
    await boxes.history.put('old-quiz', {
      'id': 'old-quiz',
      'modeName': 'Multiple Choice',
      'totalCards': 1,
      'correctCount': 0,
      'wrongCount': 1,
      'skippedCount': 0,
      'timeTakenSeconds': 1,
      'timestamp': '2026-01-01T12:00:00.000Z',
    });

    final incoming = BackupData(
      cards: [CardModel(id: 'new-card', front: 'New', back: 'Back')],
      fsrsState: {
        'new-card': {'stability': 4.2},
        '__reviewed_days__': ['2026-01-05'],
      },
      customCategories: const ['Biology'],
      deletedCoreCategories: const ['Science'],
      quizHistory: [
        {
          'id': 'new-quiz',
          'modeName': 'Smart Typing',
          'totalCards': 2,
          'correctCount': 2,
          'wrongCount': 0,
          'skippedCount': 0,
          'timeTakenSeconds': 5,
          'timestamp': '2026-01-05T12:00:00.000Z',
        },
      ],
    );

    await boxes.store.apply(incoming, RestoreMode.replace);

    expect(boxes.cards.keys.toList(), ['new-card']);
    expect(boxes.fsrs.keys.toList()..sort(), ['__reviewed_days__', 'new-card']);
    expect(boxes.custom.values.toList(), ['Biology']);
    expect(boxes.deleted.values.toList(), ['Science']);
    expect(boxes.history.keys.toList(), ['new-quiz']);
  });

  test('BackupRepository round-trips through real Hive boxes', () async {
    final source = await openBoxes();
    final target = await openBoxes();
    addTearDown(source.close);
    addTearDown(target.close);

    await source.cards.put(
      'card-1',
      CardModel(
        id: 'card-1',
        category: 'Science',
        front: 'Q',
        hint: 'H',
        back: 'A',
        difficulty: 1,
        createdAt: DateTime.utc(2026, 1, 2),
      ),
    );
    await source.fsrs.put('card-1', {'stability': 3.3});
    await source.fsrs.put('__reviewed_days__', ['2026-01-02']);
    await source.fsrs.put('__today_count_2026-1-2', 5);
    await source.custom.add('Biology');
    await source.deleted.add('Math');
    await source.history.put('quiz-1', {
      'id': 'quiz-1',
      'modeName': 'Multiple Choice',
      'totalCards': 3,
      'correctCount': 2,
      'wrongCount': 1,
      'skippedCount': 0,
      'timeTakenSeconds': 20,
      'timestamp': '2026-01-02T12:00:00.000Z',
    });

    final sourceRepo = BackupRepository(store: source.store);
    final targetRepo = BackupRepository(store: target.store);
    final raw = await sourceRepo.exportBackup(
      nowUtc: DateTime.utc(2026, 1, 2, 16),
    );
    final report = await targetRepo.restoreBackup(
      raw,
      mode: RestoreMode.replace,
    );

    expect(report.cardsImported, 1);
    expect(target.cards.get('card-1')!.front, 'Q');
    expect(target.cards.get('card-1')!.difficulty, 1);
    expect(target.fsrs.get('card-1'), {'stability': 3.3});
    expect(target.fsrs.get('__reviewed_days__'), ['2026-01-02']);
    expect(target.fsrs.get('__today_count_2026-1-2'), 5);
    expect(target.custom.values.toList(), ['Biology']);
    expect(target.deleted.values.toList(), ['Math']);
    expect(target.history.length, 1);
  });

  test('codec detects tampering of an exported Hive backup', () async {
    final boxes = await openBoxes();
    addTearDown(boxes.close);
    await boxes.cards.put(
      'card-1',
      CardModel(id: 'card-1', front: 'Q', back: 'A'),
    );
    final repo = BackupRepository(store: boxes.store);
    final raw = await repo.exportBackup();
    final tampered = raw.replaceFirst('"Q"', '"Changed"');

    await expectLater(
      repo.restoreBackup(tampered, mode: RestoreMode.replace),
      throwsA(
        isA<BackupException>().having(
          (e) => e.code,
          'code',
          BackupErrorCode.corrupt,
        ),
      ),
    );
    expect(boxes.cards.get('card-1')!.front, 'Q');
  });
}
