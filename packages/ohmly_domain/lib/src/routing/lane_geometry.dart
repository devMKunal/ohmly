import 'lane_map.dart';
import 'lane_router.dart';

/// Turns routed wires into drawable polylines and checks them.
final class LaneGeometry {
  const LaneGeometry(this.map, {required this.spacing});

  final LaneMap map;

  /// Distance between neighbouring tracks, in metres.
  final double spacing;

  /// The wire as drawn: down from its first port into its track, along
  /// every lane at that track's offset, and back to the far port.
  List<LanePoint> polyline(RoutedWire route) {
    final nodes = route.nodes;
    final at = [for (final n in nodes) map.nodes[n]!];
    if (nodes.length == 1) return [at.first];
    final d = (route.track + 1) * spacing;
    final lanes = [
      for (var i = 0; i + 1 < nodes.length; i++)
        map.edgeBetween(nodes[i], nodes[i + 1]),
    ];
    final points = <LanePoint>[at.first];
    for (var i = 0; i < nodes.length; i++) {
      final before = i > 0 ? lanes[i - 1] : null;
      final after = i < lanes.length ? lanes[i] : null;
      points.add(_corner(at, i, before, after, d));
    }
    points.add(at.last);
    return points;
  }

  /// Points where two different wires cross or one runs into the side of
  /// another. Wires dropping into a box they both end at may meet on the
  /// way in; that does not count.
  int crossings(List<RoutedWire> routes) {
    final lines = [for (final r in routes) polyline(r)];
    var count = 0;
    for (var i = 0; i < lines.length; i++) {
      for (var j = i + 1; j < lines.length; j++) {
        count += crossingPoints(lines[i], lines[j]).length;
      }
    }
    return count;
  }

  /// Where polylines [a] and [b] (from [polyline]) cross or touch side-on.
  ///
  /// The first and last segment of a polyline is its drop into a box. A hit
  /// on a drop into a box both wires end at is ignored.
  Set<LanePoint> crossingPoints(List<LanePoint> a, List<LanePoint> b) {
    final shared = {a.first, a.last}.intersection({b.first, b.last});
    bool sharedDrop(List<LanePoint> line, int seg) =>
        (seg == 0 && shared.contains(line.first)) ||
        (seg == line.length - 2 && shared.contains(line.last));
    final found = <LanePoint>{};
    for (var p = 0; p + 1 < a.length; p++) {
      for (var q = 0; q + 1 < b.length; q++) {
        if (sharedDrop(a, p) || sharedDrop(b, q)) continue;
        final hit = meet(a[p], a[p + 1], b[q], b[q + 1]);
        if (hit != null && !shared.contains(hit)) found.add(_round(hit));
      }
    }
    return found;
  }

  /// Where segments a1-a2 and b1-b2 meet, if they cross or one ends on the
  /// inside of the other. Parallel segments and end-to-end touches give
  /// null.
  static LanePoint? meet(
    LanePoint a1,
    LanePoint a2,
    LanePoint b1,
    LanePoint b2,
  ) {
    const eps = 1e-9;
    final r = a2 - a1;
    final s = b2 - b1;
    final denom = r.x * s.y - r.y * s.x;
    if (denom.abs() < eps) return null;
    final w = b1 - a1;
    final t = (w.x * s.y - w.y * s.x) / denom;
    final u = (w.x * r.y - w.y * r.x) / denom;
    if (t < -eps || t > 1 + eps || u < -eps || u > 1 + eps) return null;
    final atEndA = t < eps || t > 1 - eps;
    final atEndB = u < eps || u > 1 - eps;
    if (atEndA && atEndB) return null;
    return a1 + r * t;
  }

  static LanePoint _round(LanePoint p) =>
      LanePoint((p.x * 1e6).round() / 1e6, (p.y * 1e6).round() / 1e6);

  /// The offset point at node i: where the offset lines of the lanes
  /// before and after it meet.
  static LanePoint _corner(
    List<LanePoint> at,
    int i,
    LaneEdge? before,
    LaneEdge? after,
    double d,
  ) {
    final node = at[i];
    if (before == null) return node + after!.away * d;
    if (after == null) return node + before.away * d;
    final p1 = at[i - 1] + before.away * d;
    final v1 = node - at[i - 1];
    final p2 = node + after.away * d;
    final v2 = at[i + 1] - node;
    final denom = v1.x * v2.y - v1.y * v2.x;
    if (denom.abs() < 1e-12) return node + after.away * d; // straight on
    final t = ((p2.x - p1.x) * v2.y - (p2.y - p1.y) * v2.x) / denom;
    return p1 + v1 * t;
  }
}
