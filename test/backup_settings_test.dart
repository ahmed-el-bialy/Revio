import 'package:flutter_test/flutter_test.dart';
import 'package:revio/features/cards/data/models/card_model.dart';
import 'package:revio/features/settings/backup/backup_codec.dart';
import 'package:revio/features/settings/backup/backup_data.dart';
import 'package:revio/features/settings/backup/backup_repository.dart';
import 'package:revio/features/settings/backup/backup_share_gateway.dart';
import 'package:revio/features/settings/ui/settings_screen.dart';
import 'package:revio/core/app_cubit/app_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'support/in_memory_backup_store.dart';
import 'support/test_app.dart';

class _FakeShareGateway implements BackupShareGateway {
  String? lastJson;
  String? lastSubject;
  bool result = true;

  @override
  Future<bool> shareBackup(String json, {required String subject}) async {
    lastJson = json;
    lastSubject = subject;
    return result;
  }
}

BackupData _emptyData() => const BackupData(
  cards: [],
  fsrsState: {},
  customCategories: [],
  deletedCoreCategories: [],
  quizHistory: [],
);

BackupData _sampleData() => BackupData(
  cards: [
    CardModel(
      id: 'card-1',
      category: 'Science',
      front: 'What is H2O?',
      back: 'Water',
      isFavorite: true,
      createdAt: DateTime.utc(2026, 1, 2),
    ),
  ],
  fsrsState: {},
  customCategories: ['Biology'],
  deletedCoreCategories: [],
  quizHistory: [],
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 80));
  }
}

void main() {
  testWidgets('shares a checksummed backup through the gateway', (
    tester,
  ) async {
    final store = InMemoryBackupStore(_sampleData());
    final gateway = _FakeShareGateway();
    final repository = BackupRepository(store: store);

    await pumpTestApp(
      tester,
      BlocProvider<AppCubit>.value(
        value: AppCubit(),
        child: SettingsScreen(
          backupRepository: repository,
          shareGateway: gateway,
        ),
      ),
      size: const Size(360, 800),
    );

    await tester.scrollUntilVisible(
      find.text('Share backup'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Share backup'));
    await _settle(tester);

    expect(gateway.lastJson, isNotNull);
    expect(gateway.lastJson, contains('"format": "revio.backup"'));
    expect(gateway.lastJson, contains('"checksum": "sha256:'));
    final decoded = const BackupCodec().decode(gateway.lastJson!);
    expect(decoded.cards, hasLength(1));
    expect(decoded.cards.first.front, 'What is H2O?');
  });

  testWidgets('restores a valid backup and reports the restore summary', (
    tester,
  ) async {
    final store = InMemoryBackupStore(_emptyData());
    final gateway = _FakeShareGateway();
    final repository = BackupRepository(store: store);
    final backup = const BackupCodec().encode(_sampleData());

    await pumpTestApp(
      tester,
      BlocProvider<AppCubit>.value(
        value: AppCubit(),
        child: SettingsScreen(
          backupRepository: repository,
          shareGateway: gateway,
        ),
      ),
      size: const Size(360, 800),
    );

    await tester.scrollUntilVisible(
      find.text('Import backup (JSON)'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Import backup (JSON)'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField), backup);
    await tester.tap(find.text('Import'));
    await _settle(tester);

    expect(store.data.cards.single.id, 'card-1');
    expect(store.data.customCategories, ['Biology']);
    expect(find.textContaining('Imported 1 cards'), findsOneWidget);
  });

  testWidgets(
    'shows a translated error and leaves data unchanged for corrupt JSON',
    (tester) async {
      final store = InMemoryBackupStore(_sampleData());
      final gateway = _FakeShareGateway();
      final repository = BackupRepository(store: store);
      final before = store.data;

      await pumpTestApp(
        tester,
        BlocProvider<AppCubit>.value(
          value: AppCubit(),
          child: SettingsScreen(
            backupRepository: repository,
            shareGateway: gateway,
          ),
        ),
        size: const Size(360, 800),
      );

      await tester.scrollUntilVisible(
        find.text('Import backup (JSON)'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Import backup (JSON)'));
      await _settle(tester);
      await tester.enterText(find.byType(TextField), '{not json');
      await tester.tap(find.text('Import'));
      await _settle(tester);

      expect(find.text('Could not read the backup text'), findsOneWidget);
      expect(store.data, same(before));
      expect(store.data.cards.single.id, 'card-1');
    },
  );
}
