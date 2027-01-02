import 'package:flutter_test/flutter_test.dart';
import 'package:revio/features/cards/data/models/card_model.dart';
import 'package:revio/features/settings/backup/backup_codec.dart';
import 'package:revio/features/settings/backup/backup_data.dart';
import 'package:revio/features/settings/backup/backup_repository.dart';
import 'package:revio/features/settings/backup/backup_store.dart';

import 'support/in_memory_backup_store.dart';

CardModel _card(String id, {String front = 'Front'}) => CardModel(
  id: id,
  category: 'General',
  front: front,
  back: 'Back $id',
  createdAt: DateTime.utc(2026, 1, 1),
);

BackupData _existingData() => BackupData(
  cards: [_card('card-1', front: 'Existing')],
  fsrsState: {
    'card-1': {'stability': 1.0},
    '__reviewed_days__': ['2026-01-01'],
    '__today_count_2026-1-2': 2,
  },
  customCategories: ['Existing'],
  deletedCoreCategories: ['Math'],
  quizHistory: [
    {
      'id': 'quiz-1',
      'modeName': 'Multiple Choice',
      'totalCards': 5,
      'correctCount': 4,
      'wrongCount': 1,
      'skippedCount': 0,
      'timeTakenSeconds': 40,
      'timestamp': '2026-01-01T10:00:00.000Z',
    },
  ],
);

BackupData _incomingData() => BackupData(
  cards: [
    _card('card-1', front: 'Incoming duplicate'),
    _card('card-2', front: 'New card'),
  ],
  fsrsState: {
    'card-1': {'stability': 9.0},
    'card-2': {'stability': 2.0},
    '__reviewed_days__': ['2026-01-02'],
    '__today_count_2026-1-2': 7,
    '__today_count_2026-1-3': 1,
  },
  customCategories: ['existing', 'New'],
  deletedCoreCategories: ['Science', 'No Topic'],
  quizHistory: [
    {
      'id': 'quiz-1',
      'modeName': 'Multiple Choice',
      'totalCards': 5,
      'correctCount': 4,
      'wrongCount': 1,
      'skippedCount': 0,
      'timeTakenSeconds': 40,
      'timestamp': '2026-01-01T10:00:00.000Z',
    },
    {
      'id': 'quiz-2',
      'modeName': 'Smart Typing',
      'totalCards': 8,
      'correctCount': 5,
      'wrongCount': 3,
      'skippedCount': 0,
      'timeTakenSeconds': 75,
      'timestamp': '2026-01-02T10:00:00.000Z',
    },
  ],
);

void main() {
  test('exportBackup encodes the current store data', () async {
    final store = InMemoryBackupStore(_existingData());
    final repo = BackupRepository(store: store);
    final raw = await repo.exportBackup(nowUtc: DateTime.utc(2026, 1, 2));

    final decoded = const BackupCodec().decode(raw);
    expect(decoded.cards.single.id, 'card-1');
    expect(decoded.customCategories, ['Existing']);
  });

  test('merge keeps existing records and adds only missing ones', () async {
    final store = InMemoryBackupStore(_existingData());
    final repo = BackupRepository(store: store);

    final report = await repo.restoreBackup(
      const BackupCodec().encode(_incomingData()),
      mode: RestoreMode.merge,
    );

    expect(report.mode, RestoreMode.merge);
    expect(report.cardsImported, 1);
    expect(report.cardsSkipped, 1);
    expect(report.categoriesImported, 1);
    expect(report.historyImported, 1);

    final merged = store.data;
    expect(merged.cards, hasLength(2));
    expect(
      merged.cards.firstWhere((card) => card.id == 'card-1').front,
      'Existing',
    );
    expect(
      merged.cards.firstWhere((card) => card.id == 'card-2').front,
      'New card',
    );
    expect(merged.fsrsState['__reviewed_days__'], ['2026-01-01', '2026-01-02']);
    expect(merged.fsrsState['__today_count_2026-1-2'], 7);
    expect(merged.fsrsState['__today_count_2026-1-3'], 1);
    expect((merged.fsrsState['card-1'] as Map)['stability'], 1.0);
    expect(merged.fsrsState['card-2'], {'stability': 2.0});
    expect(merged.customCategories, ['Existing', 'New']);
    expect(merged.deletedCoreCategories, ['Math', 'Science']);
    expect(merged.quizHistory, hasLength(2));
  });

  test('replace swaps the entire store contents', () async {
    final store = InMemoryBackupStore(_existingData());
    final repo = BackupRepository(store: store);
    final incoming = _incomingData();

    final report = await repo.restoreBackup(
      const BackupCodec().encode(incoming),
      mode: RestoreMode.replace,
    );

    expect(report.mode, RestoreMode.replace);
    expect(report.cardsImported, 2);
    expect(report.cardsSkipped, 0);
    expect(report.categoriesImported, 2);
    expect(report.historyImported, 2);
    expect(store.data.cards.map((c) => c.id), ['card-1', 'card-2']);
    expect(store.data.deletedCoreCategories, ['Science']);
    expect(store.data.quizHistory, hasLength(2));
  });

  test('rolls back a partial write and reports writeFailed', () async {
    final before = _existingData();
    final store = FailingApplyBackupStore(before);
    final repo = BackupRepository(store: store);

    await expectLater(
      repo.restoreBackup(
        const BackupCodec().encode(_incomingData()),
        mode: RestoreMode.merge,
      ),
      throwsA(
        isA<BackupException>().having(
          (e) => e.code,
          'code',
          BackupErrorCode.writeFailed,
        ),
      ),
    );

    expect(store.data.cards, hasLength(before.cards.length));
    expect(store.data.cards.single.front, 'Existing');
    expect(store.data.fsrsState, before.fsrsState);
    expect(store.data.quizHistory, hasLength(1));
  });

  test('reports writeFailed when rollback also fails', () async {
    final store = FailingApplyBackupStore(_existingData(), failRollback: true);
    final repo = BackupRepository(store: store);

    await expectLater(
      repo.restoreBackup(
        const BackupCodec().encode(_incomingData()),
        mode: RestoreMode.merge,
      ),
      throwsA(
        isA<BackupException>()
            .having((e) => e.code, 'code', BackupErrorCode.writeFailed)
            .having((e) => e.detail, 'detail', contains('rollback failed')),
      ),
    );
  });

  test('invalid backup never reads or writes the store', () async {
    final store = InMemoryBackupStore(_existingData());
    final repo = BackupRepository(store: store);

    await expectLater(
      repo.restoreBackup('not json', mode: RestoreMode.replace),
      throwsA(
        isA<BackupException>().having(
          (e) => e.code,
          'code',
          BackupErrorCode.unreadable,
        ),
      ),
    );

    expect(store.readCount, 0);
    expect(store.applyCount, 0);
  });
}
