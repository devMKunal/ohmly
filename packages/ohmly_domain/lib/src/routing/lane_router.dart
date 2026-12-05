import '../model/fitting.dart';
import '../model/wire.dart';
import '../model/wiring.dart';
import 'lane_geometry.dart';
import 'lane_map.dart';

/// Why the router could not lay a wire.
enum RouteFailure {
  /// A fitting's anchor has no port in the lane map.
  noPort,

  /// No chain of lanes joins the two fittings.
  noPath,

  /// A lane on the shortest path has no free track left.
  laneFull,
}

/// One laid wire: the lane nodes it follows and the track it keeps on
/// every lane of that path.
final class RoutedWire {
  const RoutedWire({
    required this.wire,
    required this.nodes,
    required this.track,
  });

  final Wire wire;

  /// Lane nodes from the port of `wire.a` to the port of `wire.b`.
  final List<String> nodes;
  final int track;
}

sealed class RouteResult {
  const RouteResult();
}

/// Every non-jumper wire got a path and a track.
final class RouteLaidOut extends RouteResult {
  const RouteLaidOut({required this.routes, required this.jumpers});

  final List<RoutedWire> routes;

  /// Both ends in one box: drawn as a short arch in the close-up, not routed.
  final List<Wire> jumpers;
}

final class RouteFailed extends RouteResult {
  const RouteFailed(this.wire, this.reason);

  final Wire wire;
  final RouteFailure reason;
}

/// Lays every wire along the room's lanes (design: "the game routes every
/// wire into a lane, so wires never cross").
///
/// Each wire keeps one track index along its whole chain of lanes, so two
/// wires never share a track on any lane. Wires are laid shortest first,
/// nearest the wall. For each wire the router tries its shortest chain and
/// the detours that skip one lane of it, and keeps the one that crosses the
/// wires already laid the fewest times (then the shorter one). A level's
/// lane map gives neutral and phase runs their own lanes where they would
/// otherwise cross; the level validator requires
/// [LaneGeometry.crossings] to be zero.
///
/// Deterministic: the same room and wiring always give the same layout.
final class LaneRouter {
  const LaneRouter();

  /// [spacing] is the gap between tracks in metres, as drawn.
  RouteResult route({
    required LaneMap map,
    required List<Fitting> fittings,
    required Wiring wiring,
    double spacing = 0.05,
  }) {
    final geometry = LaneGeometry(map, spacing: spacing);
    final anchorOf = {for (final f in fittings) f.id: f.anchor};
    final jumpers = <Wire>[];
    final wanted = <(Wire, List<List<String>>, double)>[];

    for (final w in wiring.all.toList()..sort(_byName)) {
      if (w.isJumper) {
        jumpers.add(w);
        continue;
      }
      final from = map.ports[anchorOf[w.a.fittingId]];
      final to = map.ports[anchorOf[w.b.fittingId]];
      if (from == null || to == null) {
        return RouteFailed(w, RouteFailure.noPort);
      }
      final candidates = _candidates(map, from, to);
      if (candidates.isEmpty) return RouteFailed(w, RouteFailure.noPath);
      wanted.add((w, candidates, _length(map, candidates.first)));
    }

    // Short runs first, so they take the tracks nearest the wall.
    wanted.sort((x, y) {
      final byLength = x.$3.compareTo(y.$3);
      return byLength != 0 ? byLength : _byName(x.$1, y.$1);
    });

    final used = <LaneEdge, Set<int>>{};
    final routes = <RoutedWire>[];
    final drawn = <List<LanePoint>>[];
    for (final (wire, candidates, _) in wanted) {
      RoutedWire? best;
      List<LanePoint>? bestLine;
      var bestCrossings = 0;
      for (final path in candidates) {
        final track = _freeTrack(_lanes(map, path), used);
        if (track == null) continue;
        final routed = RoutedWire(wire: wire, nodes: path, track: track);
        final line = geometry.polyline(routed);
        final crossings = drawn.fold(
          0,
          (n, other) => n + geometry.crossingPoints(line, other).length,
        );
        if (best == null || crossings < bestCrossings) {
          best = routed;
          bestLine = line;
          bestCrossings = crossings;
        }
        if (crossings == 0) break; // candidates are shortest first
      }
      if (best == null) return RouteFailed(wire, RouteFailure.laneFull);
      for (final lane in _lanes(map, best.nodes)) {
        (used[lane] ??= {}).add(best.track);
      }
      routes.add(best);
      drawn.add(bestLine!);
    }
    routes.sort((x, y) => _byName(x.wire, y.wire));
    return RouteLaidOut(routes: routes, jumpers: jumpers);
  }

  static int _byName(Wire x, Wire y) => x.toString().compareTo(y.toString());

  static List<LaneEdge> _lanes(LaneMap map, List<String> path) => [
    for (var i = 0; i + 1 < path.length; i++)
      map.edgeBetween(path[i], path[i + 1]),
  ];

  /// The shortest chain, then each detour that avoids one of its lanes,
  /// shortest first, without repeats.
  static List<List<String>> _candidates(LaneMap map, String from, String to) {
    final first = _shortestPath(map, from, to, const {});
    if (first == null) return const [];
    final found = <String, List<String>>{first.join('>'): first};
    for (final lane in _lanes(map, first)) {
      final detour = _shortestPath(map, from, to, {lane});
      if (detour != null) found.putIfAbsent(detour.join('>'), () => detour);
    }
    final list = found.values.toList();
    // Stable sort keeps the shortest chain first among equal lengths.
    _sortByLength(list, (p) => _length(map, p));
    return list;
  }

  static void _sortByLength(
    List<List<String>> paths,
    double Function(List<String>) length,
  ) {
    final keyed =
        [for (var i = 0; i < paths.length; i++) (i, length(paths[i]), paths[i])]
          ..sort((x, y) {
            final c = x.$2.compareTo(y.$2);
            return c != 0 ? c : x.$1.compareTo(y.$1);
          });
    paths
      ..clear()
      ..addAll(keyed.map((k) => k.$3));
  }

  static double _length(LaneMap map, List<String> path) {
    var total = 0.0;
    for (var i = 0; i + 1 < path.length; i++) {
      total += (map.nodes[path[i + 1]]! - map.nodes[path[i]]!).length;
    }
    return total;
  }

  /// The lowest track free on every lane, or null.
  static int? _freeTrack(List<LaneEdge> lanes, Map<LaneEdge, Set<int>> used) {
    if (lanes.isEmpty) return 0;
    final limit = lanes.map((l) => l.tracks).reduce((a, b) => a < b ? a : b);
    for (var t = 0; t < limit; t++) {
      if (lanes.every((l) => !(used[l]?.contains(t) ?? false))) return t;
    }
    return null;
  }

  /// Dijkstra by lane length; ties go to the smaller node id.
  static List<String>? _shortestPath(
    LaneMap map,
    String from,
    String to,
    Set<LaneEdge> banned,
  ) {
    final dist = <String, double>{from: 0};
    final prev = <String, String>{};
    final done = <String>{};
    while (true) {
      String? best;
      for (final MapEntry(key: n, value: d) in dist.entries) {
        if (done.contains(n)) continue;
        if (best == null ||
            d < dist[best]! ||
            (d == dist[best]! && n.compareTo(best) < 0)) {
          best = n;
        }
      }
      if (best == null) return null;
      if (best == to) break;
      done.add(best);
      for (final e in map.edgesAt(best)) {
        if (banned.contains(e)) continue;
        final next = e.other(best);
        final d = dist[best]! + (map.nodes[next]! - map.nodes[best]!).length;
        final old = dist[next];
        if (old == null ||
            d < old ||
            (d == old &&
                prev[next] != null &&
                best.compareTo(prev[next]!) < 0)) {
          dist[next] = d;
          prev[next] = best;
        }
      }
    }
    final path = [to];
    while (path.last != from) {
      path.add(prev[path.last]!);
    }
    return path.reversed.toList();
  }
}
