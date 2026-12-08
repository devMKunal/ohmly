import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:test/test.dart';

final kit = SceneKit(
  art: 'room',
  width: 4,
  height: 3.4,
  db: const LanePoint(0.4, 2.24),
  runY: 3,
  switchY: 1.49,
  ceiling: {'lamp_spot': 2.5, 'jb_spot': 1.2},
  wall: {'switch_spot': 1.8},
);

const fittings = [
  Fitting(id: 'db', kind: FittingKinds.db, anchor: SceneKit.dbAnchor),
  Fitting(id: 'lamp1', kind: FittingKinds.lamp, anchor: 'lamp_spot'),
  Fitting(id: 's1', kind: FittingKinds.switch1, anchor: 'switch_spot'),
  Fitting(id: 'jb1', kind: FittingKinds.junction, anchor: 'jb_spot'),
];

void main() {
  const planner = WallLanePlanner();

  test('a DB riser, one ceiling run left to right, a drop per switch', () {
    final map = planner.plan(kit, fittings);
    expect(map.nodes['db'], const LanePoint(0.4, 2.24));
    expect(map.nodes['dbTop'], const LanePoint(0.4, 3));
    expect(map.nodes['switch_spot'], const LanePoint(1.8, 1.49));
    expect(map.nodes['switch_spotTop'], const LanePoint(1.8, 3));
    expect(map.nodes['lamp_spot'], const LanePoint(2.5, 3));
    final run = [
      for (final e in map.edges)
        if (e.away == const LanePoint(0, -1)) '${e.a}-${e.b}',
    ];
    expect(run, [
      'dbTop-jb_spot',
      'jb_spot-switch_spotTop',
      'switch_spotTop-lamp_spot',
    ]);
    expect(map.ports, {
      SceneKit.dbAnchor: 'db',
      'lamp_spot': 'lamp_spot',
      'switch_spot': 'switch_spot',
      'jb_spot': 'jb_spot',
    });
    expect(map.edgeBetween('switch_spot', 'switch_spotTop').tracks, 8);
  });

  test('variants try every riser and drop side, then a neutral run', () {
    final all = planner.variants(kit, fittings).toList();
    expect(all, hasLength(2 * 2 * 2));
    expect(all.first.nodes.containsKey('nTop'), isFalse);
    expect(all.last.nodes.containsKey('nTop'), isTrue);
    final drops = {
      for (final m in all) m.edgeBetween('switch_spot', 'switch_spotTop').away,
    };
    expect(drops, {const LanePoint(1, 0), const LanePoint(-1, 0)});
  });

  test('the neutral run drops into every ceiling load, not junctions', () {
    final map = planner.plan(kit, fittings, ownNeutral: true);
    expect(map.nodes['n_lamp_spot'], const LanePoint(2.5, 3.1));
    expect(map.nodes.containsKey('n_jb_spot'), isFalse);
    expect(map.edgeBetween('n_lamp_spot', 'lamp_spot').tracks, 2);
  });

  test('two fittings on one point of the run are refused', () {
    final crowded = SceneKit(
      art: 'room',
      width: 4,
      height: 3.4,
      db: const LanePoint(0.4, 2.24),
      runY: 3,
      switchY: 1.49,
      ceiling: {'lamp_spot': 1.8},
      wall: {'switch_spot': 1.8},
    );
    expect(
      () => planner.plan(crowded, [fittings[0], fittings[1], fittings[2]]),
      throwsArgumentError,
    );
  });
}
