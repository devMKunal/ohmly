import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

/// The first par solver (v20): plain breadth-first search over every screw
/// grouping, one join per step, no pruning. Slow, but obviously right, so
/// tests use it as the reference for [ParSolver] on small rooms.
final class ExhaustiveParSolver {
  const ExhaustiveParSolver([this._walkTest = const LevelWalkTest()]);

  final LevelWalkTest _walkTest;

  /// The par, or null when nothing up to [maxWires] wires passes.
  int? par(Level level, {int maxWires = 10}) {
    final screws = [for (final f in level.fittings) ...f.terminalRefs]..sort();
    final index = {for (var i = 0; i < screws.length; i++) screws[i]: i};
    final start = UnionFind(screws.length);
    for (final w in level.given.given) {
      start.union(index[w.a]!, index[w.b]!);
    }
    if (_walkTest.passes(level, level.given)) return 0;
    var frontier = <(List<List<int>>, List<Wire>)>[
      (_groups(start, screws.length), const []),
    ];
    final seen = {_key(frontier.single.$1)};
    for (var placed = 1; placed <= maxWires; placed++) {
      final next = <(List<List<int>>, List<Wire>)>[];
      for (final (groups, wires) in frontier) {
        for (var i = 0; i < groups.length; i++) {
          for (var j = i + 1; j < groups.length; j++) {
            final merged = [
              for (var k = 0; k < groups.length; k++)
                if (k != i && k != j) groups[k],
              ([...groups[i], ...groups[j]]..sort()),
            ]..sort((a, b) => a.first.compareTo(b.first));
            if (!seen.add(_key(merged))) continue;
            final more = [
              ...wires,
              Wire(screws[groups[i].first], screws[groups[j].first]),
            ];
            final wiring = Wiring(given: level.given.given, placed: more);
            if (_walkTest.passes(level, wiring)) return placed;
            next.add((merged, more));
          }
        }
      }
      if (next.isEmpty) return null;
      frontier = next;
    }
    return null;
  }

  static List<List<int>> _groups(UnionFind uf, int n) {
    final byRoot = <int, List<int>>{};
    for (var i = 0; i < n; i++) {
      (byRoot[uf.find(i)] ??= []).add(i);
    }
    return byRoot.values.toList()..sort((a, b) => a.first.compareTo(b.first));
  }

  static String _key(List<List<int>> groups) =>
      groups.map((g) => g.join(',')).join('|');
}
