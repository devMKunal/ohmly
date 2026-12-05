import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

Fitting f(String id, FittingKind kind) =>
    Fitting(id: id, kind: kind, anchor: 'a_$id');
Wire w(String a, String b) => Wire.parse(a, b);

const runner = WalkRunner();

void main() {
  final fittings = [
    f('db', FittingKinds.db),
    f('s1', FittingKinds.switch2),
    f('s2', FittingKinds.switch2),
    f('lamp1', FittingKinds.lamp),
  ];
  final toggles = [
    ToggleCheck(load: 'lamp1', switches: ['s1', 's2']),
  ];
  // Up, back down without touching anything, up again: every position of
  // the two switches, each reached by one flip.
  final walk = Walk(
    kind: WalkKind.stairs,
    path: const [
      WalkPoint(LanePoint(0.3, 0.2)),
      WalkPoint(LanePoint(1, 0.2), flip: 's1'),
      WalkPoint(LanePoint(1, 2.6), flip: 's2'),
      WalkPoint(LanePoint(1, 0.2), flip: 's1'),
      WalkPoint(LanePoint(1, 2.6), flip: 's2'),
    ],
  );

  WalkReport run(Wiring wiring, {SafetyRule safety = SafetyRule.fail}) =>
      runner.run(
        fittings: fittings,
        wiring: wiring,
        walk: walk,
        toggles: toggles,
        safety: safety,
      );

  // Crossed travellers: the lamp starts off.
  final good = Wiring(
    placed: [
      w('db.P', 's1.C'),
      w('s1.L1', 's2.L2'),
      w('s1.L2', 's2.L1'),
      w('s2.C', 'lamp1.L'),
      w('lamp1.N', 'db.N'),
    ],
  );

  test('a correct staircase passes the start and all four flips', () {
    final report = run(good);
    expect(report.steps, hasLength(5));
    expect(report.passed, isTrue);
    expect(report.firstFailure, isNull);
    expect(
      [for (final s in report.steps) s.flipped],
      [null, 's1', 's2', 's1', 's2'],
    );
    expect([for (final s in report.steps) s.pathIndex], [0, 1, 2, 3, 4]);
    // The lamp follows the walker: on at the foot, off at the top.
    expect(
      [for (final s in report.steps) s.moment.result.isOn('lamp1')],
      [false, true, false, true, false],
    );
    expect(report.steps.first.moment.switches, {'s1': 0, 's2': 0});
    expect(report.steps.last.moment.switches, {'s1': 0, 's2': 0});
  });

  test('live current runs along the lit path only', () {
    final step = run(good).steps[1];
    expect(step.moment.live.keys, contains(w('db.P', 's1.C')));
    expect(step.moment.short, isEmpty);
  });

  test('one traveller missing: the walker stops on the second trip up', () {
    // One traveller: the lamp lights only with s1 on L2 and s2 on L1. A
    // single up-and-down trip never finds it; the second trip up does.
    final report = run(
      Wiring(
        placed: [
          w('db.P', 's1.C'),
          w('s1.L2', 's2.L1'),
          w('s2.C', 'lamp1.L'),
          w('lamp1.N', 'db.N'),
        ],
      ),
    );
    expect(report.passed, isFalse);
    final stop = report.steps[report.firstFailure!];
    expect(stop.flipped, 's1');
    expect(stop.index, 3);
    expect(stop.wrongLoads, ['lamp1']);
    expect(stop.expect['lamp1'], ExpectedLoad.on);
  });

  test('a short trips the MCB at the flip that closes it', () {
    // s1.L2 back to N: flipping s1 joins P to N through the switch.
    final report = run(
      Wiring(
        placed: [
          w('db.P', 's1.C'),
          w('s1.L1', 's2.L2'),
          w('s1.L2', 'db.N'),
          w('s2.C', 'lamp1.L'),
          w('lamp1.N', 'db.N'),
        ],
      ),
    );
    final stop = report.steps[report.firstFailure!];
    expect(stop.index, 1);
    expect(stop.mcbTripped, isTrue);
    expect(stop.moment.live, isEmpty);
    expect(stop.moment.short, [w('db.P', 's1.C'), w('db.N', 's1.L2')]);
    expect(stop.moment.result.isOn('lamp1'), isFalse);
  });

  test('a switch on the neutral fails on fail levels, warns elsewhere', () {
    final neutral = Wiring(
      placed: [
        w('db.N', 's1.C'),
        w('s1.L1', 's2.L1'),
        w('s1.L2', 's2.L2'),
        w('s2.C', 'lamp1.N'),
        w('lamp1.L', 'db.P'),
      ],
    );
    expect(run(neutral).firstFailure, 1);
    expect(run(neutral).steps[1].unsafe, isTrue);
    expect(run(neutral, safety: SafetyRule.warn).passed, isTrue);
  });

  test('scenario cases set what the loads must do at matching steps', () {
    final one = [
      f('db', FittingKinds.db),
      f('s1', FittingKinds.switch1),
      f('lamp1', FittingKinds.lamp),
    ];
    final report = runner.run(
      fittings: one,
      wiring: Wiring(
        placed: [w('db.P', 's1.A'), w('s1.B', 'lamp1.L'), w('lamp1.N', 'db.N')],
      ),
      walk: Walk(
        kind: WalkKind.corridor,
        path: const [
          WalkPoint(LanePoint(0, 0)),
          WalkPoint(LanePoint(1, 0), flip: 's1'),
        ],
      ),
      scenarios: [
        const Scenario(
          switches: {'s1': 0},
          expect: {'lamp1': ExpectedLoad.off},
        ),
        const Scenario(
          switches: {'s1': 1},
          expect: {'lamp1': ExpectedLoad.bright},
        ),
      ],
    );
    expect(report.passed, isTrue);
    expect(report.steps[1].expect, {'lamp1': ExpectedLoad.bright});
  });

  test('flipping a fitting that is not a switch is an error', () {
    expect(
      () => runner.run(
        fittings: fittings,
        wiring: good,
        walk: Walk(
          kind: WalkKind.stairs,
          path: const [
            WalkPoint(LanePoint(0, 0)),
            WalkPoint(LanePoint(1, 0), flip: 'lamp1'),
          ],
        ),
      ),
      throwsArgumentError,
    );
  });

  group('Walk', () {
    test('steps are the stops in order', () {
      expect(walk.steps, ['s1', 's2', 's1', 's2']);
    });

    test('must start at a door', () {
      expect(
        () => Walk(
          kind: WalkKind.stairs,
          path: const [WalkPoint(LanePoint(0, 0), flip: 's1')],
        ),
        throwsArgumentError,
      );
      expect(
        () => Walk(kind: WalkKind.stairs, path: const []),
        throwsArgumentError,
      );
    });

    test('kind parses level-file names', () {
      expect(WalkKind.parse('godown'), WalkKind.godown);
      expect(() => WalkKind.parse('lift'), throwsFormatException);
    });
  });

  group('ShortPath', () {
    test('finds no short in a sound room', () {
      expect(const ShortPath().find(fittings: fittings, wiring: good), isEmpty);
    });

    test('a wire straight from P to N is the whole short', () {
      expect(
        const ShortPath().find(
          fittings: fittings,
          wiring: Wiring(placed: [w('db.P', 'db.N')]),
        ),
        [w('db.P', 'db.N')],
      );
    });

    test('a short never runs through a lamp', () {
      expect(
        const ShortPath().find(
          fittings: fittings,
          wiring: Wiring(placed: [w('db.P', 'lamp1.L'), w('lamp1.N', 'db.N')]),
        ),
        isEmpty,
      );
    });
  });
}
