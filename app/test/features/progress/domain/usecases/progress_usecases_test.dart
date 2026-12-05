import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/features/progress/data/repositories/progress_repository_impl.dart';
import 'package:ohmly/features/progress/domain/usecases/export_progress.dart';
import 'package:ohmly/features/progress/domain/usecases/load_all_progress.dart';
import 'package:ohmly/features/progress/domain/usecases/record_level_result.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

/// A wiring with [n] placed wires.
Wiring _wiring(int n) =>
    Wiring(placed: [for (var i = 0; i < n; i++) Wire.parse('a.$i', 'b.$i')]);

void main() {
  late InMemoryProgressSource source;
  late ProgressRepositoryImpl repo;
  late FixedClock clock;

  setUp(() {
    source = InMemoryProgressSource();
    repo = ProgressRepositoryImpl(source, RecordingErrorReporter());
    clock = FixedClock(DateTime.utc(2026, 12, 5, 8));
  });

  group('RecordLevelResult', () {
    test('saves a passed test, stamped with the clock', () async {
      final saved = okValue(
        await RecordLevelResult(repo, clock)(
          levelId: 'c01_l02',
          bulbs: const Bulbs(solved: true, withinPar: true, noHints: true),
          wiring: _wiring(3),
        ),
      );
      expect(saved?.bulbs.count, 3);
      expect(saved?.updatedAt, clock.time);
      expect(saved?.bestWiring, _wiring(3).placed.toList());
      expect(saved?.bestWires, 3);
      expect(source.rows.keys, ['c01_l02']);
    });

    test('a failed test saves nothing', () async {
      final saved = okValue(
        await RecordLevelResult(repo, clock)(
          levelId: 'c01_l02',
          bulbs: Bulbs.none,
          wiring: _wiring(3),
        ),
      );
      expect(saved, isNull);
      expect(source.rows, isEmpty);
    });
  });

  test('LoadAllProgress returns what was recorded', () async {
    await RecordLevelResult(repo, clock)(
      levelId: 'c01_l01',
      bulbs: const Bulbs(solved: true, withinPar: false, noHints: true),
      wiring: _wiring(5),
    );
    final all = okValue(await LoadAllProgress(repo)());
    expect(all['c01_l01']?.bulbs.count, 2);
  });

  test('ExportProgress stamps the snapshot with the clock', () async {
    final snap = okValue(await ExportProgress(repo, clock)());
    expect(snap.updatedAt, clock.time);
    expect(snap.playerId, 'player-1');
  });
}
