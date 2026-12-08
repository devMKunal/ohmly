import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/src/solver/necessary_screws.dart';
import 'package:ohmly_tools/src/solver/repair_finder.dart';
import 'package:ohmly_tools/src/solver/room_model.dart';
import 'package:ohmly_tools/src/solver/screw_grouping.dart';
import 'package:test/test.dart';

import '../helpers/levels.dart';

void main() {
  final level = readLevel(
    'sp_switch_neutral_given.json',
  ); // db.N-lamp1.N given; par 2
  final model = RoomModel.of(level);
  final finder = RepairFinder(model, NecessaryScrews.of(level).screws);
  final start = ScrewGrouping.start(level.fittings, level.given);
  int group(ScrewGrouping g, String screw) =>
      g.groupOf(g.indexOf(TerminalRef.parse(screw)));
  ScrewGrouping join(ScrewGrouping g, String x, String y) {
    final a = group(g, x), b = group(g, y);
    return g.join(a < b ? a : b, a < b ? b : a);
  }

  test('a lonely needed screw must get a wire', () {
    // db.P, lamp1.L, s1.A and s1.B are lonely: two wires at least.
    expect(finder.wiresStillNeeded(start), 2);
    final repair = finder.find(model.check(start), wiresLeft: 2) as MustJoin;
    expect(repair.pairs, isNotEmpty);
    expect(repair.needs, isNotEmpty);
  });

  test('a tripped MCB is hopeless for good', () {
    final shorted = join(start, 'db.P', 'db.N');
    expect(finder.find(model.check(shorted)), isA<Hopeless>());
  });

  test('a lamp that must glow with both screws joined is hopeless', () {
    final dark = join(start, 'lamp1.L', 'lamp1.N');
    expect(finder.find(model.check(dark)), isA<Hopeless>());
  });

  test('more wires needed than left is over budget, not hopeless', () {
    expect(finder.find(model.check(start), wiresLeft: 0), isA<OverBudget>());
  });

  test('joins that would trip at once are never offered', () {
    final fed = join(start, 'db.P', 's1.A');
    final repair = finder.find(model.check(fed), wiresLeft: 1) as MustJoin;
    final p = group(fed, 'db.P'), n = group(fed, 'db.N');
    expect(repair.pairs, isNot(contains(p < n ? (p, n) : (n, p))));
    expect(repair.pairs, [
      (group(fed, 'lamp1.L') < group(fed, 's1.B')
          ? (group(fed, 'lamp1.L'), group(fed, 's1.B'))
          : (group(fed, 's1.B'), group(fed, 'lamp1.L'))),
    ]);
  });
}
