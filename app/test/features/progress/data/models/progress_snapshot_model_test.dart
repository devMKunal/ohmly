import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/features/progress/data/models/progress_snapshot_model.dart';
import 'package:ohmly/features/progress/domain/entities/level_progress.dart';
import 'package:ohmly/features/progress/domain/entities/progress_snapshot.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  final snapshot = ProgressSnapshot(
    playerId: 'p1',
    updatedAt: DateTime.utc(2026, 12, 5, 10),
    levels: {
      'c01_l01': LevelProgress(
        levelId: 'c01_l01',
        bulbs: const Bulbs(solved: true, withinPar: true, noHints: false),
        bestWires: 2,
        updatedAt: DateTime.utc(2026, 12, 5, 9),
        bestWiring: [Wire.parse('db.P', 's1.C'), Wire.parse('s1.L1', 'l.L')],
      ),
    },
  );

  test('round-trips through versioned JSON', () {
    final json = ProgressSnapshotModel.fromEntity(snapshot).toJson();
    expect(json['schemaVersion'], ProgressSnapshotModel.currentVersion);
    expect(ProgressSnapshotModel.fromJson(json).toEntity(), snapshot);
  });

  test('rejects an unknown schema version', () {
    final json = ProgressSnapshotModel.fromEntity(snapshot).toJson()
      ..['schemaVersion'] = 99;
    expect(
      () => ProgressSnapshotModel.fromJson(json),
      throwsA(isA<ContentException>()),
    );
  });

  test('rejects a malformed level', () {
    final json = ProgressSnapshotModel.fromEntity(snapshot).toJson()
      ..['levels'] = [
        {'levelId': 'x'},
      ];
    expect(
      () => ProgressSnapshotModel.fromJson(json),
      throwsA(isA<ContentException>()),
    );
  });
}
