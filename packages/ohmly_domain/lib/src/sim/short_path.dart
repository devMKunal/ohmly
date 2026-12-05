import 'dart:collection';

import '../model/fitting.dart';
import '../model/terminal.dart';
import '../model/wire.dart';
import '../model/wiring.dart';

/// The wires of a short circuit: the shortest run of wires and closed
/// switch contacts that joins the supply's P straight to its N, with no
/// load in between. This is the path that flashes when the MCB trips
/// (IS/IEC 60898-1 instantaneous trip; see docs/wiring-standards.md).
final class ShortPath {
  const ShortPath();

  /// Wires on the short, in order from P; empty when there is no short.
  List<Wire> find({
    required List<Fitting> fittings,
    required Wiring wiring,
    Map<String, int> switchStates = const {},
  }) {
    final supplies = fittings.where((f) => f.kind.isSupply).toList();
    if (supplies.length != 1) {
      throw ArgumentError(
        'A room needs exactly one DB, got ${supplies.length}',
      );
    }
    final db = supplies.single;
    final from = db.terminal('P');
    final to = db.terminal('N');

    // Each step is either a wire or a closed contact inside a fitting.
    final next = <TerminalRef, List<(TerminalRef, Wire?)>>{};
    void link(TerminalRef a, TerminalRef b, Wire? w) {
      next.putIfAbsent(a, () => []).add((b, w));
      next.putIfAbsent(b, () => []).add((a, w));
    }

    for (final f in fittings) {
      for (final (x, y) in f.kind.linksFor(switchStates[f.id] ?? 0)) {
        link(f.terminal(x), f.terminal(y), null);
      }
    }
    // Sorted so the path is the same on every run.
    for (final w in wiring.all.toList()..sort(_byEnds)) {
      link(w.a, w.b, w);
    }

    final cameFrom = <TerminalRef, (TerminalRef, Wire?)>{};
    final queue = Queue<TerminalRef>()..add(from);
    final seen = {from};
    while (queue.isNotEmpty) {
      final t = queue.removeFirst();
      if (t == to) break;
      for (final (n, w) in next[t] ?? const <(TerminalRef, Wire?)>[]) {
        if (seen.add(n)) {
          cameFrom[n] = (t, w);
          queue.add(n);
        }
      }
    }
    if (!seen.contains(to)) return const [];

    final wires = <Wire>[];
    for (var t = to; t != from;) {
      final (prev, w) = cameFrom[t]!;
      if (w != null) wires.add(w);
      t = prev;
    }
    return List.unmodifiable(wires.reversed);
  }

  static int _byEnds(Wire x, Wire y) {
    final a = x.a.compareTo(y.a);
    return a != 0 ? a : x.b.compareTo(y.b);
  }
}
