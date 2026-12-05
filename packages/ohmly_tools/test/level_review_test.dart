import 'dart:convert';
import 'dart:io';

import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:test/test.dart';

Level stairs() => Level.fromJson(
  jsonDecode(File('../../app/assets/levels/c06_l04.json').readAsStringSync())
      as Map<String, Object?>,
);

void main() {
  const reviewer = LevelReviewer();

  test('a good level passes and the solver agrees with its par', () {
    final review = reviewer.review(stairs());
    expect(review.problems, isEmpty);
    expect(review.passes, isTrue);
    expect(review.solverPar, 5);
    expect(review.solution, hasLength(5));
  });

  test('a new level with par 0 still gets the solver par', () {
    final review = reviewer.review(stairs().copyWith(par: 0));
    expect(review.passes, isFalse);
    expect(review.problems, contains('no wiring of up to 2 wires passes'));
    expect(review.solverPar, 5);
  });

  test('a walk that misses a case position is a problem', () {
    final level = stairs();
    final short = Walk(
      kind: WalkKind.stairs,
      path: level.walk!.path.take(3).toList(),
    );
    final review = reviewer.review(level.copyWith(walk: short));
    expect(review.problems.single, startsWith('the walk never reaches'));
  });

  test('what the file format rejects is reported, not thrown', () {
    final level = stairs();
    final bad = level.copyWith(
      walk: Walk(
        kind: WalkKind.stairs,
        path: const [
          WalkPoint(LanePoint(0, 0)),
          WalkPoint(LanePoint(1, 0), flip: 'lamp1'),
        ],
      ),
    );
    final review = reviewer.review(bad);
    expect(review.problems.single, contains('lamp1'));
    expect(review.solverPar, isNull);
  });

  test('a level with no tests has nothing to solve', () {
    final review = reviewer.review(
      stairs().copyWith(toggles: const [], clearWalk: true),
    );
    expect(review.problems, ['has no Walk · Test cases or toggles']);
    expect(review.solverPar, isNull);
  });
}
