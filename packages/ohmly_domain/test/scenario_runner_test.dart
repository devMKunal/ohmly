import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

Fitting f(String id, FittingKind kind) =>
    Fitting(id: id, kind: kind, anchor: 'a_$id');
Wire w(String a, String b) => Wire.parse(a, b);

const runner = ScenarioRunner();

void main() {
  group('staircase level (design doc c06_l04)', () {
    final fittings = [
      f('db', FittingKinds.db),
      f('s1', FittingKinds.switch2),
      f('s2', FittingKinds.switch2),
      f('lamp1', FittingKinds.lamp),
    ];
    // The doc's truth table: lamp on when the switches differ.
    final scenarios = [
      for (final (a, b, on) in [
        (0, 0, false),
        (1, 0, true),
        (1, 1, false),
        (0, 1, true),
      ])
        Scenario(
          switches: {'s1': a, 's2': b},
          expect: {'lamp1': on ? ExpectedLoad.on : ExpectedLoad.off},
        ),
    ];

    test('crossed travellers match the doc and pass all 4 cases', () {
      final wiring = Wiring(
        placed: [
          w('db.P', 's1.C'),
          w('s1.L1', 's2.L2'),
          w('s1.L2', 's2.L1'),
          w('s2.C', 'lamp1.L'),
          w('lamp1.N', 'db.N'),
        ],
      );
      final report = runner.run(
        fittings: fittings,
        wiring: wiring,
        scenarios: scenarios,
      );
      expect(report.passed, isTrue);
      expect(report.passedCount, 4);
    });

    test('straight travellers invert the table: all 4 cases fail', () {
      final wiring = Wiring(
        placed: [
          w('db.P', 's1.C'),
          w('s1.L1', 's2.L1'),
          w('s1.L2', 's2.L2'),
          w('s2.C', 'lamp1.L'),
          w('lamp1.N', 'db.N'),
        ],
      );
      final report = runner.run(
        fittings: fittings,
        wiring: wiring,
        scenarios: scenarios,
      );
      expect(report.passed, isFalse);
      expect(report.passedCount, 0);
      expect(report.cases.first.wrongLoads, ['lamp1']);
    });

    test('nothing wired fails the on cases only', () {
      final report = runner.run(
        fittings: fittings,
        wiring: Wiring.empty,
        scenarios: scenarios,
      );
      expect(
        [for (final c in report.cases) c.passed],
        [true, false, true, false],
      );
    });
  });

  group('safety rule', () {
    final fittings = [
      f('db', FittingKinds.db),
      f('s1', FittingKinds.switch1),
      f('lamp1', FittingKinds.lamp),
    ];
    final onNeutral = Wiring(
      placed: [w('db.P', 'lamp1.L'), w('lamp1.N', 's1.A'), w('s1.B', 'db.N')],
    );
    const scenarios = [
      Scenario(switches: {'s1': 0}, expect: {'lamp1': ExpectedLoad.off}),
      Scenario(switches: {'s1': 1}, expect: {'lamp1': ExpectedLoad.on}),
    ];

    test('warn: switch on neutral still passes', () {
      final r = runner.run(
        fittings: fittings,
        wiring: onNeutral,
        scenarios: scenarios,
      );
      expect(r.passed, isTrue);
      expect(r.cases.first.result.warnings, isNotEmpty);
    });

    test('fail: switch on neutral fails the off case', () {
      final r = runner.run(
        fittings: fittings,
        wiring: onNeutral,
        scenarios: scenarios,
        safety: SafetyRule.fail,
      );
      expect(r.passed, isFalse);
      expect(r.cases.first.unsafe, isTrue);
      expect(r.cases.last.passed, isTrue);
    });
  });

  test('an MCB trip fails the case even if it expected off', () {
    final fittings = [
      f('db', FittingKinds.db),
      f('s1', FittingKinds.switch1),
      f('lamp1', FittingKinds.lamp),
    ];
    final wiring = Wiring(placed: [w('db.P', 's1.A'), w('s1.B', 'db.N')]);
    final r = runner.run(
      fittings: fittings,
      wiring: wiring,
      scenarios: const [
        Scenario(switches: {'s1': 1}, expect: {'lamp1': ExpectedLoad.off}),
      ],
    );
    expect(r.passed, isFalse);
  });

  test('dim and bright expectations (Chapter 4)', () {
    final fittings = [
      f('db', FittingKinds.db),
      f('lamp1', FittingKinds.lamp),
      f('lamp2', FittingKinds.lamp),
    ];
    final series = Wiring(
      placed: [
        w('db.P', 'lamp1.L'),
        w('lamp1.N', 'lamp2.L'),
        w('lamp2.N', 'db.N'),
      ],
    );
    Scenario expectBoth(ExpectedLoad e) =>
        Scenario(switches: const {}, expect: {'lamp1': e, 'lamp2': e});
    expect(
      runner
          .run(
            fittings: fittings,
            wiring: series,
            scenarios: [expectBoth(ExpectedLoad.dim)],
          )
          .passed,
      isTrue,
    );
    expect(
      runner
          .run(
            fittings: fittings,
            wiring: series,
            scenarios: [expectBoth(ExpectedLoad.bright)],
          )
          .passed,
      isFalse,
    );
  });

  test('no scenarios is never a pass', () {
    expect(const TestReport([]).passed, isFalse);
  });

  test('an expectation for an unknown fitting throws', () {
    expect(
      () => runner.run(
        fittings: [f('db', FittingKinds.db)],
        wiring: Wiring.empty,
        scenarios: const [
          Scenario(switches: {}, expect: {'lamp9': ExpectedLoad.on}),
        ],
      ),
      throwsArgumentError,
    );
  });

  group('parsing', () {
    test('ExpectedLoad and SafetyRule parse level values', () {
      expect(ExpectedLoad.parse('dim'), ExpectedLoad.dim);
      expect(SafetyRule.parse('fail'), SafetyRule.fail);
      expect(() => ExpectedLoad.parse('glow'), throwsFormatException);
      expect(() => SafetyRule.parse('maybe'), throwsFormatException);
    });
  });
}
