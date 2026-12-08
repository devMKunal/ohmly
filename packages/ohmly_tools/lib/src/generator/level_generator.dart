import 'package:ohmly_domain/ohmly_domain.dart';

import '../level_checker.dart';
import '../par_solver.dart';
import 'blueprint.dart';
import 'case_builder.dart';
import 'run_chainer.dart';
import 'seeded_random.dart';
import 'teaching_order.dart';
import 'wall_lane_planner.dart';

/// One drafted level and what the checks say about it.
final class GeneratedLevel {
  const GeneratedLevel({
    required this.level,
    required this.problems,
    required this.picks,
  });

  /// The draft, ready to write as a level file when [problems] is empty.
  final Level level;

  /// The same issues `validate` reports in CI; empty for a usable draft.
  final List<String> problems;

  /// Which spot each fitting took, e.g. `s1@door_switch lamp1@study_lamp`.
  final String picks;

  bool get passes => problems.isEmpty;
}

/// Drafts levels from a [LevelRecipe]: picks spots for the fittings with a
/// [SeededRandom] (same seed, same drafts), writes the cases
/// ([CaseBuilder]), finds par and a solution with the [ParSolver], sets up
/// the given wires ([GivenPlan]), lays the lanes ([WallLanePlanner]) and
/// runs the [LevelChecker], the same checks as CI.
///
/// It drafts; a person still reviews every level it keeps (does the room
/// make sense, does it teach the chapter, does it follow the standards)
/// and owns the title, brief and names, which come from the recipe.
final class LevelGenerator {
  const LevelGenerator({
    this.solver = const ParSolver(),
    this.checker = const LevelChecker(),
    this.cases = const CaseBuilder(),
    this.lanes = const WallLanePlanner(),
    this.order = const TeachingOrder(),
    this.chainer = const RunChainer(),
    this.router = const LaneRouter(),
    this.laneSpacing = 0.05,
    this.maxWires = 10,
  });

  final ParSolver solver;
  final LevelChecker checker;
  final CaseBuilder cases;
  final WallLanePlanner lanes;
  final TeachingOrder order;
  final RunChainer chainer;
  final LaneRouter router;
  final double laneSpacing;

  /// The deepest the solver searches for a draft's par.
  final int maxWires;

  /// Up to [candidates] drafts with different spot picks, best first:
  /// passing drafts before failing ones, then nearest the recipe's target
  /// par, then in the order they were drawn. Tries at most [attempts]
  /// draws.
  List<GeneratedLevel> generate(
    LevelRecipe recipe,
    SceneKit kit,
    SafetyRule safety, {
    required int seed,
    int candidates = 3,
    int attempts = 40,
  }) {
    final random = SeededRandom(seed);
    final drafts = <(int, GeneratedLevel)>[];
    final seen = <String>{};
    for (var i = 0; i < attempts && drafts.length < candidates; i++) {
      final fittings = _place(recipe, random);
      if (fittings == null) continue;
      final picks = [
        for (final f in fittings)
          if (!f.kind.isSupply) '${f.id}@${f.anchor}',
      ].join(' ');
      if (!seen.add(picks)) continue;
      drafts.add((i, _draft(recipe, kit, safety, fittings, picks)));
    }
    int distance(GeneratedLevel g) => switch (recipe.targetPar) {
      final t? => (g.level.par - t).abs(),
      null => 0,
    };
    drafts.sort((x, y) {
      final (i, a) = x;
      final (j, b) = y;
      final byPass = (a.passes ? 0 : 1).compareTo(b.passes ? 0 : 1);
      if (byPass != 0) return byPass;
      final byPar = distance(a).compareTo(distance(b));
      return byPar != 0 ? byPar : i.compareTo(j);
    });
    return [for (final (_, g) in drafts) g];
  }

  /// Fittings on distinct spots, or null when a draw doubles up.
  List<Fitting>? _place(LevelRecipe recipe, SeededRandom random) {
    final taken = <String>{};
    final fittings = <Fitting>[];
    for (final plan in recipe.fittings) {
      final String anchor;
      if (plan.kind.isSupply) {
        anchor = SceneKit.dbAnchor;
      } else {
        final free = [
          for (final s in plan.spots)
            if (!taken.contains(s)) s,
        ];
        if (free.isEmpty) return null;
        anchor = random.pick(free);
      }
      taken.add(anchor);
      fittings.add(
        Fitting(id: plan.id, kind: plan.kind, anchor: anchor, name: plan.name),
      );
    }
    return fittings;
  }

  GeneratedLevel _draft(
    LevelRecipe recipe,
    SceneKit kit,
    SafetyRule safety,
    List<Fitting> fittings,
    String picks,
  ) {
    var level = Level(
      id: recipe.id,
      title: recipe.title,
      brief: recipe.brief,
      fittings: fittings,
      given: Wiring(),
      scenarios: cases.build(recipe),
      safety: safety,
      scene: kit.scene,
    );
    GeneratedLevel fail(String problem) =>
        GeneratedLevel(level: level, problems: [problem], picks: picks);

    final bare = solver.solve(level, maxWires: maxWires);
    if (bare is! Solved) {
      return fail('no wiring of up to $maxWires wires passes');
    }
    double x(String fittingId) {
      final anchor = fittings.firstWhere((f) => f.id == fittingId).anchor;
      return kit.ceiling[anchor] ?? kit.wall[anchor] ?? kit.db.x;
    }

    // Looped along the run first: same screws joined, fewer doublings back.
    final looped = order.sort(fittings, chainer.chain(bare.wiring.placed, x));
    final given = _given(recipe, fittings, looped);
    level = level.copyWith(given: Wiring(given: given));
    final solved = given.isEmpty
        ? bare
        : solver.solve(level, maxWires: maxWires);
    if (solved is! Solved) {
      return fail('no wiring passes on top of the given wires');
    }
    // The rest of the looped wiring finishes the room; the solver says
    // whether fewer wires would do on top of the given ones.
    final rest = [
      for (final w in looped)
        if (!given.contains(w)) w,
    ];
    final solution = rest.length == solved.par
        ? rest
        : order.sort(fittings, solved.wiring.placed);
    level = level.copyWith(par: solved.par, solution: solution);

    final wiring = Wiring(given: given, placed: solution);
    final map = lanes
        .variants(kit, fittings)
        .where((m) => _laysCleanly(m, fittings, wiring))
        .firstOrNull;
    if (map == null) {
      return fail('no lane layout lays the solution without a crossing');
    }
    level = level.copyWith(lanes: map);
    return GeneratedLevel(
      level: level,
      problems: [for (final i in checker.check(level)) i.message],
      picks: picks,
    );
  }

  /// The wires the room starts with, from a bare-wall solution in
  /// teaching order.
  List<Wire> _given(
    LevelRecipe recipe,
    List<Fitting> fittings,
    List<Wire> wires,
  ) {
    final roles = wireRoles(fittings, wires);
    switch (recipe.given) {
      case GivenPlan.none:
        return const [];
      case GivenPlan.neutral:
        return [
          for (final w in wires)
            if (roles[w] == WireRole.neutral) w,
        ];
      case GivenPlan.fault:
        // The fault is on the switched side: the last phase wire out of a
        // switch, so the switch clicks but its loads stay dark.
        final switches = {
          for (final f in fittings)
            if (f.kind.isSwitch) f.id,
        };
        final missing = wires.lastWhere(
          (w) =>
              roles[w] == WireRole.phase &&
              (switches.contains(w.a.fittingId) ||
                  switches.contains(w.b.fittingId)),
          orElse: () => wires.first,
        );
        return [
          for (final w in wires)
            if (w != missing) w,
        ];
    }
  }

  bool _laysCleanly(LaneMap map, List<Fitting> fittings, Wiring wiring) =>
      switch (router.route(
        map: map,
        fittings: fittings,
        wiring: wiring,
        spacing: laneSpacing,
      )) {
        RouteFailed() => false,
        RouteLaidOut(:final routes) =>
          LaneGeometry(map, spacing: laneSpacing).crossings(routes) == 0,
      };
}
