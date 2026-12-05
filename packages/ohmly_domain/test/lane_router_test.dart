import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

const right = LanePoint(1, 0);
const up = LanePoint(0, 1);
const down = LanePoint(0, -1);

/// A stairwell wall (metres): a main riser beside the fittings, and a
/// separate neutral riser further out, as on the design's level screen.
LaneMap stairwell({bool neutralRiser = true}) => LaneMap(
  nodes: {
    'a1': const LanePoint(0.3, 1.25),
    'a2': const LanePoint(0.3, 1.6),
    'a3': const LanePoint(0.3, 4.25),
    'a4': const LanePoint(0.3, 5.6),
    'c1': const LanePoint(2.6, 5.6),
    if (neutralRiser) ...{
      'n2': const LanePoint(0.1, 1.6),
      'n4': const LanePoint(0.1, 5.8),
      'n5': const LanePoint(2.6, 5.8),
    },
  },
  edges: [
    const LaneEdge('a1', 'a2', tracks: 4, away: right),
    const LaneEdge('a2', 'a3', tracks: 4, away: right),
    const LaneEdge('a3', 'a4', tracks: 4, away: right),
    const LaneEdge('a4', 'c1', tracks: 4, away: down),
    if (neutralRiser) ...[
      const LaneEdge('a2', 'n2', tracks: 2, away: up),
      const LaneEdge('n2', 'n4', tracks: 2, away: right),
      const LaneEdge('n4', 'n5', tracks: 2, away: down),
      const LaneEdge('n5', 'c1', tracks: 2, away: right),
    ],
  ],
  ports: {'wall_s1': 'a1', 'wall_db': 'a2', 'wall_s2': 'a3', 'ceiling': 'c1'},
);

final fittings = [
  const Fitting(id: 'db', kind: FittingKinds.db, anchor: 'wall_db'),
  const Fitting(id: 's1', kind: FittingKinds.switch2, anchor: 'wall_s1'),
  const Fitting(id: 's2', kind: FittingKinds.switch2, anchor: 'wall_s2'),
  const Fitting(id: 'lamp1', kind: FittingKinds.lamp, anchor: 'ceiling'),
];

Wiring staircase({bool crossed = false}) => Wiring(
  placed: [
    Wire.parse('db.P', 's1.C'),
    Wire.parse('s1.L1', crossed ? 's2.L2' : 's2.L1'),
    Wire.parse('s1.L2', crossed ? 's2.L1' : 's2.L2'),
    Wire.parse('s2.C', 'lamp1.L'),
    Wire.parse('lamp1.N', 'db.N'),
  ],
);

void main() {
  const router = LaneRouter();

  RouteLaidOut lay(LaneMap map, Wiring wiring) =>
      router.route(map: map, fittings: fittings, wiring: wiring)
          as RouteLaidOut;

  group('staircase level', () {
    for (final crossed in [false, true]) {
      test('lays all 5 wires with no crossing (crossed: $crossed)', () {
        final map = stairwell();
        final out = lay(map, staircase(crossed: crossed));
        expect(out.routes, hasLength(5));
        expect(LaneGeometry(map, spacing: 0.05).crossings(out.routes), 0);
      });
    }

    test('the neutral takes its own riser to stay clear', () {
      final out = lay(stairwell(), staircase());
      final neutral = out.routes.singleWhere(
        (r) => r.wire == Wire.parse('lamp1.N', 'db.N'),
      );
      expect(neutral.nodes, containsAll(['n2', 'n4', 'n5']));
    });

    test('with only one riser the crossing is reported, not hidden', () {
      final map = stairwell(neutralRiser: false);
      final out = lay(map, staircase());
      expect(
        LaneGeometry(map, spacing: 0.05).crossings(out.routes),
        greaterThan(0),
      );
    });

    test('no two wires share a track on any lane', () {
      final map = stairwell();
      final out = lay(map, staircase());
      final taken = <String>{};
      for (final r in out.routes) {
        for (var i = 0; i + 1 < r.nodes.length; i++) {
          final lane = map.edgeBetween(r.nodes[i], r.nodes[i + 1]);
          expect(taken.add('${lane.a}-${lane.b}#${r.track}'), isTrue);
        }
      }
    });

    test('same input, same layout', () {
      final a = lay(stairwell(), staircase());
      final b = lay(stairwell(), staircase());
      expect(
        [for (final r in a.routes) '${r.wire} ${r.nodes} ${r.track}'],
        [for (final r in b.routes) '${r.wire} ${r.nodes} ${r.track}'],
      );
    });
  });

  test('jumpers are not routed', () {
    final out = lay(stairwell(), Wiring(placed: [Wire.parse('s1.L1', 's1.C')]));
    expect(out.routes, isEmpty);
    expect(out.jumpers, [Wire.parse('s1.L1', 's1.C')]);
  });

  test('a full lane fails with laneFull', () {
    final narrow = LaneMap(
      nodes: {'p': const LanePoint(0, 0), 'q': const LanePoint(1, 0)},
      edges: [const LaneEdge('p', 'q', tracks: 1, away: up)],
      ports: {'wall_db': 'p', 'wall_s1': 'q'},
    );
    final r = router.route(
      map: narrow,
      fittings: fittings,
      wiring: Wiring(
        placed: [Wire.parse('db.P', 's1.C'), Wire.parse('db.N', 's1.L1')],
      ),
    );
    expect(
      r,
      isA<RouteFailed>().having(
        (f) => f.reason,
        'reason',
        RouteFailure.laneFull,
      ),
    );
  });

  test('unjoined ports fail with noPath; a missing port with noPort', () {
    final apart = LaneMap(
      nodes: {'p': const LanePoint(0, 0), 'q': const LanePoint(1, 0)},
      edges: const [],
      ports: {'wall_db': 'p', 'wall_s1': 'q'},
    );
    RouteFailure? fail(Wire w) => (router.route(
      map: apart,
      fittings: fittings,
      wiring: Wiring(placed: [w]),
    ) as RouteFailed).reason;
    expect(fail(Wire.parse('db.P', 's1.C')), RouteFailure.noPath);
    expect(fail(Wire.parse('db.P', 's2.C')), RouteFailure.noPort);
  });

  test('a lane map rejects unknown nodes and zero tracks', () {
    expect(
      () => LaneMap(
        nodes: {'p': const LanePoint(0, 0)},
        edges: [const LaneEdge('p', 'x', tracks: 1, away: up)],
        ports: const {},
      ),
      throwsArgumentError,
    );
    expect(
      () => LaneMap(
        nodes: {'p': const LanePoint(0, 0), 'q': const LanePoint(1, 0)},
        edges: [const LaneEdge('p', 'q', tracks: 0, away: up)],
        ports: const {},
      ),
      throwsArgumentError,
    );
  });

  group('geometry', () {
    test('tracks turn a corner on the inside line', () {
      final map = LaneMap(
        nodes: {
          'p': const LanePoint(0, 0),
          'q': const LanePoint(0, 2),
          'r': const LanePoint(2, 2),
        },
        edges: [
          const LaneEdge('p', 'q', tracks: 2, away: right),
          const LaneEdge('q', 'r', tracks: 2, away: down),
        ],
        ports: const {},
      );
      final line = LaneGeometry(map, spacing: 0.1).polyline(
        RoutedWire(
          wire: Wire.parse('a.X', 'b.Y'),
          nodes: const ['p', 'q', 'r'],
          track: 1,
        ),
      );
      LanePoint round(LanePoint p) =>
          LanePoint((p.x * 1e9).round() / 1e9, (p.y * 1e9).round() / 1e9);
      expect(line.map(round), [
        const LanePoint(0, 0),
        const LanePoint(0.2, 0),
        const LanePoint(0.2, 1.8),
        const LanePoint(2, 1.8),
        const LanePoint(2, 2),
      ]);
    });

    test('meet: crossing, side-on touch, end-to-end and parallel', () {
      const o = LanePoint(0, 0);
      expect(
        LaneGeometry.meet(
          o,
          const LanePoint(2, 2),
          const LanePoint(0, 2),
          const LanePoint(2, 0),
        ),
        const LanePoint(1, 1),
      );
      expect(
        LaneGeometry.meet(
          o,
          const LanePoint(2, 0),
          const LanePoint(1, 0),
          const LanePoint(1, 1),
        ),
        const LanePoint(1, 0),
      );
      expect(
        LaneGeometry.meet(
          o,
          const LanePoint(1, 0),
          const LanePoint(1, 0),
          const LanePoint(1, 1),
        ),
        isNull,
      );
      expect(
        LaneGeometry.meet(
          o,
          const LanePoint(1, 0),
          const LanePoint(0, 1),
          const LanePoint(1, 1),
        ),
        isNull,
      );
    });
  });
}
