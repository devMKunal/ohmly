import 'dart:math' as math;

import 'package:ohmly_domain/ohmly_domain.dart';

import 'solver/lamp_polarity.dart';
import 'solver/necessary_screws.dart';
import 'solver/needs.dart';
import 'solver/repair_finder.dart';
import 'solver/room_model.dart';
import 'solver/screw_grouping.dart';
import 'solver/screw_symmetry.dart';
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

/// The search ran out of its check budget before it could tell; nothing
/// is known beyond "no wiring of fewer than [provenUpTo] + 1 wires passes".
final class GaveUp extends SolveResult {
  const GaveUp(this.provenUpTo);

  final int provenUpTo;
}

/// Finds a level's par: the fewest wires a player must place so that every
/// Walk · Test case passes.
///
/// Wires are ideal, so only which screws end up joined matters: the solver
/// searches screw groupings ([ScrewGrouping]), one wire (one join of two
/// groups) per step. It is exact, and fast enough for whole rooms from a
/// bare wall, because of two things that never skip a passing wiring:
///
/// - A lower bound: lonely [NecessaryScrews] need at least half as many
///   wires again. Iterative deepening on "wires so far + bound" proves par
///   without looking at most groupings.
/// - Steering: when a grouping fails, [RepairFinder] names group pairs of
///   which any fix must join one ([Need]s), and the search only tries
///   those. Needs found higher up stay true below, so they are handed down
///   and tighten the bound there too.
///
/// Groupings are checked on a [RoomModel] (the simulator's rules on small
/// arrays); the wiring it returns is confirmed with [LevelWalkTest], and
/// its lamps are turned the right way round ([LampPolarity]).
///
/// Each deepening round remembers the groupings it has seen, up to
/// [ScrewSymmetry] swaps, so each is tested once per round. Everything is in a fixed order, so the same level
/// always gives the same wiring.
final class ParSolver {
  const ParSolver([this._walkTest = const LevelWalkTest()]);

  final LevelWalkTest _walkTest;

  /// Searches up to [maxWires] placed wires. With [maxChecks], gives up
  /// ([GaveUp]) once it has tested that many groupings, so a caller that
  /// must answer quickly (a hint on the phone) is never stuck.
  SolveResult solve(Level level, {int maxWires = 10, int? maxChecks}) {
    if (_walkTest.passes(level, level.given)) return Solved(0, level.given);
    final start = ScrewGrouping.start(level.fittings, level.given);
    final model = RoomModel.of(level);
    final finder = RepairFinder(model, NecessaryScrews.of(level).screws);
    final symmetry = ScrewSymmetry.of(level, start.screws);
    final budget = _Budget(maxChecks);
    for (var limit = 1; limit <= maxWires; limit++) {
      final round = _Round(model, finder, symmetry, limit, budget);
      final found = round.search(start, 0, const [], 0);
      if (found != null) {
        final wiring = found.wiring(level.given);
        if (!_walkTest.passes(level, wiring)) {
          throw StateError('RoomModel passed $wiring but the simulator fails');
        }
        return Solved(
          found.placed.length,
          LampPolarity(_walkTest).tidy(level, wiring),
        );
      }
      if (budget.spent) return GaveUp(limit - 1);
      if (!round.hitLimit) return Unsolvable(limit);
    }
    return Unsolvable(maxWires);
  }
}

/// Groupings left to test before the solver gives up; null for no limit.
final class _Budget {
  _Budget(this._left);

  int? _left;

  /// The limit was reached; every search step since has returned at once.
  bool spent = false;

  /// Takes one grouping test from the budget; false once it is spent.
  bool take() {
    final left = _left;
    if (left == null) return true;
    if (left <= 0) {
      spent = true;
      return false;
    }
    _left = left - 1;
    return true;
  }
}

/// One depth-first round with at most [limit] placed wires.
final class _Round {
  _Round(this.model, this.finder, this.symmetry, this.limit, this.budget);

  final RoomModel model;
  final RepairFinder finder;
  final ScrewSymmetry symmetry;
  final int limit;
  final _Budget budget;

  /// Grouping key to the fewest wires it was reached with.
  final _seen = <String, int>{};

  /// Some grouping was cut off by [limit]; false means the search space ran
  /// out, so no number of wires would pass.
  bool hitLimit = false;

  ScrewGrouping? search(
    ScrewGrouping grouping,
    int wires,
    List<Need> known,
    int failedBefore,
  ) {
    final needed = math.max(
      finder.wiresStillNeeded(grouping),
      Need.wiresFor(known),
    );
    if (wires + needed > limit) {
      hitLimit = true;
      return null;
    }
    if (wires == limit) {
      // A last grouping: checking it costs about what remembering it would.
      if (!budget.take()) return null;
      if (model.check(grouping).passes(from: failedBefore)) return grouping;
      hitLimit = true;
      return null;
    }
    if (wires + 1 == limit && !_oneJoinMeetsAll(grouping, known)) {
      hitLimit = true;
      return null;
    }
    final key = symmetry.keyOf(grouping);
    final before = _seen[key];
    if (before != null && before <= wires) return null;
    _seen[key] = wires;

    if (!budget.take()) return null;
    final check = model.check(grouping);
    if (check.passes(from: failedBefore)) return grouping;
    final repair = finder.find(check, wiresLeft: limit - wires, known: known);
    if (repair is OverBudget) hitLimit = true;
    if (repair is! MustJoin) return null;
    final failing = check.firstFailing;
    for (final (a, b) in repair.pairs) {
      final next = [
        for (final n in repair.needs)
          if (n is CrossNeed) ?n.afterJoin(a, b),
      ];
      final child = grouping.join(a, b);
      if (search(child, wires + 1, next, failing) case final found?) {
        return found;
      }
      if (budget.spent) return null;
    }
    return null;
  }

  /// Some single join meets every need in [known] (with one wire left).
  static bool _oneJoinMeetsAll(ScrewGrouping grouping, List<Need> known) {
    if (known.isEmpty) return true;
    final groups = grouping.groups;
    final count = groups.length;
    var smallest = known.first;
    for (final n in known) {
      if (n.size(count) < smallest.size(count)) smallest = n;
    }
    return smallest
        .pairs(groups)
        .any((p) => known.every((n) => n.has(p.$1, p.$2)));
  }
}
