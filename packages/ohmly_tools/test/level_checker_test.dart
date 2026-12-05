import 'dart:convert';
import 'dart:io';

import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:test/test.dart';

/// The game's level files, checked like CI does.
final levelsDir = Directory('../../app/assets/levels');

Level read(String name) => Level.fromJson(
  jsonDecode(File('${levelsDir.path}/$name').readAsStringSync())
      as Map<String, Object?>,
);

Level withPar(Level l, int par, {Wiring? given, Walk? walk}) => Level(
  id: l.id,
  title: l.title,
  fittings: l.fittings,
  given: given ?? l.given,
  scenarios: l.scenarios,
  toggles: l.toggles,
  safety: l.safety,
  par: par,
  lanes: l.lanes,
  walk: walk ?? l.walk,
);

void main() {
  final index =
      (jsonDecode(File('${levelsDir.path}/index.json').readAsStringSync())
              as Map<String, Object?>)['levels']!
          as List<Object?>;

  group('every level file in the app', () {
    for (final name in index.cast<String>()) {
      test('$name passes the level checker', () {
        expect(const LevelChecker().check(read(name)), isEmpty);
      });
    }
  });

  group('ParSolver', () {
    const solver = ParSolver();
    const walk = LevelWalkTest();

    test('one lamp with the neutral given: par 2', () {
      final r = solver.solve(read('c01_l01.json')) as Solved;
      expect(r.par, 2);
      expect(walk.passes(read('c01_l01.json'), r.wiring), isTrue);
    });

    test('staircase from nothing: par 5', () {
      expect((solver.solve(read('c06_l04.json')) as Solved).par, 5);
    });

    test('given wires that already pass: par 0', () {
      final l = read('c01_l01.json');
      final full = Wiring(
        given: [
          ...l.given.given,
          Wire.parse('db.P', 's1.A'),
          Wire.parse('s1.B', 'lamp1.L'),
        ],
      );
      expect((solver.solve(withPar(l, 0, given: full)) as Solved).par, 0);
    });

    test('too few wires allowed: unsolvable', () {
      expect(
        solver.solve(read('c06_l04.json'), maxWires: 3),
        isA<Unsolvable>(),
      );
    });
  });

  group('LevelChecker catches', () {
    const checker = LevelChecker();

    test('a walk that skips a case (up, then flip S2 back)', () {
      final l = read('c06_l04.json');
      final short = Walk(
        kind: WalkKind.stairs,
        path: const [
          WalkPoint(LanePoint(0.3, 0.2)),
          WalkPoint(LanePoint(1, 0.2), flip: 's1'),
          WalkPoint(LanePoint(1, 2.6), flip: 's2'),
          WalkPoint(LanePoint(1, 2.6), flip: 's2'),
        ],
      );
      expect(
        checker.check(withPar(l, l.par, walk: short)).single.message,
        'the walk never reaches s1=0,s2=1',
      );
    });

    test('a wrong par', () {
      final issues = checker.check(withPar(read('c01_l01.json'), 3));
      expect(issues.single.message, contains('solver needs 2'));
    });

    test('given wires that already pass', () {
      final l = read('c01_l01.json');
      final full = Wiring(
        given: [
          ...l.given.given,
          Wire.parse('db.P', 's1.A'),
          Wire.parse('s1.B', 'lamp1.L'),
        ],
      );
      final issues = checker.check(withPar(l, 2, given: full));
      expect(issues.map((i) => i.message), contains(contains('already pass')));
    });

    test('a level with no tests', () {
      final l = read('c01_l01.json');
      final bare = Level(
        id: l.id,
        title: l.title,
        fittings: l.fittings,
        given: l.given,
        par: 2,
        lanes: l.lanes,
      );
      expect(checker.check(bare).single.message, contains('no Walk'));
    });

    test('a missing lane map', () {
      final l = read('c01_l01.json');
      final noLanes = Level(
        id: l.id,
        title: l.title,
        fittings: l.fittings,
        given: l.given,
        scenarios: l.scenarios,
        safety: l.safety,
        par: 2,
      );
      expect(checker.check(noLanes).single.message, contains('lane map'));
    });

    test('lane nodes outside the scene art', () {
      final l = read('c06_l04.json');
      final tiny = Level(
        id: l.id,
        title: l.title,
        fittings: l.fittings,
        given: l.given,
        scenarios: l.scenarios,
        toggles: l.toggles,
        safety: l.safety,
        par: l.par,
        lanes: l.lanes,
        scene: const SceneRef(art: 'x', width: 0.5, height: 0.5),
      );
      expect(checker.check(tiny).single.message, contains('outside'));
    });
  });
}
