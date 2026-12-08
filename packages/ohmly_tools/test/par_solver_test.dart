import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:test/test.dart';

import 'helpers/exhaustive_par_solver.dart';
import 'helpers/levels.dart';
import 'helpers/random_rooms.dart';

void main() {
  const solver = ParSolver();
  const walk = LevelWalkTest();

  test('one lamp with the neutral given: par 2', () {
    final r = solver.solve(readLevel('sp_switch_neutral_given.json')) as Solved;
    expect(r.par, 2);
    expect(
      walk.passes(readLevel('sp_switch_neutral_given.json'), r.wiring),
      isTrue,
    );
  });

  test('staircase from nothing: par 5', () {
    expect((solver.solve(readLevel('c06_l04.json')) as Solved).par, 5);
  });

  test('given wires that already pass: par 0', () {
    final l = readLevel('sp_switch_neutral_given.json');
    final full = Wiring(
      given: [
        ...l.given.given,
        Wire.parse('db.P', 's1.A'),
        Wire.parse('s1.B', 'lamp1.L'),
      ],
    );
    expect((solver.solve(l.copyWith(given: full)) as Solved).par, 0);
  });

  test('a check budget that runs out gives up', () {
    expect(
      solver.solve(readLevel('c06_l04.json'), maxChecks: 3),
      isA<GaveUp>(),
    );
  });

  test('a big enough check budget still solves', () {
    final r = solver.solve(readLevel('c06_l04.json'), maxChecks: 100000);
    expect((r as Solved).par, 5);
  });

  test('too few wires allowed: unsolvable', () {
    expect(
      solver.solve(readLevel('c06_l04.json'), maxWires: 3),
      isA<Unsolvable>(),
    );
  });

  test('a wire budget that only the bound rules out is not the end', () {
    // The lamp's two screws are both lonely, so the bound says one wire,
    // but that one wire would short the lamp: par is 2.
    final level = Level(
      id: 'x',
      title: 'x',
      fittings: const [
        Fitting(id: 'db', kind: FittingKinds.db, anchor: 'a'),
        Fitting(id: 'lamp1', kind: FittingKinds.lamp, anchor: 'a'),
        Fitting(id: 's1', kind: FittingKinds.switch1, anchor: 'a'),
      ],
      given: Wiring(
        given: [Wire.parse('db.P', 's1.A'), Wire.parse('db.N', 's1.B')],
      ),
      scenarios: const [
        Scenario(switches: {'s1': 0}, expect: {'lamp1': ExpectedLoad.on}),
      ],
    );
    expect((solver.solve(level, maxWires: 4) as Solved).par, 2);
  });

  test('lamps come out the right way round (L to the switch)', () {
    final r = solver.solve(readLevel('c06_l04.json')) as Solved;
    expect(r.wiring.placed, contains(Wire.parse('db.N', 'lamp1.N')));
  });

  group('from a bare wall', () {
    test('corridor (intermediate switch): par 7, passes', () {
      final level = readLevel('c07_l01.json');
      expect(level.given.given, isEmpty);
      final r = solver.solve(level) as Solved;
      expect(r.par, 7);
      expect(walk.passes(level, r.wiring), isTrue);
    });

    test('godown (tunnel wiring): par 9, passes', () {
      final level = readLevel('c08_l01.json');
      expect(level.given.given, isEmpty);
      final r = solver.solve(level) as Solved;
      expect(r.par, 9);
      expect(walk.passes(level, r.wiring), isTrue);
    }, timeout: const Timeout(Duration(minutes: 3)));
  });

  group('agrees with the exhaustive solver', () {
    test('on random rooms', () {
      final r = SeededRandom(2026);
      for (var i = 0; i < 60; i++) {
        final level = randomRoom(r, 'r$i');
        final want = const ExhaustiveParSolver().par(level, maxWires: 5);
        final got = solver.solve(level, maxWires: 5);
        expect(
          got is Solved ? got.par : null,
          want,
          reason:
              '${level.fittings.map((f) => f.kind.id)} '
              'given ${level.given.given} cases ${level.scenarios}',
        );
      }
    });

    test('on the staircase with every subset of its wires given', () {
      final level = readLevel('c06_l04.json');
      final full = (solver.solve(level) as Solved).wiring.all.toList();
      for (var mask = 0; mask < 1 << full.length; mask++) {
        final given = Wiring(
          given: [
            for (final (i, w) in full.indexed)
              if (mask & (1 << i) != 0) w,
          ],
        );
        final l = level.copyWith(given: given);
        final got = solver.solve(l, maxWires: 6);
        expect(
          got is Solved ? got.par : null,
          const ExhaustiveParSolver().par(l, maxWires: 6),
          reason: 'given ${given.given}',
        );
      }
    });
  });
}
