import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

Fitting f(String id, FittingKind kind) =>
    Fitting(id: id, kind: kind, anchor: 'a_$id');
Wire w(String a, String b) => Wire.parse(a, b);
TerminalRef t(String s) => TerminalRef.parse(s);

/// Is the lamp's L screw on phase and its N screw on neutral?
bool lampLive(CircuitGraph g, String lamp) =>
    g.connected(t('db.P'), t('$lamp.L')) &&
    g.connected(t('db.N'), t('$lamp.N'));

void main() {
  group('Practical A: one lamp, one SP switch', () {
    final fittings = [
      f('db', FittingKinds.db),
      f('s1', FittingKinds.switch1),
      f('lamp1', FittingKinds.lamp),
    ];
    final wiring = Wiring(
      placed: [w('db.P', 's1.A'), w('s1.B', 'lamp1.L'), w('lamp1.N', 'db.N')],
    );

    test('switch off: lamp disconnected from phase', () {
      final g = CircuitGraph.build(fittings: fittings, wiring: wiring);
      expect(lampLive(g, 'lamp1'), isFalse);
      expect(g.connected(t('db.P'), t('db.N')), isFalse);
    });

    test('switch on: lamp between phase and neutral', () {
      final g = CircuitGraph.build(
        fittings: fittings,
        wiring: wiring,
        switchStates: {'s1': 1},
      );
      expect(lampLive(g, 'lamp1'), isTrue);
    });

    test('a broken joint stops the lamp (fault levels)', () {
      final g = CircuitGraph.build(
        fittings: fittings,
        wiring: wiring,
        switchStates: {'s1': 1},
        broken: {w('s1.B', 'lamp1.L')},
      );
      expect(lampLive(g, 'lamp1'), isFalse);
    });
  });

  group('Practical C: staircase, two 2-way switches', () {
    final fittings = [
      f('db', FittingKinds.db),
      f('s1', FittingKinds.switch2),
      f('s2', FittingKinds.switch2),
      f('lamp1', FittingKinds.lamp),
    ];
    final wiring = Wiring(
      placed: [
        w('db.P', 's1.C'),
        w('s1.L1', 's2.L1'),
        w('s1.L2', 's2.L2'),
        w('s2.C', 'lamp1.L'),
        w('lamp1.N', 'db.N'),
      ],
    );

    // Same truth table as the design doc's c06_l04 example.
    final cases = {(0, 0): true, (1, 0): false, (1, 1): true, (0, 1): false};
    cases.forEach((states, on) {
      test('s1=${states.$1} s2=${states.$2} -> ${on ? 'on' : 'off'}', () {
        final g = CircuitGraph.build(
          fittings: fittings,
          wiring: wiring,
          switchStates: {'s1': states.$1, 's2': states.$2},
        );
        expect(lampLive(g, 'lamp1'), on);
      });
    });
  });

  group('Practical D: corridor with an intermediate switch', () {
    final fittings = [
      f('db', FittingKinds.db),
      f('s1', FittingKinds.switch2),
      f('m', FittingKinds.intermediate),
      f('s2', FittingKinds.switch2),
      f('lamp1', FittingKinds.lamp),
    ];
    final wiring = Wiring(
      placed: [
        w('db.P', 's1.C'),
        w('s1.L1', 'm.A1'),
        w('s1.L2', 'm.A2'),
        w('m.B1', 's2.L1'),
        w('m.B2', 's2.L2'),
        w('s2.C', 'lamp1.L'),
        w('lamp1.N', 'db.N'),
      ],
    );

    test('flipping any one switch always toggles the lamp', () {
      bool on(int a, int b, int c) => lampLive(
        CircuitGraph.build(
          fittings: fittings,
          wiring: wiring,
          switchStates: {'s1': a, 'm': b, 's2': c},
        ),
        'lamp1',
      );
      for (var a = 0; a < 2; a++) {
        for (var b = 0; b < 2; b++) {
          for (var c = 0; c < 2; c++) {
            expect(on(1 - a, b, c), isNot(on(a, b, c)));
            expect(on(a, 1 - b, c), isNot(on(a, b, c)));
            expect(on(a, b, 1 - c), isNot(on(a, b, c)));
          }
        }
      }
    });
  });

  group('Short circuit', () {
    test('switch straight across P and N joins them when on', () {
      final fittings = [
        f('db', FittingKinds.db),
        f('s1', FittingKinds.switch1),
      ];
      final wiring = Wiring(placed: [w('db.P', 's1.A'), w('s1.B', 'db.N')]);
      expect(
        CircuitGraph.build(
          fittings: fittings,
          wiring: wiring,
        ).connected(t('db.P'), t('db.N')),
        isFalse,
      );
      expect(
        CircuitGraph.build(
          fittings: fittings,
          wiring: wiring,
          switchStates: {'s1': 1},
        ).connected(t('db.P'), t('db.N')),
        isTrue,
      );
    });
  });

  group('Junction and jumper', () {
    test('a junction joins all three terminals', () {
      final fittings = [
        f('db', FittingKinds.db),
        f('j', FittingKinds.junction),
        f('lamp1', FittingKinds.lamp),
        f('lamp2', FittingKinds.lamp),
      ];
      final wiring = Wiring(
        placed: [
          w('db.P', 'j.T1'),
          w('j.T2', 'lamp1.L'),
          w('j.T3', 'lamp2.L'),
          w('lamp1.N', 'db.N'),
          w('lamp2.N', 'db.N'),
        ],
      );
      final g = CircuitGraph.build(fittings: fittings, wiring: wiring);
      expect(lampLive(g, 'lamp1') && lampLive(g, 'lamp2'), isTrue);
    });

    test('a jumper inside one box conducts like any wire', () {
      final fittings = [
        f('db', FittingKinds.db),
        f('sa', FittingKinds.switch1),
        f('sb', FittingKinds.switch1),
      ];
      // A jumper is a normal wire with both ends in one box; across a
      // switch's own screws it bypasses the switch.
      final jumper = w('sa.A', 'sa.B');
      expect(jumper.isJumper, isTrue);
      final g = CircuitGraph.build(
        fittings: fittings,
        wiring: Wiring(placed: [w('db.P', 'sa.A'), jumper]),
      );
      expect(g.connected(t('db.P'), t('sa.B')), isTrue);
    });
  });

  group('Bad input', () {
    final fittings = [f('db', FittingKinds.db), f('lamp1', FittingKinds.lamp)];

    test('wire to an unknown fitting or terminal throws', () {
      expect(
        () => CircuitGraph.build(
          fittings: fittings,
          wiring: Wiring(placed: [w('db.P', 'x.L')]),
        ),
        throwsArgumentError,
      );
      expect(
        () => CircuitGraph.build(
          fittings: fittings,
          wiring: Wiring(placed: [w('db.P', 'lamp1.Q')]),
        ),
        throwsArgumentError,
      );
    });

    test('duplicate fitting ids and unknown switch ids throw', () {
      expect(
        () => CircuitGraph.build(
          fittings: [...fittings, f('db', FittingKinds.db)],
          wiring: Wiring.empty,
        ),
        throwsArgumentError,
      );
      expect(
        () => CircuitGraph.build(
          fittings: fittings,
          wiring: Wiring.empty,
          switchStates: {'s9': 1},
        ),
        throwsArgumentError,
      );
    });

    test('component ids are deterministic', () {
      final wiring = Wiring(placed: [w('db.P', 'lamp1.L')]);
      final a = CircuitGraph.build(fittings: fittings, wiring: wiring);
      final b = CircuitGraph.build(fittings: fittings, wiring: wiring);
      expect(a.componentOf(t('lamp1.N')), b.componentOf(t('lamp1.N')));
      expect(a.componentCount, 3);
      expect(a.componentMembers(t('db.P')), [t('db.P'), t('lamp1.L')]);
    });
  });
}
