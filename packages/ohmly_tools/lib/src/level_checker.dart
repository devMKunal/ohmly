import 'package:ohmly_domain/ohmly_domain.dart';

import 'par_solver.dart';
import 'walk_test.dart';

/// One thing wrong with a level.
final class LevelIssue {
  const LevelIssue(this.levelId, this.message);

  final String levelId;
  final String message;

  @override
  String toString() => '$levelId: $message';
}

/// The design doc's level checks, run in CI over every level file:
/// it has tests, the given wiring does not already pass, the solver's
/// wiring passes with exactly the stated par, and the lane router lays
/// that wiring with no crossing.
final class LevelChecker {
  const LevelChecker({
    this.solver = const ParSolver(),
    this.walkTest = const LevelWalkTest(),
    this.router = const LaneRouter(),
    this.laneSpacing = 0.05,
  });

  final ParSolver solver;
  final LevelWalkTest walkTest;
  final LaneRouter router;
  final double laneSpacing;

  /// Every issue in [level]; empty when it is fine.
  List<LevelIssue> check(Level level) {
    LevelIssue issue(String m) => LevelIssue(level.id, m);
    if (level.scenarios.isEmpty && level.toggles.isEmpty) {
      return [issue('has no Walk · Test cases or toggles')];
    }
    final TestReport givenReport;
    try {
      givenReport = walkTest.run(level, level.given);
    } on ArgumentError catch (e) {
      return [issue('test names something not in the room: ${e.message}')];
    }

    final issues = <LevelIssue>[];
    if (level.par > 0 && givenReport.passed) {
      issues.add(issue('the given wires already pass every test'));
    }
    switch (solver.solve(level, maxWires: level.par + 2)) {
      case Unsolvable(:final searchedUpTo):
        issues.add(issue('no wiring of up to $searchedUpTo wires passes'));
      case Solved(:final par, :final wiring):
        if (par != level.par) {
          issues.add(issue('par is ${level.par} but the solver needs $par'));
        }
        issues.addAll(_checkLanes(level, wiring, issue));
    }
    return issues;
  }

  List<LevelIssue> _checkLanes(
    Level level,
    Wiring solution,
    LevelIssue Function(String) issue,
  ) {
    final lanes = level.lanes;
    if (lanes == null) return [issue('has no lane map')];
    final scene = level.scene;
    if (scene != null) {
      final outside = [
        for (final MapEntry(:key, :value) in lanes.nodes.entries)
          if (!scene.contains(value)) key,
      ];
      if (outside.isNotEmpty) {
        return [issue('lane nodes outside the scene: ${outside.join(', ')}')];
      }
    }
    return switch (router.route(
      map: lanes,
      fittings: level.fittings,
      wiring: solution,
      spacing: laneSpacing,
    )) {
      RouteFailed(:final wire, :final reason) => [
        issue('the solution wire $wire cannot be laid (${reason.name})'),
      ],
      RouteLaidOut(:final routes) => switch (LaneGeometry(
        lanes,
        spacing: laneSpacing,
      ).crossings(routes)) {
        0 => const [],
        final n => [issue('the solution has $n wire crossing(s)')],
      },
    };
  }
}
