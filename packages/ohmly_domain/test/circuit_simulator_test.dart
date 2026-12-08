import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

Fitting f(String id, FittingKind kind) =>
    Fitting(id: id, kind: kind, anchor: 'a_$id');
Wire w(String a, String b) => Wire.parse(a, b);

const sim = CircuitSimulator();

void main() {
  final db = f('db', FittingKinds.db);

  group('one lamp, one SP switch', () {
    final fittings = [
      db,
      f('s1', FittingKinds.switch1),
      f('lamp1', FittingKinds.lamp),
    ];

    test('switch on phase: bright when on, off and safe when off', () {
      final wiring = Wiring(
        placed: [w('db.P', 's1.A'), w('s1.B', 'lamp1.L'), w('lamp1.N', 'db.N')],
      );
      final on = sim.simulate(
        fittings: fittings,
        wiring: wiring,
        switchStates: {'s1': 1},
      );
      expect(on.loads['lamp1'], LoadState.bright);
      expect(on.voltages['lamp1'], closeTo(1, 1e-9));
      final off = sim.simulate(fittings: fittings, wiring: wiring);
      expect(off.loads['lamp1'], LoadState.off);
      expect(off.warnings, isEmpty);
    });

    test(
      'switch on neutral: works, but the lamp holder stays live when off',
      () {
        final wiring = Wiring(
          placed: [
            w('db.P', 'lamp1.L'),
            w('lamp1.N', 's1.A'),
            w('s1.B', 'db.N'),
          ],
        );
        final on = sim.simulate(
          fittings: fittings,
          wiring: wiring,
          switchStates: {'s1': 1},
        );
        expect(on.loads['lamp1'], LoadState.bright);
        expect(on.warnings, isEmpty);
        final off = sim.simulate(fittings: fittings, wiring: wiring);
        expect(off.loads['lamp1'], LoadState.off);
        expect(off.warnings, [const SwitchOnNeutral('lamp1')]);
      },
    );

    test('L and N swapped at the lamp: lights, but flagged every time', () {
      final wiring = Wiring(
        placed: [w('db.P', 's1.A'), w('s1.B', 'lamp1.N'), w('lamp1.L', 'db.N')],
      );
      for (final s in [0, 1]) {
        final r = sim.simulate(
          fittings: fittings,
          wiring: wiring,
          switchStates: {'s1': s},
        );
        expect(r.loads['lamp1'], s == 1 ? LoadState.bright : LoadState.off);
        expect(r.warnings, [const LampPolaritySwapped('lamp1')]);
      }
    });

    test('switch straight across the supply trips the MCB', () {
      final wiring = Wiring(placed: [w('db.P', 's1.A'), w('s1.B', 'db.N')]);
      final r = sim.simulate(
        fittings: fittings,
        wiring: wiring,
        switchStates: {'s1': 1},
      );
      expect(r.mcbTripped, isTrue);
      expect(r.isOn('lamp1'), isFalse);
      expect(
        sim.simulate(fittings: fittings, wiring: wiring).mcbTripped,
        isFalse,
      );
    });

    test('nothing wired: lamp off, no warnings, no trip', () {
      final r = sim.simulate(fittings: fittings, wiring: Wiring.empty);
      expect(r.mcbTripped, isFalse);
      expect(r.loads, {'lamp1': LoadState.off});
      expect(r.warnings, isEmpty);
    });
  });

  group('Chapter 4: series vs parallel', () {
    final fittings = [
      db,
      f('lamp1', FittingKinds.lamp),
      f('lamp2', FittingKinds.lamp),
    ];

    test('two lamps in series are both dim', () {
      final wiring = Wiring(
        placed: [
          w('db.P', 'lamp1.L'),
          w('lamp1.N', 'lamp2.L'),
          w('lamp2.N', 'db.N'),
        ],
      );
      final r = sim.simulate(fittings: fittings, wiring: wiring);
      expect(r.loads, {'lamp1': LoadState.dim, 'lamp2': LoadState.dim});
      expect(r.voltages['lamp1'], closeTo(0.5, 1e-9));
    });

    test('two lamps in parallel are both bright', () {
      final wiring = Wiring(
        placed: [
          w('db.P', 'lamp1.L'),
          w('db.P', 'lamp2.L'),
          w('lamp1.N', 'db.N'),
          w('lamp2.N', 'db.N'),
        ],
      );
      final r = sim.simulate(fittings: fittings, wiring: wiring);
      expect(r.loads, {'lamp1': LoadState.bright, 'lamp2': LoadState.bright});
    });

    test('a broken joint in series turns both off', () {
      final wiring = Wiring(
        placed: [
          w('db.P', 'lamp1.L'),
          w('lamp1.N', 'lamp2.L'),
          w('lamp2.N', 'db.N'),
        ],
      );
      final r = sim.simulate(
        fittings: fittings,
        wiring: wiring,
        broken: {w('lamp1.N', 'lamp2.L')},
      );
      expect(r.isOn('lamp1') || r.isOn('lamp2'), isFalse);
      // lamp1 still has phase on L with nowhere to go: holder live. The
      // room has no switch, so it is an open circuit, not a switch fault.
      expect(r.warnings, [const LiveHolderOpenCircuit('lamp1')]);
    });
  });

  group('fan and plugged socket are loads too', () {
    test('fan spins, empty socket draws nothing', () {
      final fittings = [
        db,
        f('fan1', FittingKinds.fan),
        f('sk', FittingKinds.socket),
      ];
      final wiring = Wiring(
        placed: [
          w('db.P', 'fan1.L'),
          w('fan1.N', 'db.N'),
          w('db.P', 'sk.L'),
          w('sk.N', 'db.N'),
        ],
      );
      final r = sim.simulate(fittings: fittings, wiring: wiring);
      expect(r.loads, {'fan1': LoadState.bright});
    });
  });

  group('staircase truth table through the simulator', () {
    final fittings = [
      db,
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

    for (final (a, b, on) in [
      (0, 0, true),
      (1, 0, false),
      (1, 1, true),
      (0, 1, false),
    ]) {
      test('s1=$a s2=$b', () {
        final r = sim.simulate(
          fittings: fittings,
          wiring: wiring,
          switchStates: {'s1': a, 's2': b},
        );
        expect(r.isOn('lamp1'), on);
        expect(r.warnings, isEmpty);
      });
    }
  });

  test('results compare by value', () {
    final fittings = [db, f('lamp1', FittingKinds.lamp)];
    final wiring = Wiring(placed: [w('db.P', 'lamp1.L'), w('lamp1.N', 'db.N')]);
    expect(
      sim.simulate(fittings: fittings, wiring: wiring),
      sim.simulate(fittings: fittings, wiring: wiring),
    );
  });

  test('a room without exactly one DB is rejected', () {
    expect(
      () => sim.simulate(
        fittings: [f('lamp1', FittingKinds.lamp)],
        wiring: Wiring.empty,
      ),
      throwsArgumentError,
    );
  });
}
