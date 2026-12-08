import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:ohmly_tools/src/solver/room_model.dart';
import 'package:ohmly_tools/src/solver/screw_grouping.dart';
import 'package:test/test.dart';

import '../helpers/levels.dart';
import '../helpers/random_rooms.dart';

void main() {
  const walk = LevelWalkTest();

  // The model must judge exactly as the simulator does, or the solver
  // could skip a passing wiring. Random joins reach many groupings.
  for (final name in [
    'c02_l01.json',
    'c04_l01.json',
    'c06_l04.json',
    'c07_l01.json',
    'c08_l01.json',
  ]) {
    test('$name: agrees with the Walk · Test on random groupings', () {
      final level = readLevel(name);
      final model = RoomModel.of(level);
      final r = SeededRandom(name.hashCode);
      for (var run = 0; run < 150; run++) {
        var g = ScrewGrouping.start(level.fittings, level.given);
        for (var wires = 0; wires < 9 && g.groups.length > 1; wires++) {
          final groups = g.groups;
          final a = r.pick(groups);
          final b = r.pick(groups);
          if (a == b) continue;
          g = g.join(a < b ? a : b, a < b ? b : a);
          final check = model.check(g);
          final truth = walk.passes(level, g.wiring(level.given));
          expect(check.passes(), truth, reason: '${g.placed}');
          expect(
            check.passes(from: 2 % model.scenarioCount.clamp(1, 9)),
            truth,
          );
        }
      }
    });
  }

  test('the solved wirings pass on the model too', () {
    for (final name in ['c06_l04.json', 'c07_l01.json']) {
      final level = readLevel(name);
      final solved = const ParSolver().solve(level) as Solved;
      final model = RoomModel.of(level);
      var g = ScrewGrouping.start(level.fittings, level.given);
      for (final w in solved.wiring.placed) {
        final a = g.groupOf(g.indexOf(w.a)), b = g.groupOf(g.indexOf(w.b));
        g = g.join(a < b ? a : b, a < b ? b : a);
      }
      expect(model.check(g).passes(), isTrue, reason: name);
    }
  });

  test('toggle parity: lit on one parity only passes', () {
    expect(RoomToggle.oddBits(0), isFalse);
    expect(RoomToggle.oddBits(1), isTrue);
    expect(RoomToggle.oddBits(3), isFalse);
    expect(RoomToggle.oddBits(7), isTrue);
  });
}
