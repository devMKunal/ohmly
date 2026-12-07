import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/db/app_database.dart';
import 'package:ohmly/core/id/id_generator.dart';
import 'package:ohmly/features/progress/data/datasources/drift_draft_local_data_source.dart';
import 'package:ohmly/features/hints/data/datasources/drift_hint_wallet_local_data_source.dart';
import 'package:ohmly/features/hints/data/models/hint_wallet_model.dart';
import 'package:ohmly/features/progress/data/datasources/drift_progress_local_data_source.dart';
import 'package:ohmly/features/progress/domain/entities/wiring_draft.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  test('a schema 1 database (v12 build) upgrades and keeps its rows', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(
            'CREATE TABLE level_progress (level_id TEXT NOT NULL, '
            'solved INTEGER NOT NULL, within_par INTEGER NOT NULL, '
            'no_hints INTEGER NOT NULL, best_wires INTEGER NOT NULL, '
            'updated_at INTEGER NOT NULL, PRIMARY KEY (level_id))',
          )
          ..execute(
            'CREATE TABLE meta (key TEXT NOT NULL, value TEXT NOT NULL, '
            'PRIMARY KEY (key))',
          )
          ..execute(
            "INSERT INTO level_progress VALUES ('c01_l01', 1, 1, 1, 2, "
            '1764936000)',
          )
          ..execute('PRAGMA user_version = 1'),
      ),
    );
    addTearDown(db.close);

    final progress = DriftProgressLocalDataSource(db, UuidV4Generator());
    final old = await progress.read('c01_l01');
    expect(old?.bestWires, 2);
    expect(old?.bestWiring, isEmpty);

    final drafts = DriftDraftLocalDataSource(db);
    final wire = Wire.parse('db.P', 's1.C');
    final draft = WiringDraft(placed: [wire], locked: [wire]);
    await drafts.write('c01_l01', draft, DateTime.utc(2026, 12, 5));
    expect(await drafts.read('c01_l01'), draft);
    await _expectWalletWorks(db);
  });

  test(
    'a schema 2 database (v13 build) upgrades and keeps its draft',
    () async {
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (raw) => raw
            ..execute(
              'CREATE TABLE level_progress (level_id TEXT NOT NULL, '
              'solved INTEGER NOT NULL, within_par INTEGER NOT NULL, '
              'no_hints INTEGER NOT NULL, best_wires INTEGER NOT NULL, '
              'updated_at INTEGER NOT NULL, '
              "best_wiring TEXT NOT NULL DEFAULT '[]', PRIMARY KEY (level_id))",
            )
            ..execute(
              'CREATE TABLE meta (key TEXT NOT NULL, value TEXT NOT NULL, '
              'PRIMARY KEY (key))',
            )
            ..execute(
              'CREATE TABLE level_draft (level_id TEXT NOT NULL, '
              'wires TEXT NOT NULL, updated_at INTEGER NOT NULL, '
              'PRIMARY KEY (level_id))',
            )
            ..execute(
              "INSERT INTO level_draft VALUES ('c06_l04', "
              "'[[\"db.P\",\"s1.C\"]]', 1764936000)",
            )
            ..execute('PRAGMA user_version = 2'),
        ),
      );
      addTearDown(db.close);

      final drafts = DriftDraftLocalDataSource(db);
      expect(
        await drafts.read('c06_l04'),
        WiringDraft(placed: [Wire.parse('db.P', 's1.C')]),
      );
      await _expectWalletWorks(db);
    },
  );
}

/// The schema 3 hint wallet table is there and keeps its one row.
Future<void> _expectWalletWorks(AppDatabase db) async {
  final wallet = DriftHintWalletLocalDataSource(db);
  expect(await wallet.read(), isNull);
  const model = HintWalletModel(
    freeTokens: 2,
    bonusTokens: 1,
    refillDay: 20000,
    streakDays: 3,
    lastPlayedDay: 20000,
  );
  await wallet.write(model);
  await wallet.write(model);
  expect((await wallet.read())?.toEntity(), model.toEntity());
  expect(await db.select(db.hintWalletTable).get(), hasLength(1));
}
