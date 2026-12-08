import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/features/room/domain/entities/fitting_names.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  final names = FittingNames.of(const [
    Fitting(
      id: 'lamp1',
      kind: FittingKinds.lamp,
      anchor: 'a',
      name: 'Porch lamp',
    ),
    Fitting(id: 's1', kind: FittingKinds.switch1, anchor: 'b'),
  ]);

  test('a named fitting reads by its name, an unnamed one by its id', () {
    expect(names('lamp1'), 'Porch lamp');
    expect(names('s1'), 's1');
    expect(names('nope'), 'nope');
  });

  test('screws and walk lines', () {
    expect(names.screw(TerminalRef.parse('lamp1.L')), 'Porch lamp L');
    expect(names.screw(TerminalRef.parse('s1.A')), 's1.A');
    expect(names.spoken('lamp1'), 'Porch lamp');
    expect(names.spoken('s1'), 'S1');
  });
}
