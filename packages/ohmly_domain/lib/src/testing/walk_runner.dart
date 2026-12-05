import '../model/fitting.dart';
import '../model/scenario.dart';
import '../model/wiring.dart';
import '../sim/sim_result.dart';
import '../walk/walk.dart';
import 'room_moment.dart';

/// One step of a walk: the room as the walker finds it (step 0, at the
/// door) or right after they flip [flipped].
final class WalkStep {
  WalkStep({
    required this.index,
    required this.pathIndex,
    required this.flipped,
    required this.moment,
    required Map<String, ExpectedLoad> expect,
    required List<String> wrongLoads,
    required this.unsafe,
  }) : expect = Map.unmodifiable(expect),
       wrongLoads = List.unmodifiable(wrongLoads);

  /// 0 is the start; step k is the k-th flip.
  final int index;

  /// Where on the walk's path this happens.
  final int pathIndex;

  /// The switch just flipped; null at the start.
  final String? flipped;
  final RoomMoment moment;

  /// What each load must do now.
  final Map<String, ExpectedLoad> expect;

  /// Loads not doing what [expect] says, sorted.
  final List<String> wrongLoads;

  /// A switch on the neutral on a level whose rule is [SafetyRule.fail].
  final bool unsafe;

  bool get mcbTripped => moment.result.mcbTripped;
  bool get passed => wrongLoads.isEmpty && !unsafe && !mcbTripped;

  @override
  String toString() => 'WalkStep($index, $flipped, passed: $passed)';
}

/// A whole walk, every step judged. The walker stops at [firstFailure].
final class WalkReport {
  WalkReport(this.walk, List<WalkStep> steps)
    : steps = List.unmodifiable(steps);

  final Walk walk;
  final List<WalkStep> steps;

  bool get passed => steps.every((s) => s.passed);

  /// The step where the walker stops and shrugs, or null if all pass.
  int? get firstFailure {
    final i = steps.indexWhere((s) => !s.passed);
    return i < 0 ? null : i;
  }
}

/// Plays a level's walk on a wiring: starting with every switch at 0, the
/// walker flips the walk's switches in order and each step is judged by
/// the level's own rules.
///
/// - A [Scenario] whose positions match the step sets what loads must do.
/// - A [ToggleCheck]: each flip of one of its switches must change its
///   load; at the start either state is fine (IS 732 two-way switching,
///   as in [ScenarioRunner]).
/// - A short trips the MCB and fails the step (IS/IEC 60898-1).
/// - A switch on the neutral fails it on [SafetyRule.fail] levels.
///
/// See docs/wiring-standards.md.
final class WalkRunner {
  const WalkRunner([this._tracer = const MomentTracer()]);

  final MomentTracer _tracer;

  /// Throws [ArgumentError] if the walk flips a fitting that is not a
  /// switch in the room.
  WalkReport run({
    required List<Fitting> fittings,
    required Wiring wiring,
    required Walk walk,
    List<Scenario> scenarios = const [],
    List<ToggleCheck> toggles = const [],
    SafetyRule safety = SafetyRule.warn,
  }) {
    final byId = {for (final f in fittings) f.id: f};
    for (final id in walk.steps) {
      if (byId[id]?.kind.isSwitch != true) {
        throw ArgumentError('Walk flips $id, which is not a switch');
      }
    }

    var positions = {
      for (final f in fittings)
        if (f.kind.isSwitch) f.id: 0,
    };
    final expectOn = <ToggleCheck, bool>{};
    final steps = <WalkStep>[];

    void judge(int pathIndex, String? flipped) {
      final moment = _tracer.trace(
        fittings: fittings,
        wiring: wiring,
        switches: positions,
      );
      final result = moment.result;
      final expect = <String, ExpectedLoad>{
        for (final s in scenarios)
          if (_matches(s, positions)) ...s.expect,
      };
      for (final t in toggles) {
        final on = switch (flipped) {
          null => result.isOn(t.load),
          final id when t.switches.contains(id) => !expectOn[t]!,
          _ => expectOn[t]!,
        };
        expectOn[t] = on;
        expect[t.load] = on ? ExpectedLoad.on : ExpectedLoad.off;
      }
      steps.add(
        WalkStep(
          index: steps.length,
          pathIndex: pathIndex,
          flipped: flipped,
          moment: moment,
          expect: expect,
          wrongLoads: [
            for (final MapEntry(key: id, value: e) in expect.entries)
              if (!e.matches(result.loads[id] ?? LoadState.off)) id,
          ]..sort(),
          unsafe:
              safety == SafetyRule.fail &&
              result.warnings.whereType<SwitchOnNeutral>().isNotEmpty,
        ),
      );
    }

    judge(0, null);
    for (var i = 0; i < walk.path.length; i++) {
      final id = walk.path[i].flip;
      if (id == null) continue;
      positions = {...positions, id: byId[id]!.kind.nextState(positions[id]!)};
      judge(i, id);
    }
    return WalkReport(walk, steps);
  }

  /// Every switch the scenario names is where it says; unnamed switches
  /// are at 0, as in [ScenarioRunner].
  static bool _matches(Scenario s, Map<String, int> positions) =>
      positions.entries.every((e) => (s.switches[e.key] ?? 0) == e.value);
}
