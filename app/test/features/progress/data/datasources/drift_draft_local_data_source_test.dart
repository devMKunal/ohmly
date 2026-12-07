import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/db/app_database.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/features/progress/data/datasources/drift_draft_local_data_source.dart';
import 'package:ohmly/features/progress/domain/entities/wiring_draft.dart';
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
    expect(await source.read('c01_l01'), WiringDraft.empty);
  });

  test(
    'keeps wires in the order they were placed, and the locked ones',
    () async {
      final draft = WiringDraft(placed: [w2, w1], locked: [w1]);
      await source.write('c01_l01', draft, at);
      expect(await source.read('c01_l01'), draft);
    },
  );

  test('an empty write deletes the draft', () async {
    await source.write('c01_l01', WiringDraft(placed: [w1]), at);
    await source.write('c01_l01', WiringDraft.empty, at);
    expect(await source.read('c01_l01'), WiringDraft.empty);
    expect(await db.select(db.levelDraftTable).get(), isEmpty);
  });

  test('a corrupt row becomes StorageException', () async {
    await db.customStatement(
      "INSERT INTO level_draft VALUES ('c01_l01', 'not json', '[]', 0)",
    );
    expect(() => source.read('c01_l01'), throwsA(isA<StorageException>()));
  });
}
