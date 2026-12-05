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

  /// Throws [ArgumentError] if a scenario names a fitting the room lacks.
  TestReport run({
    required List<Fitting> fittings,
    required Wiring wiring,
    required List<Scenario> scenarios,
    SafetyRule safety = SafetyRule.warn,
    Set<Wire> broken = const {},
  }) {
    final ids = {for (final f in fittings) f.id};
    final cases = <CaseResult>[];
    for (final s in scenarios) {
      final unknown = s.expect.keys.where((id) => !ids.contains(id));
      if (unknown.isNotEmpty) {
        throw ArgumentError(
          'Scenario expects unknown fitting ${unknown.first}',
        );
      }
      final result = _simulator.simulate(
        fittings: fittings,
        wiring: wiring,
        switchStates: s.switches,
        broken: broken,
      );
      cases.add(
        CaseResult(
          scenario: s,
          result: result,
          wrongLoads: [
            for (final MapEntry(key: id, value: expected) in s.expect.entries)
              if (!expected.matches(result.loads[id] ?? LoadState.off)) id,
          ]..sort(),
          unsafe: safety == SafetyRule.fail && result.warnings.isNotEmpty,
        ),
      );
    }
    return TestReport(cases);
  }
}
