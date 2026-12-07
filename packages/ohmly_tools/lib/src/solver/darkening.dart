import 'package:ohmly_domain/ohmly_domain.dart';

/// How a lit load could go dark as more wires join conductors.
enum DarkWay {
  /// It cannot without tripping the MCB.
  never,

  /// Only by joining its two screws' conductors (shorting it).
  onlyByShort,

  /// Some other join might do it (a balanced bridge, a long series), or
  /// the network is too big to check.
  maybe,
}

/// Answers [DarkWay] for one load in a small resistor network, by trying
/// every way of joining its nodes (every set partition) with the same
/// [NodalSolver] and threshold as [CircuitSimulator]. Networks repeat a
/// lot during a search, so answers are cached by shape.
///
/// Nodes 0 and 1 are P and N. Rooms with more than [maxNodes] nodes or six
/// loads get [DarkWay.maybe], which is always safe. One [Darkening] serves
/// one room: the cache key leaves out resistances.
final class Darkening {
  Darkening({this.simulator = const CircuitSimulator(), this.maxNodes = 8});

  final CircuitSimulator simulator;
  final int maxNodes;
  final _cache = <int, DarkWay>{};

  /// [loads] as node pairs over nodes `0..nodeCount-1`, [target] the lit
  /// load in question.
  DarkWay of({
    required int nodeCount,
    required List<(int, int, double)> loads,
    required int target,
  }) {
    if (nodeCount > maxNodes || loads.length > 6) return DarkWay.maybe;
    // Resistances are the room's, fixed per load, so nodes and target
    // make the key: 4 bits each.
    var key = nodeCount * 16 + target;
    for (final (a, b, _) in loads) {
      key = (key * 16 + a) * 16 + b;
    }
    return _cache[key] ??= _search(nodeCount, loads, target);
  }

  DarkWay _search(int nodeCount, List<(int, int, double)> loads, int target) {
    final (ta, tb, _) = loads[target];
    final across = {ta, tb};
    if (across.containsAll(const {0, 1})) return DarkWay.never;
    // Restricted growth strings: block[i] <= 1 + max(block[0..i-1]).
    final block = List<int>.filled(nodeCount, 0);
    bool dark() {
      final p = block[0], n = block[1];
      if (p == n || block[ta] == block[tb]) return false;
      final blocks = block.reduce((a, b) => a > b ? a : b) + 1;
      final v = NodalSolver.solve(
        nodeCount: blocks,
        high: p,
        low: n,
        resistors: [
          for (final (a, b, r) in loads)
            (a: block[a], b: block[b], resistance: r),
        ],
      );
      final d = v[block[ta]] - v[block[tb]];
      return d * d <= simulator.onThreshold;
    }

    bool fill(int i, int top) {
      if (i == nodeCount) return dark();
      for (var b = 0; b <= top + 1; b++) {
        block[i] = b;
        if (fill(i + 1, b > top ? b : top)) return true;
      }
      return false;
    }

    return fill(1, 0) ? DarkWay.maybe : DarkWay.onlyByShort;
  }
}
