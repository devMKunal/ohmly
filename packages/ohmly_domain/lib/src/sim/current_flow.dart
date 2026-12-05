import '../graph/circuit_graph.dart';
import '../model/fitting.dart';
import '../model/terminal.dart';
import '../model/wire.dart';
import '../model/wiring.dart';
import 'nodal_solver.dart';

/// Which wires carry current, and which way, for one set of switch
/// positions. Used to make lit wires glow; it decides no pass or fail.
///
/// Every screw is a node. Wires and closed switch contacts are tiny
/// resistors, loads are their own resistance, P is held at 1 and N at 0.
/// Kirchhoff's current law then splits the current over parallel paths
/// the way a real circuit does, so a wire that only touches a live net
/// but leads nowhere (a dead end) does not glow.
final class CurrentFlow {
  const CurrentFlow({this.conductorResistance = 1e-4, this.minShare = 0.01});

  /// Resistance of a wire or closed contact, relative to a lamp (1.0).
  final double conductorResistance;

  /// A wire glows when it carries at least this share of the current one
  /// lamp draws on full supply.
  final double minShare;

  /// Wires carrying current, each mapped to the end the current enters
  /// from (the phase side). Empty when the MCB trips: a short opens the
  /// supply, so nothing flows.
  Map<Wire, TerminalRef> live({
    required List<Fitting> fittings,
    required Wiring wiring,
    Map<String, int> switchStates = const {},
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
    );
    if (graph.connected(db.terminal('P'), db.terminal('N'))) return const {};

    final index = <TerminalRef, int>{};
    for (final f in fittings) {
      for (final t in f.terminalRefs) {
        index[t] = index.length;
      }
    }
    final resistors = <Resistor>[];
    final loadResistances = <double>[];
    for (final f in fittings) {
      for (final (x, y) in f.kind.linksFor(switchStates[f.id] ?? 0)) {
        resistors.add((
          a: index[f.terminal(x)]!,
          b: index[f.terminal(y)]!,
          resistance: conductorResistance,
        ));
      }
      if (f.kind.load case final load?) {
        loadResistances.add(load.resistance);
        resistors.add((
          a: index[f.terminal(load.a)]!,
          b: index[f.terminal(load.b)]!,
          resistance: load.resistance,
        ));
      }
    }
    final wires = wiring.all.toList();
    for (final w in wires) {
      resistors.add((
        a: index[w.a]!,
        b: index[w.b]!,
        resistance: conductorResistance,
      ));
    }
    if (loadResistances.isEmpty) return const {};

    final v = NodalSolver.solve(
      nodeCount: index.length,
      high: index[db.terminal('P')]!,
      low: index[db.terminal('N')]!,
      resistors: resistors,
    );
    final largest = loadResistances.reduce((a, b) => a > b ? a : b);
    final threshold = minShare / largest;
    return {
      for (final w in wires)
        if (_current(v, index[w.a]!, index[w.b]!) case final i
            when i.abs() >= threshold)
          w: i > 0 ? w.a : w.b,
    };
  }

  double _current(List<double> v, int a, int b) =>
      (v[a] - v[b]) / conductorResistance;
}
