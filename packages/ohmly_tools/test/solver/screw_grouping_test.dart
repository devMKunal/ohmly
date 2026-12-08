import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/src/solver/screw_grouping.dart';
import 'package:test/test.dart';

import '../helpers/levels.dart';

void main() {
  final level = readLevel('sp_switch_neutral_given.json');

  test('starts with the given wires joined, groups named by lowest screw', () {
    final g = ScrewGrouping.start(level.fittings, level.given);
    final n = g.indexOf(TerminalRef.parse('db.N'));
    final lampN = g.indexOf(TerminalRef.parse('lamp1.N'));
    expect(g.groupOf(lampN), g.groupOf(n));
    expect(g.groupOf(n), n < lampN ? n : lampN);
    expect(
      g.isSingleton(g.groupOf(g.indexOf(TerminalRef.parse('db.P')))),
      isTrue,
    );
  });

  test('join adds one wire between the lowest screws and merges keys', () {
    final g = ScrewGrouping.start(level.fittings, level.given);
    final p = g.indexOf(TerminalRef.parse('db.P'));
    final a = g.indexOf(TerminalRef.parse('s1.A'));
    final joined = g.join(p < a ? p : a, p < a ? a : p);
    expect(joined.placed.single, Wire.parse('db.P', 's1.A'));
    expect(joined.groups.length, g.groups.length - 1);
    expect(joined.wiring(level.given).placed, joined.placed);
    expect(joined.key, isNot(g.key));
  });

  test('the same grouping by different wires has the same key', () {
    final g = ScrewGrouping.start(level.fittings, Wiring.empty);
    // Screws 0, 1, 2 joined as 0-1 then 0-2, or as 0-2 then 0-1.
    final one = g.join(0, 1).join(0, 2);
    final two = g.join(0, 2).join(0, 1);
    expect(one.key, two.key);
    expect(one.placed, isNot(two.placed));
  });
}
