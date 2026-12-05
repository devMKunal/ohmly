import '../model/fitting.dart';
import '../model/scenario.dart';
import '../model/wire.dart';
import '../model/wiring.dart';
import '../sim/circuit_simulator.dart';
import '../sim/sim_result.dart';
import 'test_report.dart';

/// Runs every scenario of a level through the simulator (Walk · Test).
final class ScenarioRunner {
  const ScenarioRunner([this._simulator = const CircuitSimulator()]);

  final CircuitSimulator _simulator;

  /// Runs the fixed [scenarios] first, then each of [toggles] as one case
  /// per switch position.
  ///
  /// Throws [ArgumentError] if a case names a fitting the room lacks, or a
  /// toggle names a fitting that is not a two-position switch.
  TestReport run({
    required List<Fitting> fittings,
    required Wiring wiring,
    List<Scenario> scenarios = const [],
    List<ToggleCheck> toggles = const [],
    SafetyRule safety = SafetyRule.warn,
    Set<Wire> broken = const {},
  }) {
    final byId = {for (final f in fittings) f.id: f};
    final ids = byId.keys.toSet();
    final cases = <CaseResult>[];

    SimResult simulate(Map<String, int> switches) => _simulator.simulate(
      fittings: fittings,
      wiring: wiring,
      switchStates: switches,
      broken: broken,
    );

    CaseResult judge(Scenario s, SimResult result) => CaseResult(
      scenario: s,
      result: result,
      wrongLoads: [
        for (final MapEntry(key: id, value: expected) in s.expect.entries)
          if (!expected.matches(result.loads[id] ?? LoadState.off)) id,
      ]..sort(),
      // Only a switch on the neutral is a rule breach. Swapped lamp L/N is
      // a warning only: B22 bayonet holders have no polarity, so it works
      // and is allowed (BS 7671 643.6 checks polarity for Edison screw
      // holders only).
      unsafe:
          safety == SafetyRule.fail &&
          result.warnings.whereType<SwitchOnNeutral>().isNotEmpty,
    );

    for (final s in scenarios) {
      final unknown = s.expect.keys.where((id) => !ids.contains(id));
      if (unknown.isNotEmpty) {
        throw ArgumentError(
          'Scenario expects unknown fitting ${unknown.first}',
        );
      }
      cases.add(judge(s, simulate(s.switches)));
    }

    for (final t in toggles) {
      _checkToggle(t, byId);
      bool? wasOn;
      for (final positions in _grayWalk(t.switches)) {
        final result = simulate(positions);
        final isOn = (result.loads[t.load] ?? LoadState.off) != LoadState.off;
        // The first position may be either on or off; after that each
        // flip must change the lamp.
        final expectOn = wasOn == null ? isOn : !wasOn;
        cases.add(
          judge(
            Scenario(
              switches: positions,
              expect: {t.load: expectOn ? ExpectedLoad.on : ExpectedLoad.off},
            ),
            result,
          ),
        );
        wasOn = expectOn;
      }
    }
    return TestReport(cases);
  }

  static void _checkToggle(ToggleCheck t, Map<String, Fitting> byId) {
    if (!byId.containsKey(t.load)) {
      throw ArgumentError('Toggle names unknown load ${t.load}');
    }
    for (final id in t.switches) {
      final f = byId[id];
      if (f == null || !f.kind.isSwitch || f.kind.stateCount != 2) {
        throw ArgumentError('Toggle needs two-position switches, got $id');
      }
    }
  }

  /// Every position of [ids], each one flip away from the last.
  static Iterable<Map<String, int>> _grayWalk(List<String> ids) sync* {
    for (var i = 0; i < 1 << ids.length; i++) {
      final gray = i ^ (i >> 1);
      yield {
        for (var bit = 0; bit < ids.length; bit++) ids[bit]: (gray >> bit) & 1,
      };
    }
  }
}
