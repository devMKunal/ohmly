import 'dart:math' as math;

import 'package:ohmly_domain/ohmly_domain.dart';

import 'level_checker.dart';
import 'par_solver.dart';

/// What the level editor shows after Check: every problem (the same checks
/// as `validate` in CI), and the solver's par and wiring so the author can
/// set par from it.
final class LevelReview {
  const LevelReview({
    required this.problems,
    this.solverPar,
    this.solution = const [],
  });

  /// Empty when the level would pass CI.
  final List<String> problems;

  /// The fewest wires the solver needed, or null when it found no wiring
  /// (or the level has no tests to solve against).
  final int? solverPar;

  /// The wires the solver placed.
  final List<Wire> solution;

  bool get passes => problems.isEmpty;
}

/// Reviews a level as the level file will read: writes it, reads it back
/// (so file-format errors show up), then runs [LevelChecker] and the
/// [ParSolver]. The solver searches at least [searchFloor] wires deep, so
/// a new level with par 0 still gets a par suggestion.
final class LevelReviewer {
  const LevelReviewer({
    this.checker = const LevelChecker(),
    this.solver = const ParSolver(),
    this.searchFloor = 6,
  });

  final LevelChecker checker;
  final ParSolver solver;
  final int searchFloor;

  LevelReview review(Level level) {
    final Level read;
    try {
      read = Level.fromJson(level.toJson());
    } on FormatException catch (e) {
      return LevelReview(problems: [e.message]);
    }
    final inspection = checker.inspect(read);
    final problems = [for (final i in inspection.issues) i.message];
    if (read.scenarios.isEmpty && read.toggles.isEmpty) {
      return LevelReview(problems: problems);
    }
    // The checker searched par + 2 wires deep; only search again if that
    // found nothing and the floor goes deeper.
    final depth = math.max(read.par + 2, searchFloor);
    final solved = switch (inspection.solve) {
      Unsolvable() when depth > read.par + 2 => solver.solve(
        read,
        maxWires: depth,
      ),
      final other => other,
    };
    return switch (solved) {
      Solved(:final par, :final wiring) => LevelReview(
        problems: problems,
        solverPar: par,
        solution: wiring.placed.toList(),
      ),
      Unsolvable() || GaveUp() || null => LevelReview(problems: problems),
    };
  }
}
