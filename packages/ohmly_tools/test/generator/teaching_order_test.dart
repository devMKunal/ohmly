import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:test/test.dart';

Wire w(String a, String b) => Wire.parse(a, b);

void main() {
  const fittings = [
    Fitting(id: 'db', kind: FittingKinds.db, anchor: 'a'),
    Fitting(id: 's1', kind: FittingKinds.switch1, anchor: 'b'),
    Fitting(id: 'lamp1', kind: FittingKinds.lamp, anchor: 'c'),
    Fitting(id: 'lamp2', kind: FittingKinds.lamp, anchor: 'd'),
  ];

  test('phase from the DB outwards first, neutral last', () {
    final sorted = const TeachingOrder().sort(fittings, [
      w('lamp1.N', 'lamp2.N'),
      w('lamp1.L', 'lamp2.L'),
      w('db.N', 'lamp1.N'),
      w('lamp1.L', 's1.B'),
      w('db.P', 's1.A'),
    ]);
    expect(sorted, [
      w('db.P', 's1.A'),
      w('lamp1.L', 's1.B'),
      w('lamp1.L', 'lamp2.L'),
      w('db.N', 'lamp1.N'),
      w('lamp1.N', 'lamp2.N'),
    ]);
  });
}
