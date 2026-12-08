import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/src/solver/screw_grouping.dart';
import 'package:ohmly_tools/src/solver/screw_symmetry.dart';
import 'package:test/test.dart';

import '../helpers/levels.dart';

ScrewGrouping joined(Level level, List<(String, String)> wires) {
  var g = ScrewGrouping.start(level.fittings, level.given);
  for (final (x, y) in wires) {
    final a = g.groupOf(g.indexOf(TerminalRef.parse(x)));
    final b = g.groupOf(g.indexOf(TerminalRef.parse(y)));
    g = g.join(a < b ? a : b, a < b ? b : a);
  }
  return g;
}

void main() {
  test('a lamp either way round is one grouping', () {
    final level = readLevel('c08_l01.json');
    final symmetry = ScrewSymmetry.of(
      level,
      ScrewGrouping.start(level.fittings, level.given).screws,
    );
    final one = joined(level, [('db.N', 'lamp1.N'), ('lamp1.L', 's2.L1')]);
    final two = joined(level, [('db.N', 'lamp1.L'), ('lamp1.N', 's2.L1')]);
    expect(one.key, isNot(two.key));
    expect(symmetry.keyOf(one), symmetry.keyOf(two));
  });

  test('2-way switch strappers swap only in a toggle-only level', () {
    final stairs = readLevel('c06_l04.json');
    final s = ScrewSymmetry.of(
      stairs,
      ScrewGrouping.start(stairs.fittings, stairs.given).screws,
    );
    expect(
      s.keyOf(joined(stairs, [('s1.L1', 'db.P')])),
      s.keyOf(joined(stairs, [('s1.L2', 'db.P')])),
    );

    final godown = readLevel('c08_l01.json'); // scenarios fix positions
    final g = ScrewSymmetry.of(
      godown,
      ScrewGrouping.start(godown.fittings, godown.given).screws,
    );
    expect(
      g.keyOf(joined(godown, [('s2.L1', 'db.P')])),
      isNot(g.keyOf(joined(godown, [('s2.L2', 'db.P')]))),
    );
  });

  test('the DB is never swapped', () {
    final level = readLevel('sp_switch_neutral_given.json');
    final s = ScrewSymmetry.of(
      level,
      ScrewGrouping.start(level.fittings, level.given).screws,
    );
    expect(
      s.keyOf(joined(level, [('db.P', 's1.A')])),
      isNot(s.keyOf(joined(level, [('db.N', 's1.A')]))),
    );
  });
}
