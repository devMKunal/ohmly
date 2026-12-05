import 'dart:math' as math;

/// A point in a room scene, in metres: x to the right, y up from the floor.
final class LanePoint {
  const LanePoint(this.x, this.y);

  final double x;
  final double y;

  LanePoint operator +(LanePoint o) => LanePoint(x + o.x, y + o.y);
  LanePoint operator -(LanePoint o) => LanePoint(x - o.x, y - o.y);
  LanePoint operator *(double k) => LanePoint(x * k, y * k);

  double get length => math.sqrt(x * x + y * y);

  @override
  bool operator ==(Object other) =>
      other is LanePoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '($x, $y)';
}

/// One straight run of conduit along a wall or the ceiling, with room for
/// [tracks] wires side by side.
///
/// [away] is the unit direction from the wall into the room: track 0 sits
/// on the wall, track 1 one step further out, and so on. Every lane round a
/// corner stacks the same way, so parallel wires turn without crossing.
final class LaneEdge {
  const LaneEdge(this.a, this.b, {required this.tracks, required this.away});

  final String a;
  final String b;
  final int tracks;
  final LanePoint away;

  bool joins(String x, String y) => (a == x && b == y) || (a == y && b == x);
  String other(String node) => node == a ? b : a;
}

/// The lanes of one scene (level files name it in `lanes`): lane nodes,
/// lane edges, and which node each fitting anchor drops its wires to.
final class LaneMap {
  LaneMap({
    required Map<String, LanePoint> nodes,
    required List<LaneEdge> edges,
    required Map<String, String> ports,
  }) : nodes = Map.unmodifiable(nodes),
       edges = List.unmodifiable(edges),
       ports = Map.unmodifiable(ports) {
    for (final e in edges) {
      if (!nodes.containsKey(e.a) || !nodes.containsKey(e.b)) {
        throw ArgumentError('Lane ${e.a}-${e.b} names an unknown node');
      }
      if (e.tracks < 1) {
        throw ArgumentError('Lane ${e.a}-${e.b} needs at least one track');
      }
    }
    for (final MapEntry(key: anchor, value: node) in ports.entries) {
      if (!nodes.containsKey(node)) {
        throw ArgumentError('Port $anchor names unknown node $node');
      }
    }
  }

  final Map<String, LanePoint> nodes;
  final List<LaneEdge> edges;

  /// Fitting anchor -> lane node.
  final Map<String, String> ports;

  Iterable<LaneEdge> edgesAt(String node) =>
      edges.where((e) => e.a == node || e.b == node);

  LaneEdge edgeBetween(String x, String y) =>
      edges.firstWhere((e) => e.joins(x, y));
}
