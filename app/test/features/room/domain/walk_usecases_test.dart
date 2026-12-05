import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/features/room/domain/usecases/build_replay.dart';
import 'package:ohmly/features/room/domain/usecases/find_short_path.dart';
import 'package:ohmly/features/room/domain/usecases/run_walk.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../helpers/fakes.dart';

void main() {
  const runWalk = RunWalk(WalkRunner());
  const findShort = FindShortPath(ShortPath());
  const buildReplay = BuildReplay(MomentTracer());

  group('RunWalk', () {
    test('null for a room without a walk', () async {
      expect(runWalk(await demoRoom()), isNull);
    });

    test('plays the walk with the room\'s rules', () {
      final report = runWalk(stairRoom())!;
      expect(report.passed, isTrue);
      expect(report.steps.map((s) => s.flipped), [
        null,
        's1',
        's2',
        's1',
        's2',
      ]);
      expect(runWalk(stairRoom(placed: stairsOneTraveller))!.firstFailure, 3);
    });
  });

  group('FindShortPath', () {
    test('empty without a short, the wires of the short with one', () {
      final room = stairRoom(placed: stairsShort);
      expect(findShort(room, const {'s1': 0, 's2': 0}), isEmpty);
      expect(findShort(room, const {'s1': 1, 's2': 0}), [
        Wire.parse('db.P', 's1.C'),
        Wire.parse('db.N', 's1.L2'),
      ]);
    });
  });

  group('BuildReplay', () {
    test('a walk step: the room before and after, the walker\'s stop', () {
      final room = stairRoom(placed: stairsOneTraveller);
      final walk = runWalk(room)!;
      final r = buildReplay(room, index: 3, walk: walk)!;
      expect(r.flipped, 's1');
      expect(r.before!.switches, {'s1': 1, 's2': 1});
      expect(r.after.switches, {'s1': 0, 's2': 1});
      expect(r.stop, room.walk!.path[3]);
      expect(r.wrongLoads, ['lamp1']);
      expect(r.expect, {'lamp1': ExpectedLoad.on});
    });

    test('the start has no before and stands at the door', () {
      final room = stairRoom();
      final r = buildReplay(room, index: 0, walk: runWalk(room))!;
      expect(r.before, isNull);
      expect(r.flipped, isNull);
      expect(r.stop, room.walk!.path.first);
    });

    test('a case on a level without a walk: positions from the case', () async {
      final room = (await demoRoom()).copyWith(wiring: Wiring());
      final report = const ScenarioRunner().run(
        fittings: room.fittings,
        wiring: room.wiring,
        scenarios: room.scenarios,
      );
      final r = buildReplay(room, index: 1, report: report)!;
      expect(r.after.switches, {'s1': 1});
      expect(r.after.result.isOn('lamp1'), isFalse);
      expect(r.stop, isNull);
      expect(r.wrongLoads, ['lamp1']);
    });

    test('a short shows its path in the replay', () {
      final room = stairRoom(placed: stairsShort);
      final r = buildReplay(room, index: 1, walk: runWalk(room))!;
      expect(r.after.result.mcbTripped, isTrue);
      expect(r.after.short, hasLength(2));
      expect(r.after.live, isEmpty);
    });

    test('rows that are not there give null', () {
      final room = stairRoom();
      expect(buildReplay(room, index: 9, walk: runWalk(room)), isNull);
      expect(buildReplay(room, index: -1, walk: runWalk(room)), isNull);
      expect(buildReplay(room, index: 0), isNull);
    });
  });
}
