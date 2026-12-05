import 'fitting.dart';
import 'terminal.dart';
import 'wire.dart';

/// What a wire carries, for drawing it in the house colours.
enum WireRole {
  /// Phase, switched phase or a traveller: red, solid.
  phase,

  /// Joined (through wires only) to a supply's N: black, dashed.
  neutral,
}

/// Works out each wire's role from what it is joined to, not from the
/// screw names at its ends: a switched wire landing on a lamp's N is still
/// phase. Wires are grouped into nets by shared screws (never through a
/// fitting's insides). A net that reaches a supply's N and not its P is
/// neutral; everything else, shorts included, is drawn as phase.
Map<Wire, WireRole> wireRoles(List<Fitting> fittings, Iterable<Wire> wires) {
  final supplies = {
    for (final f in fittings)
      if (f.kind.isSupply) f.id,
  };
  bool isSupply(TerminalRef t, String name) =>
      supplies.contains(t.fittingId) && t.terminal == name;

  final list = wires.toList();
  final parent = <TerminalRef, TerminalRef>{};
  TerminalRef find(TerminalRef t) {
    var r = parent.putIfAbsent(t, () => t);
    while (r != parent[r]) {
      r = parent[r]!;
    }
    parent[t] = r;
    return r;
  }

  for (final w in list) {
    final a = find(w.a), b = find(w.b);
    if (a != b) parent[a] = b;
  }

  final toNeutral = <TerminalRef>{};
  final toPhase = <TerminalRef>{};
  for (final t in parent.keys.toList()) {
    if (isSupply(t, 'N')) toNeutral.add(find(t));
    if (isSupply(t, 'P')) toPhase.add(find(t));
  }

  return {
    for (final w in list)
      w: switch (find(w.a)) {
        final net when toNeutral.contains(net) && !toPhase.contains(net) =>
          WireRole.neutral,
        _ => WireRole.phase,
      },
  };
}
