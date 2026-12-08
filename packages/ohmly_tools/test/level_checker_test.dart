import 'dart:convert';
import 'dart:io';

import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:test/test.dart';

import 'helpers/levels.dart';

/// The game's level files, checked like CI does.
Level read(String name) => readLevel(name);

Level withPar(
  Level l,
  int par, {
  Wiring? given,
  Walk? walk,
  List<Wire>? solution,
}) => Level(
  id: l.id,
  title: l.title,
  fittings: l.fittings,
  given: given ?? l.given,
  scenarios: l.scenarios,
  toggles: l.toggles,
  safety: l.safety,
  par: par,
  solution: solution ?? l.solution,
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
      test(
        '$name passes the level checker',
        () => expect(const LevelChecker().check(read(name)), isEmpty),
        // The godown starts from a bare wall: par 9 takes some seconds.
        timeout: const Timeout(Duration(minutes: 3)),
      );
    }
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

    test('lanes are judged on the stored solution, not the solver\'s', () {
      // The solver loops c02_l08's neutrals as a star from the DB, which
      // crosses on one ceiling run; the stored loop-in solution does not.
      final l = read('c02_l08.json');
      final solved = const ParSolver().solve(l) as Solved;
      final routes = const LaneRouter().route(
        map: l.lanes!,
        fittings: l.fittings,
        wiring: solved.wiring,
      ) as RouteLaidOut;
      expect(
        LaneGeometry(l.lanes!, spacing: 0.05).crossings(routes.routes),
        greaterThan(0),
      );
      expect(checker.check(l), isEmpty);
      expect(
        checker.check(withPar(l, l.par, solution: const [])),
        contains(
          isA<LevelIssue>().having(
            (i) => i.message,
            'message',
            contains('crossing'),
          ),
        ),
      );
    });

    test('inspect keeps the solver answer for the reviewer', () {
      final inspection = checker.inspect(read('sp_switch_neutral_given.json'));
      expect(inspection.issues, isEmpty);
      expect((inspection.solve! as Solved).par, 2);
    });

    test('a wrong par', () {
      final issues = checker.check(
        withPar(read('sp_switch_neutral_given.json'), 3),
      );
      expect(issues.map((i) => i.message), [
        contains('solver needs 2'),
        'solution has 2 wires but par is 3',
      ]);
    });

    test('given wires that already pass', () {
      final l = read('sp_switch_neutral_given.json');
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

    test('a level with par but no stored solution', () {
      final l = read('sp_switch_neutral_given.json');
      expect(
        checker.check(withPar(l, l.par, solution: const [])).single.message,
        contains('has no solution'),
      );
    });

    test('a stored solution that fails', () {
      final l = read('sp_switch_neutral_given.json');
      final wrong = [Wire.parse('db.P', 's1.A'), Wire.parse('s1.A', 'lamp1.L')];
      expect(
        checker.check(withPar(l, l.par, solution: wrong)).single.message,
        'solution fails Walk · Test',
      );
    });

    test('a stored solution naming a screw not in the room', () {
      final l = read('sp_switch_neutral_given.json');
      final wrong = [Wire.parse('db.P', 's9.A'), ...l.solution.skip(1)];
      expect(
        checker.check(withPar(l, l.par, solution: wrong)).single.message,
        contains('not in the room'),
      );
    });

    test('a level with no tests', () {
      final l = read('sp_switch_neutral_given.json');
      final bare = Level(
        id: l.id,
        title: l.title,
        fittings: l.fittings,
        given: l.given,
        par: 2,
        solution: l.solution,
        lanes: l.lanes,
      );
      expect(checker.check(bare).single.message, contains('no Walk'));
    });

    test('a missing lane map', () {
      final l = read('sp_switch_neutral_given.json');
      final noLanes = Level(
        id: l.id,
        title: l.title,
        fittings: l.fittings,
        given: l.given,
        scenarios: l.scenarios,
        safety: l.safety,
        par: 2,
        solution: l.solution,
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
        solution: l.solution,
        lanes: l.lanes,
        scene: const SceneRef(art: 'x', width: 0.5, height: 0.5),
      );
      expect(checker.check(tiny).single.message, contains('outside'));
    });
  });
}
