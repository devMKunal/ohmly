import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/src/solver/necessary_screws.dart';
import 'package:test/test.dart';

import '../helpers/levels.dart';

Set<String> necessary(String name) => {
  for (final t in NecessaryScrews.of(readLevel(name)).screws) '$t',
};

void main() {
  test('a lit lamp needs both screws and the DB', () {
    expect(
      necessary('sp_switch_neutral_given.json'),
      containsAll(['db.P', 'db.N', 'lamp1.L', 'lamp1.N']),
    );
  });

  test('a scenario switch needs the screws that make it change things', () {
    // s1 (one-way) decides lamp1, so both screws; a 2-way switch's common.
    expect(necessary('c08_l01.json'), containsAll(['s1.A', 's1.B', 's2.C']));
    // Its strappers can not be proved needed with three lamps around.
    expect(necessary('c08_l01.json'), isNot(contains('s2.L1')));
  });

  test('one load, toggled by two 2-way switches: every switch screw', () {
    // Without L1 a 2-way switch only closes a link; with one load that can
    // only light it, so the toggle could not work.
    expect(
      necessary('c06_l04.json'),
      containsAll(['s1.C', 's1.L1', 's1.L2', 's2.C', 's2.L1', 's2.L2']),
    );
  });

  test('an intermediate switch with one screw dead is still a 2-way '
      'switch, so its screws are not proved needed', () {
    expect(necessary('c07_l01.json'), isNot(contains('s2.A1')));
    expect(necessary('c07_l01.json'), containsAll(['s1.L1', 's3.L2']));
  });

  test('nothing is needed when no case lights anything', () {
    final level = readLevel('sp_switch_neutral_given.json').copyWith(
      scenarios: const [
        Scenario(switches: {}, expect: {'lamp1': ExpectedLoad.off}),
      ],
    );
    expect(NecessaryScrews.of(level).screws, isEmpty);
  });
}
