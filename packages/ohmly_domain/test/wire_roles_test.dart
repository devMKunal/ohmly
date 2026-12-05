import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

void main() {
  final fittings = [
    const Fitting(id: 'db', kind: FittingKinds.db, anchor: 'a'),
    const Fitting(id: 's1', kind: FittingKinds.switch1, anchor: 'b'),
    const Fitting(id: 'lamp1', kind: FittingKinds.lamp, anchor: 'c'),
  ];
  Wire w(String a, String b) => Wire.parse(a, b);

  test('normal wiring: feed and switched wire phase, return neutral', () {
    final roles = wireRoles(fittings, [
      w('db.P', 's1.A'),
      w('s1.B', 'lamp1.L'),
      w('lamp1.N', 'db.N'),
    ]);
    expect(roles[w('db.P', 's1.A')], WireRole.phase);
    expect(roles[w('s1.B', 'lamp1.L')], WireRole.phase);
    expect(roles[w('lamp1.N', 'db.N')], WireRole.neutral);
  });

  test('a switched wire on the lamp N is still phase (L and N swapped)', () {
    final roles = wireRoles(fittings, [
      w('db.P', 's1.A'),
      w('s1.B', 'lamp1.N'),
      w('lamp1.L', 'db.N'),
    ]);
    expect(roles[w('s1.B', 'lamp1.N')], WireRole.phase);
    expect(roles[w('lamp1.L', 'db.N')], WireRole.neutral);
  });

  test('a neutral run through two wires is neutral all the way', () {
    final fitting2 = [
      ...fittings,
      const Fitting(id: 'lamp2', kind: FittingKinds.lamp, anchor: 'd'),
    ];
    final roles = wireRoles(fitting2, [
      w('lamp1.N', 'lamp2.N'),
      w('lamp2.N', 'db.N'),
    ]);
    expect(roles.values, everyElement(WireRole.neutral));
  });

  test('a wire joining P and N directly is drawn as phase', () {
    expect(
      wireRoles(fittings, [w('db.P', 'db.N')]).values.single,
      WireRole.phase,
    );
  });
}
