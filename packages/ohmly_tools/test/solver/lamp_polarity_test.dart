import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:ohmly_tools/src/solver/lamp_polarity.dart';
import 'package:test/test.dart';

import '../helpers/levels.dart';

void main() {
  final level = readLevel('c06_l04.json');
  final reversed = Wiring(
    placed: [
      Wire.parse('db.N', 'lamp1.L'),
      Wire.parse('db.P', 's1.C'),
      Wire.parse('s1.L1', 's2.L1'),
      Wire.parse('s1.L2', 's2.L2'),
      Wire.parse('lamp1.N', 's2.C'),
    ],
  );

  test('turns a reversed lamp round, still passing', () {
    final tidy = const LampPolarity().tidy(level, reversed);
    expect(tidy.placed, contains(Wire.parse('db.N', 'lamp1.N')));
    expect(tidy.placed, contains(Wire.parse('lamp1.L', 's2.C')));
    expect(const LevelWalkTest().passes(level, tidy), isTrue);
  });

  test('leaves a lamp with given wires alone', () {
    final given = level.copyWith(
      given: Wiring(given: [Wire.parse('db.N', 'lamp1.L')]),
    );
    final wiring = Wiring(
      given: given.given.given,
      placed: reversed.placed.skip(1),
    );
    expect(const LampPolarity().tidy(given, wiring).placed, wiring.placed);
  });
}
