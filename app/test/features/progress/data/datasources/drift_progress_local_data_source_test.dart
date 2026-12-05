import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/db/app_database.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/features/progress/data/datasources/drift_progress_local_data_source.dart';
import 'package:ohmly/features/progress/data/models/level_progress_model.dart';

import '../../../../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late DriftProgressLocalDataSource source;

  // Drift stores times to the second, so tests use whole seconds.
  LevelProgressModel row(String id, {int wires = 3}) => LevelProgressModel(
    levelId: id,
    solved: true,
    withinPar: wires <= 3,
    noHints: true,
    bestWires: wires,
    updatedAt: DateTime.utc(2026, 12, 5, 12),
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    source = DriftProgressLocalDataSource(db, CountingIdGenerator());
  });

  tearDown(() => db.close());

  test('a fresh install has no progress', () async {
    expect(await source.readAll(), isEmpty);
    expect(await source.read('c01_l01'), isNull);
  });

  test('write then read; a second write replaces the row', () async {
    await source.write(row('c01_l01', wires: 5));
    await source.write(row('c01_l01', wires: 2));
    await source.write(row('c01_l02'));

    final l1 = await source.read('c01_l01');
    expect(l1?.bestWires, 2);
    expect(l1?.withinPar, isTrue);
    expect(
      l1?.updatedAt.isAtSameMomentAs(DateTime.utc(2026, 12, 5, 12)),
      isTrue,
    );
    expect(await source.readAll(), hasLength(2));
  });

  test('the player id is made once and then kept', () async {
    expect(await source.playerId(), 'id-1');
    expect(await source.playerId(), 'id-1');
  });

  test('a database error becomes StorageException', () async {
    await db.customStatement('DROP TABLE level_progress');
    expect(source.readAll, throwsA(isA<StorageException>()));
  });
}
