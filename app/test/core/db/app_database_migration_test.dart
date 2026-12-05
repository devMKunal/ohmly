import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/db/app_database.dart';
import 'package:ohmly/core/id/id_generator.dart';
import 'package:ohmly/features/progress/data/datasources/drift_draft_local_data_source.dart';
import 'package:ohmly/features/progress/data/datasources/drift_progress_local_data_source.dart';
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
    await drafts.write('c01_l01', [wire], DateTime.utc(2026, 12, 5));
    expect(await drafts.read('c01_l01'), [wire]);
  });
}
