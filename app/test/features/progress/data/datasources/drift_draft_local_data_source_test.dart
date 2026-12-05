import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/db/app_database.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/features/progress/data/datasources/drift_draft_local_data_source.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  late AppDatabase db;
  late DriftDraftLocalDataSource source;
  final at = DateTime.utc(2026, 12, 5, 12);
  final w1 = Wire.parse('db.P', 's1.C');
  final w2 = Wire.parse('s1.L1', 'lamp1.L');

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    source = DriftDraftLocalDataSource(db);
  });

  tearDown(() => db.close());

  test('no draft reads as empty', () async {
    expect(await source.read('c01_l01'), isEmpty);
  });

  test('keeps wires in the order they were placed', () async {
    await source.write('c01_l01', [w2, w1], at);
    expect(await source.read('c01_l01'), [w2, w1]);
  });

  test('an empty write deletes the draft', () async {
    await source.write('c01_l01', [w1], at);
    await source.write('c01_l01', const [], at);
    expect(await source.read('c01_l01'), isEmpty);
    expect(await db.select(db.levelDraftTable).get(), isEmpty);
  });

  test('a corrupt row becomes StorageException', () async {
    await db.customStatement(
      "INSERT INTO level_draft VALUES ('c01_l01', 'not json', 0)",
    );
    expect(() => source.read('c01_l01'), throwsA(isA<StorageException>()));
  });
}
