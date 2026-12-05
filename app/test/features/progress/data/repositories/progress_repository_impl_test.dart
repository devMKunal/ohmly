import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/progress/data/datasources/progress_local_data_source.dart';
import 'package:ohmly/features/progress/data/models/level_progress_model.dart';
import 'package:ohmly/features/progress/data/repositories/progress_repository_impl.dart';
import 'package:ohmly/features/progress/domain/entities/level_progress.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

class _BrokenSource extends InMemoryProgressSource {
  @override
  Future<List<LevelProgressModel>> readAll() async =>
      throw const StorageException('disk full');
}

void main() {
  late InMemoryProgressSource source;
  late RecordingErrorReporter reporter;
  late ProgressRepositoryImpl repo;

  LevelProgress run({bool par = false, int wires = 4, int day = 1}) =>
      LevelProgress(
        levelId: 'c01_l01',
        bulbs: Bulbs(solved: true, withinPar: par, noHints: true),
        bestWires: wires,
        updatedAt: DateTime.utc(2026, 12, day),
      );

  setUp(() {
    source = InMemoryProgressSource();
    reporter = RecordingErrorReporter();
    repo = ProgressRepositoryImpl(source, reporter);
  });

  test('the first save stores the run as it is', () async {
    expect(okValue(await repo.save(run())), run());
    expect(source.rows['c01_l01']?.bestWires, 4);
  });

  test('later saves merge with the stored best', () async {
    await repo.save(run(par: true, wires: 2));
    final best = okValue(await repo.save(run(wires: 7, day: 3)));
    expect(best.bulbs.withinPar, isTrue);
    expect(best.bestWires, 2);
    expect(best.updatedAt, DateTime.utc(2026, 12, 3));
  });

  test('loadAll is keyed by level id', () async {
    await repo.save(run());
    expect(okValue(await repo.loadAll()).keys, ['c01_l01']);
  });

  test('snapshot carries the player id and the time asked for', () async {
    await repo.save(run());
    final at = DateTime.utc(2026, 12, 9);
    final snap = okValue(await repo.snapshot(at: at));
    expect(snap.playerId, 'player-1');
    expect(snap.updatedAt, at);
    expect(snap.levels, hasLength(1));
  });

  test('a storage error becomes a StorageFailure, not a crash', () async {
    final broken = ProgressRepositoryImpl(_BrokenSource(), reporter);
    final result = await broken.loadAll();
    expect(result, isA<Err<Map<String, LevelProgress>>>());
    result.when(
      ok: (_) => fail('expected Err'),
      err: (f) => expect(f, isA<StorageFailure>()),
    );
    expect(reporter.errors, isEmpty);
  });

  test('the source contract is honoured by the fake', () {
    expect(source, isA<ProgressLocalDataSource>());
  });
}
