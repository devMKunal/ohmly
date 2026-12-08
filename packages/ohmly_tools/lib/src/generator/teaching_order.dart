import 'dart:collection';
import 'dart:math' as math;

import 'package:ohmly_domain/ohmly_domain.dart';

/// Puts a solution's wires in the order hints place them: the phase side
/// first, then the neutral, each from the DB outwards (fittings nearer the
/// DB, counted in wires, come first).
final class TeachingOrder {
  const TeachingOrder();

  List<Wire> sort(List<Fitting> fittings, Iterable<Wire> wires) {
    final list = wires.toList();
    final roles = wireRoles(fittings, list);
    final hops = _hopsFromSupply(fittings, list);
    int far(Wire w) => math.max(hops[w.a.fittingId]!, hops[w.b.fittingId]!);
    int near(Wire w) => math.min(hops[w.a.fittingId]!, hops[w.b.fittingId]!);
    final indexed = [for (var i = 0; i < list.length; i++) (i, list[i])];
    indexed.sort((x, y) {
      final (i, a) = x;
      final (j, b) = y;
      final byRole = (roles[a] == WireRole.neutral ? 1 : 0).compareTo(
        roles[b] == WireRole.neutral ? 1 : 0,
      );
      if (byRole != 0) return byRole;
      final byNear = near(a).compareTo(near(b));
      if (byNear != 0) return byNear;
      final byFar = far(a).compareTo(far(b));
      return byFar != 0 ? byFar : i.compareTo(j);
    });
    return [for (final (_, w) in indexed) w];
  }

  /// Wires between fittings counted from the supply; fittings it cannot
  /// reach count as far away.
  Map<String, int> _hopsFromSupply(List<Fitting> fittings, List<Wire> wires) {
    const unreachable = 1 << 20;
    final hops = {for (final f in fittings) f.id: unreachable};
    final queue = Queue<String>();
    for (final f in fittings) {
      if (f.kind.isSupply) {
        hops[f.id] = 0;
        queue.add(f.id);
      }
    }
    while (queue.isNotEmpty) {
      final at = queue.removeFirst();
      for (final w in wires) {
        final next = switch (w) {
          _ when w.a.fittingId == at => w.b.fittingId,
          _ when w.b.fittingId == at => w.a.fittingId,
          _ => null,
        };
        if (next != null && hops[next]! > hops[at]! + 1) {
          hops[next] = hops[at]! + 1;
          queue.add(next);
        }
      }
    }
    return hops;
  }
}
