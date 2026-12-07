import 'package:ohmly_domain/ohmly_domain.dart';

import 'screw_grouping.dart';

/// A level compiled for the solver: every Walk · Test case as screw-index
/// links, so one grouping is checked with small integer arrays instead of
/// building wirings, graphs and reports.
///
/// It follows [CircuitSimulator] and [ScenarioRunner] rule for rule (the
/// same [NodalSolver], thresholds and judging). The solver still confirms
/// every wiring it returns with the real [LevelWalkTest], and a test checks
/// both agree on many wirings of every level.
final class RoomModel {
  RoomModel._({
    required this.screws,
    required this.cases,
    required this.toggles,
    required this.loads,
    required this.p,
    required this.n,
    required this.failOnUnsafe,
    required this.simulator,
  });

  factory RoomModel.of(
    Level level, {
    CircuitSimulator simulator = const CircuitSimulator(),
  }) {
    final screws = [for (final f in level.fittings) ...f.terminalRefs]..sort();
    final index = {for (var i = 0; i < screws.length; i++) screws[i]: i};
    final loads = <RoomLoad>[];
    final loadIndex = <String, int>{};
    for (final f in level.fittings) {
      if (f.kind.load case final spec?) {
        loadIndex[f.id] = loads.length;
        loads.add(
          RoomLoad(
            index[f.terminal(spec.a)]!,
            index[f.terminal(spec.b)]!,
            spec.resistance,
          ),
        );
      }
    }
    List<(int, int)> links(Map<String, int> switches) => [
      for (final f in level.fittings)
        for (final (x, y) in f.kind.linksFor(switches[f.id] ?? 0))
          (index[f.terminal(x)]!, index[f.terminal(y)]!),
    ];

    final cases = <RoomCase>[
      for (final s in level.scenarios)
        RoomCase(links(s.switches), [
          for (final MapEntry(:key, :value) in s.expect.entries)
            (loadIndex[key], value),
        ]),
    ];
    final toggles = <RoomToggle>[];
    for (final t in level.toggles) {
      final first = cases.length;
      for (var bits = 0; bits < 1 << t.switches.length; bits++) {
        cases.add(
          RoomCase(
            links({
              for (final (i, id) in t.switches.indexed) id: (bits >> i) & 1,
            }),
            const [],
          ),
        );
      }
      toggles.add(RoomToggle(loadIndex[t.load], first, 1 << t.switches.length));
    }
    final db = level.fittings.singleWhere((f) => f.kind.isSupply);
    return RoomModel._(
      screws: List.unmodifiable(screws),
      cases: List.unmodifiable(cases),
      toggles: List.unmodifiable(toggles),
      loads: List.unmodifiable(loads),
      p: index[db.terminal('P')]!,
      n: index[db.terminal('N')]!,
      failOnUnsafe: level.safety == SafetyRule.fail,
      simulator: simulator,
    );
  }

  final List<TerminalRef> screws;
  final List<RoomCase> cases;
  final List<RoomToggle> toggles;

  /// Cases before this index are scenarios; the rest are toggle positions.
  int get scenarioCount => toggles.isEmpty ? cases.length : toggles.first.first;
  final List<RoomLoad> loads;

  /// Screw indices of the DB's P and N.
  final int p;
  final int n;
  final bool failOnUnsafe;
  final CircuitSimulator simulator;

  /// Checks [grouping]; cases run when first asked for.
  RoomCheck check(ScrewGrouping grouping) => RoomCheck._(this, grouping);

  CaseOutcome _run(RoomCase c, ScrewGrouping grouping) {
    final count = screws.length;
    final uf = UnionFind(count);
    for (var i = 0; i < count; i++) {
      uf.union(i, grouping.groupOf(i));
    }
    for (final (a, b) in c.links) {
      uf.union(a, b);
    }
    final node = List<int>.filled(count, -1);
    var nodes = 0;
    final comp = <int>[
      for (var i = 0; i < count; i++)
        node[uf.find(i)] == -1
            ? (node[uf.find(i)] = nodes++)
            : node[uf.find(i)],
    ];
    final pc = comp[p], nc = comp[n];
    if (pc == nc) {
      return CaseOutcome(comp, List.filled(loads.length, LoadState.off), true);
    }
    final v = NodalSolver.solve(
      nodeCount: nodes,
      high: pc,
      low: nc,
      resistors: [
        for (final l in loads)
          (a: comp[l.a], b: comp[l.b], resistance: l.resistance),
      ],
    );
    final states = <LoadState>[];
    var unsafe = false;
    for (final l in loads) {
      final a = comp[l.a], b = comp[l.b];
      final across = (v[a] - v[b]).abs();
      final power = across * across;
      final state = power <= simulator.onThreshold
          ? LoadState.off
          : power >= simulator.brightThreshold
          ? LoadState.bright
          : LoadState.dim;
      states.add(state);
      if (state == LoadState.off && (a == pc || b == pc)) unsafe = true;
    }
    return CaseOutcome(comp, states, false, unsafe: failOnUnsafe && unsafe);
  }
}

/// One load as screw indices.
final class RoomLoad {
  const RoomLoad(this.a, this.b, this.resistance);

  final int a;
  final int b;
  final double resistance;
}

/// One case: the closed internal links, and what it expects (load index,
/// or null for a fitting that is not a load and so never glows).
final class RoomCase {
  const RoomCase(this.links, this.expect);

  final List<(int, int)> links;
  final List<(int?, ExpectedLoad)> expect;
}

/// A toggle: [count] cases from [first], case `first + bits` having switch
/// `i` at bit `i`. Every flip changes the bit count's parity, so the
/// runner's rule (each flip toggles the load) means: lit exactly on one
/// parity.
final class RoomToggle {
  const RoomToggle(this.load, this.first, this.count);

  final int? load;
  final int first;
  final int count;

  /// Whether [bits] has an odd number of switches at position 1.
  static bool oddBits(int bits) =>
      bits.toRadixString(2).replaceAll('0', '').length.isOdd;
}

/// What one case gives on one grouping.
final class CaseOutcome {
  const CaseOutcome(this.comp, this.loads, this.tripped, {this.unsafe = false});

  /// Screw index to conductor (node) id.
  final List<int> comp;
  final List<LoadState> loads;
  final bool tripped;

  /// A switch-on-neutral breach on a level that fails it.
  final bool unsafe;

  bool lit(int? load) => load != null && loads[load] != LoadState.off;
}

/// Every case's outcome on one grouping, judged as [ScenarioRunner] does.
/// Cases run lazily, so a failing grouping often costs one case.
final class RoomCheck {
  RoomCheck._(this.model, this.grouping)
    : _outcomes = List.filled(model.cases.length, null);

  final RoomModel model;
  final ScrewGrouping grouping;
  final List<CaseOutcome?> _outcomes;

  CaseOutcome outcome(int i) =>
      _outcomes[i] ??= model._run(model.cases[i], grouping);

  /// Some case trips the MCB.
  bool get tripped {
    for (var i = 0; i < _outcomes.length; i++) {
      if (outcome(i).tripped) return true;
    }
    return false;
  }

  /// Expectations a case misses (load index, or null for a non-load).
  List<int?> wrongLoads(int i) => [
    for (final (load, expected) in model.cases[i].expect)
      if (!expected.matches(
        load == null ? LoadState.off : outcome(i).loads[load],
      ))
        load,
  ];

  bool caseFails(int i) =>
      outcome(i).tripped || outcome(i).unsafe || wrongLoads(i).isNotEmpty;

  /// The toggle's cases are not lit on exactly one parity.
  bool toggleFails(RoomToggle t) {
    bool? litOnOdd;
    for (var bits = 0; bits < t.count; bits++) {
      final i = t.first + bits;
      if (outcome(i).tripped || outcome(i).unsafe) return true;
      final odd = outcome(i).lit(t.load) == RoomToggle.oddBits(bits);
      if (litOnOdd != null && litOnOdd != odd) return true;
      litOnOdd = odd;
    }
    return false;
  }

  /// Every case passes. Scenarios are tried from [from] on (a case that
  /// failed before is likely to fail again), then toggles.
  bool passes({int from = 0}) {
    if (model.cases.isEmpty) return false;
    final scenarios = model.scenarioCount;
    for (var k = 0; k < scenarios; k++) {
      if (caseFails((from + k) % scenarios)) return false;
    }
    return !model.toggles.any(toggleFails);
  }

  /// The first scenario that fails, or 0.
  int get firstFailing {
    for (var i = 0; i < model.scenarioCount; i++) {
      if (caseFails(i)) return i;
    }
    return 0;
  }
}
