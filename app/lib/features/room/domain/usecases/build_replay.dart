import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/case_replay.dart';
import '../entities/room.dart';

/// The slow replay of one Walk · Test row: a walk step when the level has
/// a walk, otherwise a case of [TestReport]. Null for a row that is not
/// there.
class BuildReplay {
  const BuildReplay(this._tracer);

  final MomentTracer _tracer;

  CaseReplay? call(
    Room room, {
    required int index,
    WalkReport? walk,
    TestReport? report,
  }) {
    if (index < 0) return null;
    if (walk != null) {
      if (index >= walk.steps.length) return null;
      final step = walk.steps[index];
      return CaseReplay(
        index: index,
        after: step.moment,
        before: index == 0 ? null : walk.steps[index - 1].moment,
        stop: walk.walk.path[step.pathIndex],
        flipped: step.flipped,
        expect: step.expect,
        wrongLoads: step.wrongLoads,
        unsafe: step.unsafe,
      );
    }
    if (report == null || index >= report.cases.length) return null;
    final c = report.cases[index];
    return CaseReplay(
      index: index,
      after: _tracer.trace(
        fittings: room.fittings,
        wiring: room.wiring,
        switches: {
          for (final s in room.switches) s.id: c.scenario.switches[s.id] ?? 0,
        },
      ),
      expect: c.scenario.expect,
      wrongLoads: c.wrongLoads,
      unsafe: c.unsafe,
    );
  }
}
