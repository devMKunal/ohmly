import 'package:ohmly_domain/ohmly_domain.dart';

import 'blueprint.dart';

/// Lane maps for a wall-and-ceiling room, the layout every home scene
/// uses (see level-authoring notes): the DB riser goes up to one ceiling
/// run through every rose and junction box, and each switch has a drop
/// from its plate up to the run.
///
/// Which way a riser or drop stacks its wires decides whether they nest or
/// cross, and some wirings only lay out cleanly with the neutral on a run
/// of its own just above the main one. [variants] yields every choice, the
/// plain ones first; the generator keeps the first that lays the
/// solution with no crossing.
final class WallLanePlanner {
  const WallLanePlanner({this.neutralLift = 0.1, this.neutralShift = 0.14});

  /// How far above the main run the neutral's own run sits.
  final double neutralLift;

  /// How far left of the DB the neutral's own riser rises.
  final double neutralShift;

  Iterable<LaneMap> variants(SceneKit kit, List<Fitting> fittings) sync* {
    final switches = [
      for (final f in fittings)
        if (f.kind.isSwitch) f.anchor,
    ];
    for (final ownNeutral in [false, true]) {
      for (final dbAway in [1.0, -1.0]) {
        for (var bits = 0; bits < 1 << switches.length; bits++) {
          yield plan(
            kit,
            fittings,
            dbAway: dbAway,
            dropAway: {
              for (var i = 0; i < switches.length; i++)
                switches[i]: (bits >> i) & 1 == 0 ? 1.0 : -1.0,
            },
            ownNeutral: ownNeutral,
          );
        }
      }
    }
  }

  /// One lane map. [dropAway] gives each switch anchor's drop direction
  /// (1 = wires stack to the right, -1 = to the left).
  LaneMap plan(
    SceneKit kit,
    List<Fitting> fittings, {
    double dbAway = 1,
    Map<String, double> dropAway = const {},
    bool ownNeutral = false,
  }) {
    const dbNode = 'db', dbTop = 'dbTop';
    final nodes = <String, LanePoint>{
      dbNode: kit.db,
      dbTop: LanePoint(kit.db.x, kit.runY),
    };
    final ports = <String, String>{};
    final edges = <LaneEdge>[
      LaneEdge(dbNode, dbTop, tracks: kit.tracks, away: LanePoint(dbAway, 0)),
    ];
    final run = <String>[dbTop];
    final ceilingLoads = <String>[];
    for (final f in fittings) {
      final anchor = f.anchor;
      if (f.kind.isSupply) {
        ports[anchor] = dbNode;
      } else if (f.kind.isSwitch) {
        final x = kit.wall[anchor] ?? (throw _unknown(kit, anchor));
        final top = '${anchor}Top';
        nodes[anchor] = LanePoint(x, kit.switchY);
        nodes[top] = LanePoint(x, kit.runY);
        run.add(top);
        ports[anchor] = anchor;
        edges.add(
          LaneEdge(
            anchor,
            top,
            tracks: kit.tracks,
            away: LanePoint(dropAway[anchor] ?? 1, 0),
          ),
        );
      } else {
        final x = kit.ceiling[anchor] ?? (throw _unknown(kit, anchor));
        nodes[anchor] = LanePoint(x, kit.runY);
        run.add(anchor);
        ports[anchor] = anchor;
        if (f.kind.load != null) ceilingLoads.add(anchor);
      }
    }
    run.sort((a, b) => nodes[a]!.x.compareTo(nodes[b]!.x));
    for (var i = 1; i < run.length; i++) {
      if (nodes[run[i - 1]]!.x == nodes[run[i]]!.x) {
        throw ArgumentError('${run[i - 1]} and ${run[i]} share x on the run');
      }
      edges.add(
        LaneEdge(
          run[i - 1],
          run[i],
          tracks: kit.tracks,
          away: const LanePoint(0, -1),
        ),
      );
    }
    if (ownNeutral) _neutralRun(kit, nodes, edges, ceilingLoads);
    return LaneMap(nodes: nodes, edges: edges, ports: ports);
  }

  /// A riser left of the DB and a run just above the main one, dropping
  /// into every ceiling load.
  void _neutralRun(
    SceneKit kit,
    Map<String, LanePoint> nodes,
    List<LaneEdge> edges,
    List<String> loads,
  ) {
    const nDb = 'nDb', nTop = 'nTop';
    const tracks = 2;
    final y = kit.runY + neutralLift;
    nodes[nDb] = LanePoint(kit.db.x - neutralShift, kit.db.y);
    nodes[nTop] = LanePoint(kit.db.x - neutralShift, y);
    edges
      ..add(const LaneEdge('db', nDb, tracks: tracks, away: LanePoint(0, 1)))
      ..add(const LaneEdge(nDb, nTop, tracks: tracks, away: LanePoint(1, 0)));
    final drops = [...loads]
      ..sort((a, b) => nodes[a]!.x.compareTo(nodes[b]!.x));
    var previous = nTop;
    for (final load in drops) {
      final n = 'n_$load';
      nodes[n] = LanePoint(nodes[load]!.x, y);
      edges
        ..add(
          LaneEdge(previous, n, tracks: tracks, away: const LanePoint(0, -1)),
        )
        ..add(LaneEdge(n, load, tracks: tracks, away: const LanePoint(1, 0)));
      previous = n;
    }
  }

  ArgumentError _unknown(SceneKit kit, String spot) =>
      ArgumentError('Scene ${kit.art} has no spot $spot');
}
