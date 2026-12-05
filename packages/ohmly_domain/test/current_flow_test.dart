import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

Fitting f(String id, FittingKind kind) =>
    Fitting(id: id, kind: kind, anchor: 'a_$id');
Wire w(String a, String b) => Wire.parse(a, b);
TerminalRef t(String s) => TerminalRef.parse(s);

const flow = CurrentFlow();

void main() {
  final fittings = [
    f('db', FittingKinds.db),
    f('s1', FittingKinds.switch1),
    f('lamp1', FittingKinds.lamp),
  ];
  final circuit = Wiring(
    placed: [w('db.P', 's1.A'), w('s1.B', 'lamp1.L'), w('lamp1.N', 'db.N')],
  );

  test('switch on: every wire on the loop carries current, phase side in', () {
    final live = flow.live(
      fittings: fittings,
      wiring: circuit,
      switchStates: {'s1': 1},
    );
    expect(live, {
      w('db.P', 's1.A'): t('db.P'),
      w('s1.B', 'lamp1.L'): t('s1.B'),
      w('lamp1.N', 'db.N'): t('lamp1.N'),
    });
  });

  test('switch off: nothing flows', () {
    expect(flow.live(fittings: fittings, wiring: circuit), isEmpty);
  });

  test('a dead-end wire on a live net does not glow', () {
    // A wire from phase to a spare switch screw: live, but no current.
    final spurFittings = [...fittings, f('s2', FittingKinds.switch1)];
    final deadEnd = Wiring(placed: [...circuit.placed, w('db.P', 's2.A')]);
    final live = flow.live(
      fittings: spurFittings,
      wiring: deadEnd,
      switchStates: {'s1': 1},
    );
    expect(live.containsKey(w('db.P', 's2.A')), isFalse);
    expect(live, hasLength(3));
  });

  test('a short trips the MCB: no wire glows', () {
    final short = Wiring(placed: [w('db.P', 's1.A'), w('s1.B', 'db.N')]);
    expect(
      flow.live(fittings: fittings, wiring: short, switchStates: {'s1': 1}),
      isEmpty,
    );
  });

  test('staircase: only the traveller in use carries current', () {
    final stair = [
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
    final live = flow.live(fittings: stair, wiring: wiring);
    expect(live, hasLength(4));
    final travellers = {w('s1.L1', 's2.L1'), w('s1.L2', 's2.L2')};
    expect(live.keys.toSet().intersection(travellers), hasLength(1));
  });

  test('parallel lamps split the current over both branches', () {
    final two = [
      f('db', FittingKinds.db),
      f('lamp1', FittingKinds.lamp),
      f('lamp2', FittingKinds.lamp),
    ];
    final wiring = Wiring(
      placed: [
        w('db.P', 'lamp1.L'),
        w('lamp1.L', 'lamp2.L'),
        w('lamp1.N', 'db.N'),
        w('lamp2.N', 'lamp1.N'),
      ],
    );
    final live = flow.live(fittings: two, wiring: wiring);
    expect(live, hasLength(4));
    expect(live[w('lamp1.L', 'lamp2.L')], t('lamp1.L'));
    expect(live[w('lamp2.N', 'lamp1.N')], t('lamp2.N'));
  });

  test('no DB is rejected', () {
    expect(
      () => flow.live(
        fittings: [f('lamp1', FittingKinds.lamp)],
        wiring: Wiring.empty,
      ),
      throwsArgumentError,
    );
  });
}
