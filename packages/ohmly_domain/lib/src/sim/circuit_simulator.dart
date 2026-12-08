import '../graph/circuit_graph.dart';
import '../model/fitting.dart';
import '../model/wire.dart';
import '../model/wiring.dart';
import 'nodal_solver.dart';
import 'sim_result.dart';

/// Turns a wired room plus switch positions into what the student sees.
///
/// 1. Merge conductors into components ([CircuitGraph]).
/// 2. P and N in one component: MCB trips.
/// 3. Otherwise solve node voltages with loads as resistors, P = 1, N = 0.
/// 4. Brightness = V squared: off, dim or bright.
/// 5. Safety: a load that is off with a terminal still on phase (a
///    switch on the neutral, or an open neutral in a room with no switch).
final class CircuitSimulator {
  const CircuitSimulator({
    this.onThreshold = 0.01,
    this.brightThreshold = 0.64,
  });

  /// V squared above this is on (dim or bright).
  final double onThreshold;

  /// V squared at or above this is bright. Two equal lamps in series get
  /// 0.5 V each (0.25), which is dim, as in a real room.
  final double brightThreshold;

  SimResult simulate({
    required List<Fitting> fittings,
    required Wiring wiring,
    Map<String, int> switchStates = const {},
    Set<Wire> broken = const {},
  }) {
    final supplies = fittings.where((f) => f.kind.isSupply).toList();
    if (supplies.length != 1) {
      throw ArgumentError(
        'A room needs exactly one DB, got ${supplies.length}',
      );
    }
    final db = supplies.single;
    final graph = CircuitGraph.build(
      fittings: fittings,
      wiring: wiring,
      switchStates: switchStates,
      broken: broken,
    );
    final p = graph.componentOf(db.terminal('P'));
    final n = graph.componentOf(db.terminal('N'));
    final loadFittings = fittings.where((f) => f.kind.load != null).toList();
    final hasSwitch = fittings.any((f) => f.kind.isSwitch);

    if (p == n) {
      return SimResult(
        mcbTripped: true,
        loads: {for (final f in loadFittings) f.id: LoadState.off},
        voltages: {for (final f in loadFittings) f.id: 0.0},
        warnings: const [],
      );
    }

    (int, int) ends(Fitting f) {
      final load = f.kind.load!;
      return (
        graph.componentOf(f.terminal(load.a)),
        graph.componentOf(f.terminal(load.b)),
      );
    }

    final v = NodalSolver.solve(
      nodeCount: graph.componentCount,
      high: p,
      low: n,
      resistors: [
        for (final f in loadFittings)
          if (ends(f) case (final a, final b))
            (a: a, b: b, resistance: f.kind.load!.resistance),
      ],
    );

    final loads = <String, LoadState>{};
    final voltages = <String, double>{};
    final warnings = <SafetyWarning>[];
    for (final f in loadFittings) {
      final (a, b) = ends(f);
      final across = (v[a] - v[b]).abs();
      final power = across * across;
      final state = power <= onThreshold
          ? LoadState.off
          : power >= brightThreshold
          ? LoadState.bright
          : LoadState.dim;
      loads[f.id] = state;
      voltages[f.id] = across;
      if (state == LoadState.off && (a == p || b == p)) {
        warnings.add(
          hasSwitch ? SwitchOnNeutral(f.id) : LiveHolderOpenCircuit(f.id),
        );
      }
      if (a == n && b != n) {
        warnings.add(LampPolaritySwapped(f.id));
      }
    }

    return SimResult(
      mcbTripped: false,
      loads: loads,
      voltages: voltages,
      warnings: warnings,
    );
  }
}
