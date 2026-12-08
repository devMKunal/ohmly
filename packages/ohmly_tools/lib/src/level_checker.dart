import 'package:ohmly_domain/ohmly_domain.dart';

import 'par_solver.dart';
import 'walk_test.dart';

/// What [LevelChecker.inspect] found: the issues, and the solver's answer
/// (null when the level could not be solved at all, for example it has no
/// tests), so callers that also want the par need not solve again.
final class LevelInspection {
  const LevelInspection(this.issues, [this.solve]);

  final List<LevelIssue> issues;
  final SolveResult? solve;
}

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
/// a par wiring with no crossing (the stored solution, else the solver's). A level with a walk must also visit every
/// case's switch positions on the walk, and the solver's wiring must pass
/// the walk, so the walker and the results list can never disagree. The
/// stored `solution` (where hints take wires from) must pass too, with
/// exactly par wires and no crossing.
final class LevelChecker {
  const LevelChecker({
    this.solver = const ParSolver(),
    this.walkTest = const LevelWalkTest(),
    this.router = const LaneRouter(),
    this.laneSpacing = 0.05,
    this.walkRunner = const WalkRunner(),
  });

  final ParSolver solver;
  final LevelWalkTest walkTest;
  final LaneRouter router;
  final double laneSpacing;
  final WalkRunner walkRunner;

  /// Every issue in [level]; empty when it is fine.
  List<LevelIssue> check(Level level) => inspect(level).issues;

  /// [check], keeping the solver's answer.
  LevelInspection inspect(Level level) {
    LevelIssue issue(String m) => LevelIssue(level.id, m);
    if (level.scenarios.isEmpty && level.toggles.isEmpty) {
      return LevelInspection([issue('has no Walk · Test cases or toggles')]);
    }
    final TestReport givenReport;
    try {
      givenReport = walkTest.run(level, level.given);
    } on ArgumentError catch (e) {
      return LevelInspection([
        issue('test names something not in the room: ${e.message}'),
      ]);
    }

    final issues = <LevelIssue>[];
    if (level.par > 0 && givenReport.passed) {
      issues.add(issue('the given wires already pass every test'));
    }
    final solved = solver.solve(level, maxWires: level.par + 2);
    // Lanes must lay one par wiring with no crossing: the stored solution
    // (what hints place) when the level has one, else the solver's. The
    // solver's own wiring may pick another, equally good topology (a star
    // of neutrals from the DB) that crosses; players are free to wire it,
    // so it is not a level problem.
    var laneIssues = const <LevelIssue>[];
    switch (solved) {
      case Unsolvable(:final searchedUpTo):
        issues.add(issue('no wiring of up to $searchedUpTo wires passes'));
      case GaveUp(:final provenUpTo):
        // Only reached with a check budget, which the checker never sets.
        issues.add(issue('the solver gave up after $provenUpTo wires'));
      case Solved(:final par, :final wiring):
        if (par != level.par) {
          issues.add(issue('par is ${level.par} but the solver needs $par'));
        }
        if (level.solution.isEmpty) {
          laneIssues = _checkLanes(level, wiring, issue);
        }
        issues
          ..addAll(laneIssues)
          ..addAll(_checkWalk(level, wiring, givenReport, issue));
    }
    issues.addAll(_checkSolution(level, issue, checkLanes: laneIssues.isEmpty));
    return LevelInspection(issues, solved);
  }

  List<LevelIssue> _checkWalk(
    Level level,
    Wiring solution,
    TestReport cases,
    LevelIssue Function(String) issue,
  ) {
    final walk = level.walk;
    if (walk == null) return const [];
    WalkReport play(Wiring wiring) => walkRunner.run(
      fittings: level.fittings,
      wiring: wiring,
      walk: walk,
      scenarios: level.scenarios,
      toggles: level.toggles,
      safety: level.safety,
    );
    String key(Map<String, int> positions) => (positions.keys.toList()..sort())
        .map((id) => '$id=${positions[id]}')
        .join(',');
    final switches = [
      for (final f in level.fittings)
        if (f.kind.isSwitch) f.id,
    ];
    final visited = {
      for (final s in play(level.given).steps) key(s.moment.switches),
    };
    final missed = {
      for (final c in cases.cases)
        if (key({for (final id in switches) id: c.scenario.switches[id] ?? 0})
            case final k when !visited.contains(k))
          k,
    };
    return [
      if (missed.isNotEmpty)
        issue('the walk never reaches ${missed.join('; ')}'),
      if (play(solution).firstFailure case final step?)
        issue('the solver\'s wiring fails the walk at step $step'),
    ];
  }

  /// The stored solution: hints place its wires, so it must be a real
  /// par wiring that lays out cleanly.
  List<LevelIssue> _checkSolution(
    Level level,
    LevelIssue Function(String) issue, {
    required bool checkLanes,
  }) {
    final stored = level.solution;
    if (stored.isEmpty) {
      return [
        if (level.par > 0)
          issue('has no solution (paste the one `solve` prints)'),
      ];
    }
    final screws = {for (final f in level.fittings) ...f.terminalRefs};
    final unknown = [
      for (final w in stored)
        if (!screws.contains(w.a) || !screws.contains(w.b)) w,
    ];
    if (unknown.isNotEmpty) {
      return [issue('solution names screws not in the room: $unknown')];
    }
    final wiring = Wiring(given: level.given.given, placed: stored);
    return [
      if (wiring.placedCount != level.par)
        issue(
          'solution has ${wiring.placedCount} wires but par is '
          '${level.par}',
        ),
      if (!walkTest.passes(level, wiring))
        issue('solution fails Walk · Test')
      else if (checkLanes)
        for (final i in _checkLanes(level, wiring, issue))
          issue('solution: ${i.message}'),
    ];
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
