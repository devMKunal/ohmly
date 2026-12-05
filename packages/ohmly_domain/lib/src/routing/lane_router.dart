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
/// wires never share a track on any lane. Wires are laid one by one, each
/// on the path (up to 6 shortest loop-free chains) and free track that
/// crosses the wires already laid the fewest times, then the shorter path,
/// then the track nearer the wall. Then, while it helps, it re-lays single
/// wires and lets two crossing wires trade tracks. It does this from four
/// starting orders and keeps the result with the fewest crossings, then
/// the least wire. A level's lane map gives neutral and phase runs their
/// own lanes where they would otherwise cross; the level validator requires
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

    // Several starting orders, each improved locally; keep the best by
    // (crossings, total length). Short runs first is the usual winner.
    int byLength(
      (Wire, List<List<String>>, double) x,
      (Wire, List<List<String>>, double) y,
    ) {
      final c = x.$3.compareTo(y.$3);
      return c != 0 ? c : _byName(x.$1, y.$1);
    }

    final orders = [
      [...wanted]..sort(byLength),
      [...wanted]..sort((x, y) => byLength(y, x)),
      [...wanted]..sort((x, y) => _byName(x.$1, y.$1)),
      [...wanted]..sort((x, y) => _byName(y.$1, x.$1)),
    ];

    ({Wire? failed, List<RoutedWire> routes, List<List<LanePoint>> drawn})
    layOut(List<(Wire, List<List<String>>, double)> wanted) {
      final used = <LaneEdge, Set<int>>{};
      final routes = <RoutedWire>[];
      final drawn = <List<LanePoint>>[];

      void occupy(RoutedWire r, {required bool taken}) {
        for (final lane in _lanes(map, r.nodes)) {
          final set = used[lane] ??= {};
          taken ? set.add(r.track) : set.remove(r.track);
        }
      }

      // First pass: shortest wires first, each where it crosses least.
      for (final (wire, candidates, _) in wanted) {
        final pick = _bestPlace(map, geometry, wire, candidates, used, drawn);
        if (pick == null) return (failed: wire, routes: routes, drawn: drawn);
        occupy(pick.route, taken: true);
        routes.add(pick.route);
        drawn.add(pick.line);
      }

      // Then re-lay each wire with the others fixed when that removes a
      // crossing, or keeps the count and shortens the wire. Each change
      // lowers (total crossings, total length), so this ends.
      var improved = true;
      while (improved) {
        improved = false;
        for (var i = 0; i < routes.length; i++) {
          final others = [...drawn]..removeAt(i);
          final now = _crossings(geometry, drawn[i], others);
          final nowLength = _length(map, routes[i].nodes);
          occupy(routes[i], taken: false);
          final pick = _bestPlace(
            map,
            geometry,
            routes[i].wire,
            wanted[i].$2,
            used,
            others,
          );
          if (pick != null &&
              (pick.crossings < now ||
                  (pick.crossings == now &&
                      _length(map, pick.route.nodes) < nowLength - 1e-9))) {
            routes[i] = pick.route;
            drawn[i] = pick.line;
            improved = true;
          }
          occupy(routes[i], taken: true);
        }
        // Two wires that cross often just need to trade tracks.
        for (var i = 0; i < routes.length; i++) {
          for (var j = i + 1; j < routes.length; j++) {
            if (routes[i].track == routes[j].track) continue;
            if (geometry.crossingPoints(drawn[i], drawn[j]).isEmpty) continue;
            final before = _total(geometry, drawn);
            occupy(routes[i], taken: false);
            occupy(routes[j], taken: false);
            final a = RoutedWire(
              wire: routes[i].wire,
              nodes: routes[i].nodes,
              track: routes[j].track,
            );
            final b = RoutedWire(
              wire: routes[j].wire,
              nodes: routes[j].nodes,
              track: routes[i].track,
            );
            final fits =
                _freeTracks(_lanes(map, a.nodes), used).contains(a.track) &&
                _freeTracks(_lanes(map, b.nodes), used).contains(b.track);
            if (fits) {
              final trial = [...drawn];
              trial[i] = geometry.polyline(a);
              trial[j] = geometry.polyline(b);
              if (_total(geometry, trial) < before) {
                routes[i] = a;
                routes[j] = b;
                drawn
                  ..[i] = trial[i]
                  ..[j] = trial[j];
                improved = true;
              }
            }
            occupy(routes[i], taken: true);
            occupy(routes[j], taken: true);
          }
        }
      }
      return (failed: null, routes: routes, drawn: drawn);
    }

    List<RoutedWire>? best;
    (int, double)? bestScore;
    Wire? firstFailure;
    for (final order in orders) {
      final out = layOut(order);
      if (out.failed != null) {
        firstFailure ??= out.failed;
        continue;
      }
      final score = (
        _total(geometry, out.drawn),
        out.routes.fold(0.0, (t, r) => t + _length(map, r.nodes)),
      );
      if (bestScore == null ||
          score.$1 < bestScore.$1 ||
          (score.$1 == bestScore.$1 && score.$2 < bestScore.$2 - 1e-9)) {
        best = out.routes;
        bestScore = score;
      }
    }
    if (best == null) return RouteFailed(firstFailure!, RouteFailure.laneFull);
    final routes = [...best];
    routes.sort((x, y) => _byName(x.wire, y.wire));
    return RouteLaidOut(routes: routes, jumpers: jumpers);
  }

  /// The path and track for [wire] that crosses [drawn] the fewest times;
  /// ties go to the shorter path, then the track nearer the wall.
  static ({RoutedWire route, List<LanePoint> line, int crossings})? _bestPlace(
    LaneMap map,
    LaneGeometry geometry,
    Wire wire,
    List<List<String>> candidates,
    Map<LaneEdge, Set<int>> used,
    List<List<LanePoint>> drawn,
  ) {
    ({RoutedWire route, List<LanePoint> line, int crossings})? best;
    for (final path in candidates) {
      for (final track in _freeTracks(_lanes(map, path), used)) {
        final route = RoutedWire(wire: wire, nodes: path, track: track);
        final line = geometry.polyline(route);
        final crossings = _crossings(geometry, line, drawn);
        if (best == null || crossings < best.crossings) {
          best = (route: route, line: line, crossings: crossings);
        }
        if (crossings == 0) return best;
      }
    }
    return best;
  }

  static int _crossings(
    LaneGeometry geometry,
    List<LanePoint> line,
    List<List<LanePoint>> others,
  ) => others.fold(
    0,
    (n, other) => n + geometry.crossingPoints(line, other).length,
  );

  static int _total(LaneGeometry geometry, List<List<LanePoint>> lines) {
    var n = 0;
    for (var i = 0; i < lines.length; i++) {
      for (var j = i + 1; j < lines.length; j++) {
        n += geometry.crossingPoints(lines[i], lines[j]).length;
      }
    }
    return n;
  }

  static int _byName(Wire x, Wire y) => x.toString().compareTo(y.toString());

  static List<LaneEdge> _lanes(LaneMap map, List<String> path) => [
    for (var i = 0; i + 1 < path.length; i++)
      map.edgeBetween(path[i], path[i + 1]),
  ];

  /// Up to [_maxCandidates] loop-free chains, shortest first (Yen's
  /// k-shortest paths), so a wire can take a longer lane to stay clear.
  static List<List<String>> _candidates(LaneMap map, String from, String to) {
    final first = _shortestPath(map, from, to, const {}, const {});
    if (first == null) return const [];
    final found = [first];
    final spare = <List<String>>[];
    String key(List<String> p) => p.join('>');
    while (found.length < _maxCandidates) {
      final last = found.last;
      for (var i = 0; i + 1 < last.length; i++) {
        final root = last.sublist(0, i + 1);
        final bannedLanes = <LaneEdge>{
          for (final p in found)
            if (p.length > i + 1 && key(p.sublist(0, i + 1)) == key(root))
              map.edgeBetween(p[i], p[i + 1]),
        };
        final bannedNodes = root.sublist(0, i).toSet();
        final spur = _shortestPath(
          map,
          root.last,
          to,
          bannedLanes,
          bannedNodes,
        );
        if (spur == null) continue;
        final path = [...root, ...spur.skip(1)];
        final k = key(path);
        if (found.every((p) => key(p) != k) &&
            spare.every((p) => key(p) != k)) {
          spare.add(path);
        }
      }
      if (spare.isEmpty) break;
      spare.sort((x, y) {
        final c = _length(map, x).compareTo(_length(map, y));
        return c != 0 ? c : key(x).compareTo(key(y));
      });
      found.add(spare.removeAt(0));
    }
    return found;
  }

  static const _maxCandidates = 6;

  static double _length(LaneMap map, List<String> path) {
    var total = 0.0;
    for (var i = 0; i + 1 < path.length; i++) {
      total += (map.nodes[path[i + 1]]! - map.nodes[path[i]]!).length;
    }
    return total;
  }

  /// Tracks free on every lane of a path, nearest the wall first.
  static Iterable<int> _freeTracks(
    List<LaneEdge> lanes,
    Map<LaneEdge, Set<int>> used,
  ) sync* {
    if (lanes.isEmpty) {
      yield 0;
      return;
    }
    final limit = lanes.map((l) => l.tracks).reduce((a, b) => a < b ? a : b);
    for (var t = 0; t < limit; t++) {
      if (lanes.every((l) => !(used[l]?.contains(t) ?? false))) yield t;
    }
  }

  /// Dijkstra by lane length; ties go to the smaller node id.
  static List<String>? _shortestPath(
    LaneMap map,
    String from,
    String to,
    Set<LaneEdge> banned,
    Set<String> bannedNodes,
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
        if (bannedNodes.contains(next)) continue;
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
