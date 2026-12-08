import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:test/test.dart';

import 'helpers/levels.dart';

void main() {
  const finder = HintFinder();
  const walk = LevelWalkTest();

  Wiring wired(Level l, List<List<String>> wires) => Wiring(
    given: l.given.given,
    placed: [for (final [a, b] in wires) Wire.parse(a, b)],
  );

  /// Takes hints until the room passes; every hint keeps it finishable.
  Wiring followHints(Level l, Wiring start) {
    var wiring = start;
    for (var i = 0; i <= l.par + HintFinder.extraWires; i++) {
      switch (finder.find(l, wiring)) {
        case HintWire(:final wire):
          expect(wiring.contains(wire), isFalse, reason: '$wire is placed');
          wiring = wiring.lock(wire);
        case HintNotNeeded():
          return wiring;
        case HintStuck() || HintNotFound():
          fail('no hint at $wiring');
      }
    }
    fail('hints never finished the room');
  }

  group('from the stored solution', () {
    test('a bare wall gets the solution\'s first wire', () {
      final l = readLevel('c06_l04.json');
      expect(finder.find(l, l.given), HintWire(Wire.parse('db.P', 's1.C')));
    });

    test('skips wires whose screws are already joined', () {
      final l = readLevel('c06_l04.json');
      final w = wired(l, [
        ['db.P', 's1.C'],
        ['s2.L1', 's1.L1'],
      ]);
      expect(finder.find(l, w), HintWire(Wire.parse('s1.L2', 's2.L2')));
    });

    test('accepts the player\'s own wires when they join the same screws', () {
      // Neutral run lamp N to DB N through no other screw: same grouping.
      final l = readLevel('c06_l04.json');
      final w = wired(l, [
        ['lamp1.N', 'db.N'],
      ]);
      expect(finder.find(l, w), HintWire(Wire.parse('db.P', 's1.C')));
    });

    test('following every hint from a bare wall passes, at par', () {
      for (final name in [
        'sp_switch_bare.json',
        'c06_l04.json',
        'c07_l01.json',
      ]) {
        final l = readLevel(name);
        final done = followHints(l, l.given);
        expect(walk.passes(l, done), isTrue, reason: name);
        expect(done.placedCount, l.par, reason: name);
        expect(done.locked, hasLength(l.par), reason: name);
      }
    });
  });

  group('when the player took another road', () {
    test('the solver finishes from their wires (godown, bay 3 first)', () {
      // The solver's own godown wiring feeds S3 before S2: valid, but not
      // the stored tunnel order, so the stored solution cannot help.
      final l = readLevel('c08_l01.json');
      final w = wired(l, [
        ['db.P', 's1.A'],
        ['s1.B', 's3.C'],
      ]);
      final watch = Stopwatch()..start();
      final hint = finder.find(l, w);
      watch.stop();
      expect(hint, isA<HintWire>());
      expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
      final done = followHints(l, w);
      expect(walk.passes(l, done), isTrue);
    });

    test('a level with no stored solution still gets hints', () {
      final l = readLevel('c06_l04.json').copyWith(solution: const []);
      expect(walk.passes(l, followHints(l, l.given)), isTrue);
    });
  });

  test('a wiring that passes needs no hint', () {
    final l = readLevel('c06_l04.json');
    final w = Wiring(given: l.given.given, placed: l.solution);
    expect(finder.find(l, w), isA<HintNotNeeded>());
  });

  test('a short to the neutral is stuck: no wire can fix it', () {
    final l = readLevel('sp_switch_bare.json');
    final w = wired(l, [
      ['db.P', 'db.N'],
    ]);
    expect(finder.find(l, w), isA<HintStuck>());
  });

  test('a search over its budget says so, rather than taking long', () {
    const tiny = HintFinder(maxChecks: 1);
    final l = readLevel('c08_l01.json').copyWith(solution: const []);
    expect(tiny.find(l, l.given), isA<HintNotFound>());
  });

  test('another road from the first wire on is still helped quickly', () {
    // S1 straight to S3: the solver's topology, not the stored one.
    final l = readLevel('c08_l01.json');
    final w = wired(l, [
      ['s1.B', 's3.C'],
    ]);
    expect(finder.find(l, w), isA<HintWire>());
    expect(walk.passes(l, followHints(l, w)), isTrue);
  });
}
