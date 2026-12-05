import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

void main() {
  const tester = LevelHitTester();
  final level = Level(
    id: 'x',
    title: 'x',
    fittings: const [
      Fitting(id: 's1', kind: FittingKinds.switch1, anchor: 'a'),
    ],
    given: Wiring.empty,
    lanes: LaneMap(
      nodes: const {'s1': LanePoint(1, 1), 'n1': LanePoint(3, 1)},
      edges: const [LaneEdge('s1', 'n1', tracks: 2, away: LanePoint(0, -1))],
      ports: const {'a': 's1'},
    ),
    walk: Walk(
      kind: WalkKind.stairs,
      path: const [WalkPoint(LanePoint(1, 0.2)), WalkPoint(LanePoint(2, 0.2))],
    ),
  );
  const all = {...HitLayer.values};

  test('fittings come before the node they sit on', () {
    expect(
      tester.at(level, const LanePoint(1.05, 1), 0.1, layers: all),
      const FittingHit('s1'),
    );
    expect(
      tester.at(level, const LanePoint(1.05, 1), 0.1, layers: {HitLayer.nodes}),
      const NodeHit('s1'),
    );
  });

  test('a lane is hit anywhere along it', () {
    expect(
      tester.at(level, const LanePoint(2, 1.05), 0.1, layers: all),
      const LaneHit('s1', 'n1'),
    );
  });

  test('walk points, the nearest within reach', () {
    expect(
      tester.at(level, const LanePoint(1.9, 0.25), 0.2, layers: all),
      const WalkPointHit(1),
    );
  });

  test('nothing in reach', () {
    expect(
      tester.at(level, const LanePoint(2, 3), 0.1, layers: all),
      const NoHit(),
    );
    expect(
      tester.at(level, const LanePoint(1, 1), 0.1, layers: {HitLayer.walk}),
      const NoHit(),
    );
  });
}
