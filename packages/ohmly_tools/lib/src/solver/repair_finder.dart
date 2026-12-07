import 'package:ohmly_domain/ohmly_domain.dart';

import 'darkening.dart';
import 'needs.dart';
import 'room_model.dart';
import 'screw_grouping.dart';

/// What a failing grouping says about every wiring that adds wires to it.
sealed class Repair {
  const Repair();
}

/// No wiring that adds wires to this grouping can pass.
final class Hopeless extends Repair {
  const Hopeless();
}

/// No wiring that adds at most the wires left can pass (more might).
final class OverBudget extends Repair {
  const OverBudget();
}

/// Every passing wiring that adds wires to this grouping ends up joining at
/// least one of these group pairs (group names from [ScrewGrouping]),
/// sorted. Joined means in one group at the end, directly or through other
/// groups, so the search may join one of them first.
final class MustJoin extends Repair {
  const MustJoin(this.pairs, this.needs);

  final List<(int, int)> pairs;

  /// Every need known for the grouping, to hand down to the next ones.
  final List<Need> needs;
}

/// Reads a failing [RoomCheck] and works out what any fix must include.
/// Adding wires only ever joins conductors, never splits them, so:
///
/// - A case whose MCB trips trips for good: hopeless.
/// - A load that must glow but has both screws on one conductor stays dark
///   for good; one straight across P and N stays bright for good. In a
///   toggle that settles which positions are the dark ones; a clash is
///   hopeless.
/// - A load that must glow but whose loads-connected part of the room
///   misses P or N gets no current until a wire joins that part to the
///   rest.
/// - Any failing case only changes if a wire lands on its live part (the
///   conductors that reach P or N through loads): wires between dead
///   parts leave every voltage and load as it was.
/// - A [NecessaryScrews] screw alone in its group needs a wire.
///
/// Needs of the "join this group set to the rest" kind give a lower bound
/// too: a wire crosses at most two disjoint sets. The solver gives up on a
/// grouping when that bound is over its wire budget, and otherwise
/// branches on the narrowest need, which keeps the search small without
/// skipping any wiring that could pass.
final class RepairFinder {
  RepairFinder(this.model, Set<TerminalRef> necessary)
    : _darkening = Darkening(simulator: model.simulator),
      _necessary = [
        for (final (i, s) in model.screws.indexed)
          if (necessary.contains(s)) i,
      ];

  final RoomModel model;
  final Darkening _darkening;
  final List<int> _necessary;

  /// The fewest wires still needed: each wire lands on at most two lonely
  /// necessary screws.
  int wiresStillNeeded(ScrewGrouping grouping) {
    var lonely = 0;
    for (final s in _necessary) {
      if (grouping.isSingleton(grouping.groupOf(s))) lonely++;
    }
    return (lonely + 1) ~/ 2;
  }

  /// What any fix of [check]'s grouping must join. With one wire left,
  /// that wire alone must meet every need, so only pairs in all of them
  /// are worth trying.
  Repair find(
    RoomCheck check, {
    int wiresLeft = 2,
    List<Need> known = const [],
  }) {
    if (check.tripped) return const Hopeless();
    final grouping = check.grouping;
    final groups = grouping.groups;
    final options = <Need>[
      for (final k in known)
        if (k is! CrossNeed || k.inside.length > 1) k,
      for (final g in _lonelyNecessary(grouping)) CrossNeed({g}),
    ];
    // Live parts of failing cases: wide, so only worked out when needed.
    final failing = <int>[];
    final scenarios = model.scenarioCount;
    for (var i = 0; i < scenarios; i++) {
      if (!check.caseFails(i)) continue;
      failing.add(i);
      for (final (load, expected) in model.cases[i].expect) {
        if (_brightForGood(check, i, load) &&
            !expected.matches(LoadState.bright)) {
          return const Hopeless();
        }
        if (expected == ExpectedLoad.off && check.outcome(i).lit(load)) {
          switch (_toDarken(check, i, load!, groups)) {
            case null:
              return const Hopeless();
            case final fix when fix.inside.isNotEmpty:
              options.add(fix);
            case _:
          }
        }
        if (expected.matches(LoadState.off)) continue;
        if (check.outcome(i).lit(load)) continue;
        final fix = _toLight(check, i, load, groups);
        if (fix == null) return const Hopeless();
        if (fix.inside.isNotEmpty) options.add(fix);
      }
    }
    for (final t in model.toggles) {
      if (!check.toggleFails(t)) continue;
      final fixes = _toggleFixes(check, t, groups);
      if (fixes == null) return const Hopeless();
      options.addAll(fixes);
    }
    if (Need.wiresFor(options) > wiresLeft) return const OverBudget();
    final forbidden = _forbidden(check);
    if (_wiresFor(options, check, forbidden) > wiresLeft) {
      return const OverBudget();
    }
    if (options.isEmpty || wiresLeft == 1) {
      options.addAll([for (final i in failing) _live(check, i, groups)]);
    }
    // Try the smallest needs, without joins that are hopeless at once.
    final count = groups.length;
    final bySize = [...options]
      ..sort((x, y) => x.size(count).compareTo(y.size(count)));
    final cap = bySize.first.size(count) * 2;
    List<(int, int)>? pairs;
    for (final need in bySize.take(_needsTried)) {
      if (need.size(count) > cap) break;
      final viable = [
        for (final (a, b) in need.pairs(groups))
          if (_viable(check, forbidden, a, b)) (a, b),
      ];
      if (pairs == null || viable.length < pairs.length) pairs = viable;
    }
    if (wiresLeft > 1) return MustJoin(pairs!, options);
    final last = [
      for (final (a, b) in pairs!)
        if (options.every((o) => o.has(a, b))) (a, b),
    ];
    return last.isEmpty ? const OverBudget() : MustJoin(last, options);
  }

  /// How many of the smallest needs [find] compares.
  static const _needsTried = 3;

  /// Like [Need.wiresFor], but a wire only meets two of the disjoint sets
  /// if some join between them is viable, so the bound is the family size
  /// less a largest matching of sets that one wire can serve together.
  int _wiresFor(List<Need> needs, RoomCheck check, List<Set<int>> forbidden) {
    final sets = [
      for (final n in needs)
        if (n is CrossNeed && n.inside.isNotEmpty) n.inside,
    ]..sort((a, b) => a.length.compareTo(b.length));
    final family = <Set<int>>[];
    final used = <int>{};
    for (final inside in sets) {
      if (inside.any(used.contains)) continue;
      used.addAll(inside);
      family.add(inside);
      if (family.length == _maxFamily) break;
    }
    final m = family.length;
    final together = [
      for (var i = 0; i < m; i++)
        [
          for (var j = 0; j < m; j++)
            i != j &&
                family[i].any(
                  (a) => family[j].any((b) => _viable(check, forbidden, a, b)),
                ),
        ],
    ];
    int matching(int free) {
      if (free == 0) return 0;
      final i = free.bitLength - 1;
      final rest = free & ~(1 << i);
      var best = matching(rest);
      for (var j = 0; j < i; j++) {
        if (rest & (1 << j) != 0 && together[i][j]) {
          final with_ = 1 + matching(rest & ~(1 << j));
          if (with_ > best) best = with_;
        }
      }
      return best;
    }

    return m - matching((1 << m) - 1);
  }

  /// The most disjoint sets [_wiresFor] pairs up.
  static const _maxFamily = 10;

  /// Per case, conductor pairs whose joining at once trips the MCB,
  /// leaves a load that a scenario needs lit with both screws on one
  /// conductor, or puts one that must not be bright straight across P and
  /// N. Those stay so whatever comes after, so such joins are skipped.
  List<Set<int>> _forbidden(RoomCheck check) {
    int pair(int x, int y) => x < y ? x * 1024 + y : y * 1024 + x;
    return [
      for (var i = 0; i < model.cases.length; i++)
        () {
          final comp = check.outcome(i).comp;
          final p = comp[model.p], n = comp[model.n];
          final out = {pair(p, n)};
          if (i >= model.scenarioCount) return out;
          for (final (load, expected) in model.cases[i].expect) {
            if (load == null) continue;
            final x = comp[model.loads[load].a];
            final y = comp[model.loads[load].b];
            if (x != y && !expected.matches(LoadState.off)) out.add(pair(x, y));
            if (expected.matches(LoadState.bright)) continue;
            for (final (end, other) in [(x, y), (y, x)]) {
              if (end == p && other != n) out.add(pair(other, n));
              if (end == n && other != p) out.add(pair(other, p));
            }
          }
          return out;
        }(),
    ];
  }

  bool _viable(RoomCheck check, List<Set<int>> forbidden, int a, int b) {
    for (var i = 0; i < forbidden.length; i++) {
      final comp = check.outcome(i).comp;
      final x = comp[a], y = comp[b];
      if (x != y &&
          forbidden[i].contains(x < y ? x * 1024 + y : y * 1024 + x)) {
        return false;
      }
    }
    return true;
  }

  /// Options for a failing toggle, or null when it can never pass.
  List<Need>? _toggleFixes(RoomCheck check, RoomToggle t, List<int> groups) {
    // Per position: how to light it (if dark) or darken it (if lit); null
    // when that can never happen.
    final toLight = <int, CrossNeed?>{};
    final toDarken = <int, CrossNeed?>{};
    for (var bits = 0; bits < t.count; bits++) {
      final i = t.first + bits;
      if (check.outcome(i).lit(t.load)) {
        toDarken[bits] = _toDarken(check, i, t.load!, groups);
      } else {
        toLight[bits] = _toLight(check, i, t.load, groups);
      }
    }
    final darkParity = {
      for (final MapEntry(:key, :value) in toLight.entries)
        if (value == null) RoomToggle.oddBits(key),
      for (final MapEntry(:key, :value) in toDarken.entries)
        if (value == null) !RoomToggle.oddBits(key),
    };
    if (darkParity.length > 1) return null;
    // Some position must change, so a wire lands on one of their live parts.
    final options = <Need>[
      AnyNeed([
        for (var bits = 0; bits < t.count; bits++)
          _live(check, t.first + bits, groups),
      ]),
    ];
    if (darkParity.length == 1) {
      // Every position must take its parity's side.
      final dark = darkParity.single;
      for (final MapEntry(:key, :value) in toLight.entries) {
        if (RoomToggle.oddBits(key) != dark && value!.inside.isNotEmpty) {
          options.add(value);
        }
      }
      for (final MapEntry(:key, :value) in toDarken.entries) {
        if (RoomToggle.oddBits(key) == dark && value!.inside.isNotEmpty) {
          options.add(value);
        }
      }
      return options;
    }
    // Neighbours differ in parity: one of a dark pair must light, and one
    // of a lit pair must go dark.
    for (final fixes in [toLight, toDarken]) {
      for (final MapEntry(key: bits, value: a) in fixes.entries) {
        for (var flip = 1; flip < t.count; flip <<= 1) {
          final other = bits ^ flip;
          if (other < bits) continue;
          if ((a, fixes[other]) case (final a?, final b?)
              when a.inside.isNotEmpty && b.inside.isNotEmpty) {
            options.add(AnyNeed([a, b]));
          }
        }
      }
    }
    return options;
  }

  /// What must be joined for lit [load] to go dark in case [i]: null if it
  /// never can, an empty crossing if nothing narrower is known.
  CrossNeed? _toDarken(RoomCheck check, int i, int load, List<int> groups) {
    final comp = check.outcome(i).comp;
    final node = <int, int>{comp[model.p]: 0, comp[model.n]: 1};
    final loads = [
      for (final l in model.loads)
        (
          node.putIfAbsent(comp[l.a], () => node.length),
          node.putIfAbsent(comp[l.b], () => node.length),
          l.resistance,
        ),
    ];
    return switch (_darkening.of(
      nodeCount: node.length,
      loads: loads,
      target: load,
    )) {
      DarkWay.never => null,
      DarkWay.maybe => const CrossNeed({}),
      DarkWay.onlyByShort => CrossNeed({
        for (final g in groups)
          if (comp[g] == comp[model.loads[load].a]) g,
      }),
    };
  }

  /// [load] sits straight across P and N in case [i]: joins keep those
  /// conductors at 1 and 0, so it stays bright unless the MCB trips.
  bool _brightForGood(RoomCheck check, int i, int? load) {
    if (load == null) return false;
    final comp = check.outcome(i).comp;
    final a = comp[model.loads[load].a], b = comp[model.loads[load].b];
    final p = comp[model.p], n = comp[model.n];
    return (a == p && b == n) || (a == n && b == p);
  }

  /// What must be joined for [load] to glow in case [i]: null if it can
  /// never glow there, an empty crossing if nothing narrower is known.
  CrossNeed? _toLight(RoomCheck check, int i, int? load, List<int> groups) {
    if (load == null) return null;
    final comp = check.outcome(i).comp;
    final a = comp[model.loads[load].a], b = comp[model.loads[load].b];
    if (a == b) return null;
    final reached = _reach(comp, {a, b}, skip: load);
    if (reached.contains(comp[model.p]) && reached.contains(comp[model.n])) {
      return const CrossNeed({});
    }
    return CrossNeed({
      for (final g in groups)
        if (reached.contains(comp[g])) g,
    });
  }

  /// Case [i]'s live part: conductors that reach P or N through loads.
  TouchNeed _live(RoomCheck check, int i, List<int> groups) {
    final comp = check.outcome(i).comp;
    final live = _reach(comp, {comp[model.p], comp[model.n]});
    return TouchNeed({
      for (final g in groups)
        if (live.contains(comp[g])) g,
    });
  }

  /// Conductors reached from [from] through loads (other than [skip]).
  Set<int> _reach(List<int> comp, Set<int> from, {int? skip}) {
    final reached = {...from};
    var grew = true;
    while (grew) {
      grew = false;
      for (final (k, l) in model.loads.indexed) {
        if (k == skip) continue;
        final x = comp[l.a], y = comp[l.b];
        if (reached.contains(x) != reached.contains(y)) {
          reached
            ..add(x)
            ..add(y);
          grew = true;
        }
      }
    }
    return reached;
  }

  List<int> _lonelyNecessary(ScrewGrouping grouping) => {
    for (final s in _necessary)
      if (grouping.isSingleton(grouping.groupOf(s))) grouping.groupOf(s),
  }.toList()..sort();
}
