import 'package:ohmly_domain/ohmly_domain.dart';

import 'walk_test.dart';

/// What the solver found.
sealed class SolveResult {
  const SolveResult();
}

/// The fewest wires that pass every test, and one wiring that does it.
final class Solved extends SolveResult {
  const Solved(this.par, this.wiring);

  final int par;

  /// The given wires plus [par] placed ones.
  final Wiring wiring;
}

/// No wiring with up to [searchedUpTo] placed wires passes.
final class Unsolvable extends SolveResult {
  const Unsolvable(this.searchedUpTo);

  final int searchedUpTo;
}

/// Finds a level's par: the fewest wires a player must place so that every
/// Walk · Test case passes.
///
/// Wires are ideal, so only which screws end up joined matters. The solver
/// searches those groupings, starting from the given wires and adding one
/// join (one wire) per step, breadth first. The first step with a passing
/// grouping is the par. Groupings are deduplicated, so each is tested once.
final class ParSolver {
  const ParSolver([this._walkTest = const LevelWalkTest()]);

  final LevelWalkTest _walkTest;

  SolveResult solve(Level level, {int maxWires = 10}) {
    final screws = [for (final f in level.fittings) ...f.terminalRefs]..sort();
    final index = {for (var i = 0; i < screws.length; i++) screws[i]: i};

    // Start: one group per screw, merged along the given wires.
    final start = UnionFind(screws.length);
    for (final w in level.given.given) {
      start.union(index[w.a]!, index[w.b]!);
    }
    var frontier = <_State>[_State(_groups(start, screws.length), const [])];
    final seen = {frontier.single.key};

    if (_walkTest.passes(level, level.given)) return Solved(0, level.given);

    for (var placed = 1; placed <= maxWires; placed++) {
      final next = <_State>[];
      for (final state in frontier) {
        final groups = state.groups;
        for (var i = 0; i < groups.length; i++) {
          for (var j = i + 1; j < groups.length; j++) {
            final merged = [
              for (var k = 0; k < groups.length; k++)
                if (k != i && k != j) groups[k],
              ([...groups[i], ...groups[j]]..sort()),
            ]..sort(_byFirst);
            final key = _key(merged);
            if (!seen.add(key)) continue;
            final wire = Wire(screws[groups[i].first], screws[groups[j].first]);
            final wires = [...state.wires, wire];
            final wiring = Wiring(given: level.given.given, placed: wires);
            if (_walkTest.passes(level, wiring)) return Solved(placed, wiring);
            next.add(_State(merged, wires));
          }
        }
      }
      if (next.isEmpty) return Unsolvable(placed);
      frontier = next;
    }
    return Unsolvable(maxWires);
  }

  static List<List<int>> _groups(UnionFind uf, int n) {
    final byRoot = <int, List<int>>{};
    for (var i = 0; i < n; i++) {
      (byRoot[uf.find(i)] ??= []).add(i);
    }
    return byRoot.values.toList()..sort(_byFirst);
  }

  static int _byFirst(List<int> a, List<int> b) => a.first.compareTo(b.first);

  static String _key(List<List<int>> groups) =>
      groups.map((g) => g.join(',')).join('|');
}

final class _State {
  _State(this.groups, this.wires) : key = ParSolver._key(groups);

  final List<List<int>> groups;
  final List<Wire> wires;
  final String key;
}
