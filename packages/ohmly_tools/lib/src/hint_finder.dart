import 'package:ohmly_domain/ohmly_domain.dart';

import 'par_solver.dart';
import 'walk_test.dart';

/// What a Hint can do for the wiring in the room now.
sealed class HintOutcome {
  const HintOutcome();
}

/// Place [wire]: with it, the room can still be finished correctly.
final class HintWire extends HintOutcome {
  const HintWire(this.wire);

  final Wire wire;

  @override
  bool operator ==(Object other) => other is HintWire && other.wire == wire;

  @override
  int get hashCode => wire.hashCode;

  @override
  String toString() => 'HintWire($wire)';
}

/// The wiring already passes every Walk · Test case.
final class HintNotNeeded extends HintOutcome {
  const HintNotNeeded();
}

/// No correct wire fits what is placed: within par and a little more, no
/// wiring that keeps every placed wire passes, so some placed wire is
/// wrong. The player should take a wire back first. No token is spent.
final class HintStuck extends HintOutcome {
  const HintStuck();
}

/// The search ran out of its budget before it found a wire. The placed
/// wires may be fine; fewer of them make the search easier. No token is
/// spent.
final class HintNotFound extends HintOutcome {
  const HintNotFound();
}

/// Finds one correct wire for a Hint (design doc, Hints: "places one
/// correct wire").
///
/// 1. If every wire in the room sits inside the level's stored solution
///    (each joins screws that the solution also joins), the next wire is a
///    solution wire that joins two screws not yet joined. Instant.
/// 2. Otherwise the player took another road. The [ParSolver] finishes the
///    room from the wires already there, within [maxChecks] grouping tests
///    per try:
///    a. first with the stored solution's wires that touch no screw the
///       player has wired also kept (a small search, since most of the room
///       is then wired), then with only those of them on the supply runs
///       (the DB's phase and neutral nets, the same whatever order the
///       player feeds the switches in); the hint is the first kept wire;
///    b. then from the player's wires alone; the hint is its first wire.
///    Either way a passing wiring with that wire in it exists.
///
/// Wires are ideal, so the room passes once its screws are grouped as in a
/// passing wiring; step 1 never leads the player away from a finish.
final class HintFinder {
  const HintFinder({
    this.solver = const ParSolver(),
    this.walkTest = const LevelWalkTest(),
    this.maxChecks = defaultMaxChecks,
  });

  /// Grouping tests per solver try: about half a second each on a laptop,
  /// so a hint that finds nothing answers within a few seconds on a phone.
  static const defaultMaxChecks = 60000;

  /// The solver may place this many wires more than par to finish a room
  /// the player has wired an unusual way.
  static const extraWires = 2;

  final ParSolver solver;
  final LevelWalkTest walkTest;
  final int maxChecks;

  HintOutcome find(Level level, Wiring wiring) {
    if (walkTest.passes(level, wiring)) return const HintNotNeeded();
    if (_fromSolution(level, wiring) case final wire?) return HintWire(wire);
    final untouched = _untouchedSolutionWires(level, wiring);
    final supply = _supplyWires(level, untouched);
    for (final keep in [
      untouched,
      if (supply.length < untouched.length) supply,
    ]) {
      if (keep.isEmpty) continue;
      final kept = Wiring(given: [...wiring.all, ...keep]);
      if (_finish(level, kept) case Solved()) return HintWire(keep.first);
    }
    return switch (_finish(level, wiring)) {
      Solved(wiring: Wiring(:final placed)) when placed.isNotEmpty => HintWire(
        placed.first,
      ),
      Solved() => const HintNotNeeded(),
      Unsolvable() => const HintStuck(),
      GaveUp() => const HintNotFound(),
    };
  }

  /// The solver's way to finish the room from [wiring], all of it kept.
  SolveResult _finish(Level level, Wiring wiring) => solver.solve(
    level.copyWith(given: Wiring(given: wiring.all)),
    maxWires: level.par + extraWires,
    maxChecks: maxChecks,
  );

  /// The [wires] on the stored solution's supply runs: the nets that hold
  /// the board's phase or neutral screw. Those runs look the same whatever
  /// order the player feeds the switches in.
  static List<Wire> _supplyWires(Level level, List<Wire> wires) {
    final screws = [for (final f in level.fittings) ...f.terminalRefs];
    final index = {for (var i = 0; i < screws.length; i++) screws[i]: i};
    final uf = UnionFind(screws.length);
    for (final w in level.given.given.followedBy(level.solution)) {
      if ((index[w.a], index[w.b]) case (final a?, final b?)) uf.union(a, b);
    }
    final supplyRoots = {
      for (final f in level.fittings)
        if (f.kind == FittingKinds.db)
          for (final t in f.terminalRefs) uf.find(index[t]!),
    };
    return [
      for (final w in wires)
        if (index[w.a] case final a? when supplyRoots.contains(uf.find(a))) w,
    ];
  }

  /// Stored-solution wires, in order, that touch no screw with a wire on
  /// it now.
  static List<Wire> _untouchedSolutionWires(Level level, Wiring wiring) {
    final used = {
      for (final w in wiring.placed) ...[w.a, w.b],
    };
    return [
      for (final w in level.solution)
        if (!used.contains(w.a) && !used.contains(w.b)) w,
    ];
  }

  /// A stored-solution wire that joins two screws not yet joined, if every
  /// wire in the room fits inside the solution's grouping.
  Wire? _fromSolution(Level level, Wiring wiring) {
    if (level.solution.isEmpty) return null;
    final screws = [for (final f in level.fittings) ...f.terminalRefs];
    final index = {for (var i = 0; i < screws.length; i++) screws[i]: i};
    UnionFind joined(Iterable<Wire> wires) {
      final uf = UnionFind(screws.length);
      for (final w in wires) {
        final a = index[w.a], b = index[w.b];
        if (a != null && b != null) uf.union(a, b);
      }
      return uf;
    }

    final target = joined(level.given.given.followedBy(level.solution));
    for (final w in wiring.all) {
      final a = index[w.a], b = index[w.b];
      if (a == null || b == null || !target.connected(a, b)) return null;
    }
    final now = joined(wiring.all);
    for (final w in level.solution) {
      if (!now.connected(index[w.a]!, index[w.b]!)) return w;
    }
    return null;
  }
}
