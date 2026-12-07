import 'package:ohmly_domain/ohmly_domain.dart';

/// Screws that need at least one wire in every wiring that passes a
/// level's tests. A screw with no wire is a dead end: it touches only its
/// own fitting, so nothing can flow through it.
///
/// - A load that some case needs lit: both load screws (a dead-end screw
///   leaves the load with no current) and the DB's P and N (a dead-end
///   supply screw powers nothing).
/// - A switch that some case needs to change something (it is in a toggle,
///   or two scenarios differ only in its position and want different
///   loads): every screw without which its positions all link the same
///   screws, so the flip would change nothing.
/// - In a room with one load, a two-position switch toggled with others:
///   every screw without which one position only adds joins to the other
///   (a 2-way switch reduced to a one-way switch). See [_ordered].
///
/// Every rule only claims "this wiring must fail", so the solver can use
/// the set to bound and steer its search without missing a solution.
final class NecessaryScrews {
  const NecessaryScrews._(this.screws);

  factory NecessaryScrews.of(Level level) {
    final needed = <TerminalRef>{};
    final lit = _loadsNeededOn(level);
    final singleLoad =
        level.fittings.where((f) => f.kind.load != null).length == 1;
    for (final f in level.fittings) {
      final load = f.kind.load;
      if (lit.contains(f.id) && load != null && _hasNoLinks(f.kind)) {
        needed
          ..add(f.terminal(load.a))
          ..add(f.terminal(load.b));
      }
      if (lit.isNotEmpty && f.kind.isSupply && _hasNoLinks(f.kind)) {
        needed.addAll(f.terminalRefs);
      }
      if (f.kind.isSwitch && load == null) {
        final inert = _mustChange(level, f.id);
        final oneWay = singleLoad && _mustToggle(level, f.id);
        for (final t in f.kind.terminals) {
          if (!_deadEndAt(f.kind, t)) continue;
          final shapes = _shapesWithout(f.kind, t);
          if ((inert && shapes.map((x) => x.join(',')).toSet().length == 1) ||
              (oneWay && _ordered(shapes))) {
            needed.add(f.terminal(t));
          }
        }
      }
    }
    return NecessaryScrews._(Set.unmodifiable(needed));
  }

  final Set<TerminalRef> screws;

  static bool _hasNoLinks(FittingKind kind) =>
      kind.states.every((links) => links.isEmpty);

  static Set<String> _loadsNeededOn(Level level) => {
    for (final s in level.scenarios)
      for (final MapEntry(:key, :value) in s.expect.entries)
        if (!value.matches(LoadState.off)) key,
    for (final t in level.toggles) t.load,
  };

  /// Some case can only pass if flipping switch [id] changes the room.
  static bool _mustChange(Level level, String id) {
    if (level.toggles.any((t) => t.switches.contains(id))) return true;
    final switches = {
      for (final f in level.fittings)
        if (f.kind.isSwitch) f.id,
    };
    final cases = level.scenarios;
    for (var i = 0; i < cases.length; i++) {
      for (var j = i + 1; j < cases.length; j++) {
        final differ = {
          for (final s in switches)
            if ((cases[i].switches[s] ?? 0) != (cases[j].switches[s] ?? 0)) s,
        };
        if (differ.length == 1 &&
            differ.single == id &&
            _conflict(cases[i].expect, cases[j].expect)) {
          return true;
        }
      }
    }
    return false;
  }

  /// No load state satisfies both expectations for some load.
  static bool _conflict(
    Map<String, ExpectedLoad> a,
    Map<String, ExpectedLoad> b,
  ) => a.entries.any((e) {
    final other = b[e.key];
    return other != null &&
        !LoadState.values.any((s) => e.value.matches(s) && other.matches(s));
  });

  /// [id] is a two-position switch in a toggle with another switch.
  static bool _mustToggle(Level level, String id) => level.toggles.any(
    (t) => t.switches.length > 1 && t.switches.contains(id),
  );

  /// [t] has at most one link in every state, so with no wire it is a dead
  /// end that carries nothing.
  static bool _deadEndAt(FittingKind kind, String t) => kind.states.every(
    (links) => links.where((l) => l.$1 == t || l.$2 == t).length <= 1,
  );

  /// How each state joins the other screws when [t] is a dead end.
  static List<List<int>> _shapesWithout(FittingKind kind, String t) => [
    for (final links in kind.states) _shape(kind.terminals, links, t),
  ];

  /// Two states, one joining everything the other does and more. With one
  /// load in the room, joining conductors can only light it or trip the
  /// MCB, never darken it (its screws stay on P and N). So the flip from
  /// the fewer-joins state can only light the load, at every position of
  /// the other switches: then the load is lit in every position of the
  /// other state, and flipping another switch there changes nothing.
  static bool _ordered(List<List<int>> shapes) {
    if (shapes.length != 2) return false;
    final [x, y] = shapes;
    return _finer(x, y) != _finer(y, x);
  }

  /// Every pair [fine] joins, [coarse] joins too.
  static bool _finer(List<int> fine, List<int> coarse) {
    for (var i = 0; i < fine.length; i++) {
      for (var j = i + 1; j < fine.length; j++) {
        if (fine[i] == fine[j] && coarse[i] != coarse[j]) return false;
      }
    }
    return true;
  }

  /// How [links] (ignoring those at [without]) group [terminals].
  static List<int> _shape(
    List<String> terminals,
    List<InternalLink> links,
    String without,
  ) {
    final index = {for (var i = 0; i < terminals.length; i++) terminals[i]: i};
    final uf = UnionFind(terminals.length);
    for (final (a, b) in links) {
      if (a != without && b != without) uf.union(index[a]!, index[b]!);
    }
    final lowest = <int, int>{};
    return [
      for (var i = 0; i < terminals.length; i++)
        if (terminals[i] != without) lowest.putIfAbsent(uf.find(i), () => i),
    ];
  }
}
