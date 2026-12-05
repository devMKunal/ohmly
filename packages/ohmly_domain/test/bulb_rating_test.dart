import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

void main() {
  test('all three bulbs: solved, at par, no hints', () {
    final b = BulbRating.rate(solved: true, moves: 5, par: 5, hintsUsed: 0);
    expect(b.count, 3);
  });

  test('over par loses bulb 2 only', () {
    final b = BulbRating.rate(solved: true, moves: 6, par: 5, hintsUsed: 0);
    expect(b, const Bulbs(solved: true, withinPar: false, noHints: true));
  });

  test('a hint loses bulb 3 only', () {
    final b = BulbRating.rate(solved: true, moves: 4, par: 5, hintsUsed: 1);
    expect(b, const Bulbs(solved: true, withinPar: true, noHints: false));
  });

  test('not solved: no bulbs at all', () {
    expect(
      BulbRating.rate(solved: false, moves: 1, par: 5, hintsUsed: 0),
      Bulbs.none,
    );
  });

  test('negative counts throw', () {
    expect(
      () => BulbRating.rate(solved: true, moves: -1, par: 5, hintsUsed: 0),
      throwsArgumentError,
    );
  });
}
