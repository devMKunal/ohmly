import '../model/fitting.dart';
import '../model/terminal.dart';
import '../model/wire.dart';
import '../model/wiring.dart';
import 'union_find.dart';

/// Terminals merged into conductor components for one set of switch states.
///
/// Every wire and every closed internal link joins two terminals. Loads are
/// not conductors here; the simulator treats them as resistors between
/// components.
final class CircuitGraph {
  CircuitGraph._(this._index, this._componentOf, this.componentCount);

  /// Builds the graph.
  ///
  /// [switchStates] maps fitting id to state; missing fittings use state 0.
  /// [broken] wires are present but do not conduct (fault levels).
  factory CircuitGraph.build({
    required List<Fitting> fittings,
    required Wiring wiring,
    Map<String, int> switchStates = const {},
    Set<Wire> broken = const {},
  }) {
    final index = <TerminalRef, int>{};
    final byId = <String, Fitting>{};
    for (final f in fittings) {
      if (byId.containsKey(f.id)) {
        throw ArgumentError('Duplicate fitting id ${f.id}');
      }
      byId[f.id] = f;
      for (final t in f.terminalRefs) {
        index[t] = index.length;
      }
    }
    for (final id in switchStates.keys) {
      if (!byId.containsKey(id)) {
        throw ArgumentError('Switch state for unknown fitting $id');
      }
    }

    final uf = UnionFind(index.length);
    int at(TerminalRef t) =>
        index[t] ?? (throw ArgumentError('Wire to unknown terminal $t'));

    for (final f in fittings) {
      final state = switchStates[f.id] ?? 0;
      for (final (x, y) in f.kind.linksFor(state)) {
        uf.union(at(f.terminal(x)), at(f.terminal(y)));
      }
    }
    for (final w in wiring.all) {
      final a = at(w.a), b = at(w.b);
      if (!broken.contains(w)) uf.union(a, b);
    }

    // Number components 0..k-1 in terminal order, so ids are deterministic.
    final rootToComponent = <int, int>{};
    final componentOf = List<int>.filled(index.length, 0);
    for (var i = 0; i < index.length; i++) {
      componentOf[i] = rootToComponent.putIfAbsent(
        uf.find(i),
        () => rootToComponent.length,
      );
    }
    return CircuitGraph._(index, componentOf, rootToComponent.length);
  }

  final Map<TerminalRef, int> _index;
  final List<int> _componentOf;
  final int componentCount;

  /// The component id of [t]. Throws [ArgumentError] if [t] is unknown.
  int componentOf(TerminalRef t) {
    final i = _index[t];
    if (i == null) throw ArgumentError('Unknown terminal $t');
    return _componentOf[i];
  }

  bool connected(TerminalRef a, TerminalRef b) =>
      componentOf(a) == componentOf(b);

  /// All terminals in the same component as [t], sorted.
  List<TerminalRef> componentMembers(TerminalRef t) {
    final c = componentOf(t);
    return [
      for (final e in _index.entries)
        if (_componentOf[e.value] == c) e.key,
    ]..sort();
  }
}
