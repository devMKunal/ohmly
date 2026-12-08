import 'package:ohmly_domain/ohmly_domain.dart';

/// Rewires each net of a wiring as one chain along the run (loop-in, the
/// way electricians loop phase and neutral from point to point): the
/// screws a net joins, sorted by where their fittings sit, each wired to
/// the next. The screws joined stay the same, so the room behaves the
/// same and needs the same number of wires, but no wire doubles back over
/// another of its own net, which is what most often makes lanes cross.
final class RunChainer {
  const RunChainer();

  /// [x] gives each fitting's place along the run.
  List<Wire> chain(Iterable<Wire> wires, double Function(String fittingId) x) {
    final parent = <TerminalRef, TerminalRef>{};
    TerminalRef find(TerminalRef t) {
      var r = parent.putIfAbsent(t, () => t);
      while (r != parent[r]) {
        r = parent[r]!;
      }
      return parent[t] = r;
    }

    final list = wires.toList();
    for (final w in list) {
      final a = find(w.a), b = find(w.b);
      if (a != b) parent[a] = b;
    }
    final nets = <TerminalRef, List<TerminalRef>>{};
    for (final t in parent.keys.toList()) {
      nets.putIfAbsent(find(t), () => []).add(t);
    }
    final firstSeen = <TerminalRef, int>{};
    for (var i = 0; i < list.length; i++) {
      firstSeen.putIfAbsent(find(list[i].a), () => i);
    }
    final ordered = nets.keys.toList()
      ..sort((a, b) => firstSeen[a]!.compareTo(firstSeen[b]!));
    return [
      for (final root in ordered) ..._chainOf(nets[root]!..sort(_byPlace(x))),
    ];
  }

  Iterable<Wire> _chainOf(List<TerminalRef> screws) sync* {
    for (var i = 1; i < screws.length; i++) {
      yield Wire(screws[i - 1], screws[i]);
    }
  }

  static int Function(TerminalRef, TerminalRef) _byPlace(
    double Function(String) x,
  ) => (a, b) {
    final byX = x(a.fittingId).compareTo(x(b.fittingId));
    return byX != 0 ? byX : a.compareTo(b);
  };
}
