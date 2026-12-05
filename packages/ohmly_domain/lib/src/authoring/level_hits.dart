import '../level/level.dart';
import '../routing/lane_map.dart';

/// What lies under the author's finger in the level editor.
sealed class LevelHit {
  const LevelHit();
}

final class FittingHit extends LevelHit {
  const FittingHit(this.fittingId);

  final String fittingId;

  @override
  bool operator ==(Object other) =>
      other is FittingHit && other.fittingId == fittingId;

  @override
  int get hashCode => fittingId.hashCode;
}

final class NodeHit extends LevelHit {
  const NodeHit(this.nodeId);

  final String nodeId;

  @override
  bool operator ==(Object other) => other is NodeHit && other.nodeId == nodeId;

  @override
  int get hashCode => nodeId.hashCode;
}

final class LaneHit extends LevelHit {
  const LaneHit(this.a, this.b);

  final String a;
  final String b;

  @override
  bool operator ==(Object other) =>
      other is LaneHit && other.a == a && other.b == b;

  @override
  int get hashCode => Object.hash(a, b);
}

final class WalkPointHit extends LevelHit {
  const WalkPointHit(this.index);

  final int index;

  @override
  bool operator ==(Object other) =>
      other is WalkPointHit && other.index == index;

  @override
  int get hashCode => index.hashCode;
}

final class NoHit extends LevelHit {
  const NoHit();

  @override
  bool operator ==(Object other) => other is NoHit;

  @override
  int get hashCode => 0;
}

/// Which things a tap can pick.
enum HitLayer { fittings, nodes, lanes, walk }

/// Finds the nearest thing within [radius] metres of a point, looking at
/// [layers] in order: fittings, then lane nodes, then lanes, then walk
/// points. The first layer with something in reach wins.
final class LevelHitTester {
  const LevelHitTester();

  LevelHit at(
    Level level,
    LanePoint p,
    double radius, {
    required Set<HitLayer> layers,
  }) {
    final lanes = level.lanes;
    for (final layer in HitLayer.values) {
      if (!layers.contains(layer)) continue;
      final hit = switch (layer) {
        HitLayer.fittings => _nearest({
          for (final f in level.fittings)
            if (lanes?.nodes[lanes.ports[f.anchor]] case final at?)
              FittingHit(f.id): (at - p).length,
        }, radius),
        HitLayer.nodes => _nearest({
          for (final MapEntry(:key, :value)
              in lanes?.nodes.entries ?? const <MapEntry<String, LanePoint>>[])
            NodeHit(key): (value - p).length,
        }, radius),
        HitLayer.lanes => _nearest({
          for (final e in [...?lanes?.edges])
            LaneHit(e.a, e.b): _toSegment(
              p,
              lanes!.nodes[e.a]!,
              lanes.nodes[e.b]!,
            ),
        }, radius),
        HitLayer.walk => _nearest({
          for (final (i, w) in [...?level.walk?.path].indexed)
            WalkPointHit(i): (w.at - p).length,
        }, radius),
      };
      if (hit != null) return hit;
    }
    return const NoHit();
  }

  static LevelHit? _nearest(Map<LevelHit, double> distances, double radius) {
    LevelHit? best;
    var bestDistance = radius;
    for (final MapEntry(:key, :value) in distances.entries) {
      if (value <= bestDistance) {
        best = key;
        bestDistance = value;
      }
    }
    return best;
  }

  static double _toSegment(LanePoint p, LanePoint a, LanePoint b) {
    final ab = b - a;
    final lengthSq = ab.x * ab.x + ab.y * ab.y;
    if (lengthSq == 0) return (p - a).length;
    final ap = p - a;
    final t = ((ap.x * ab.x + ap.y * ab.y) / lengthSq).clamp(0.0, 1.0);
    return (p - (a + ab * t)).length;
  }
}
