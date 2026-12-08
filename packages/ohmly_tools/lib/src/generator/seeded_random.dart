/// A tiny seeded generator (64-bit LCG): the same seed always gives the
/// same numbers, so generated levels and random tests repeat exactly
/// (the engine never uses `dart:math` Random).
final class SeededRandom {
  SeededRandom(int seed) : _state = seed;

  int _state;

  /// A number in `[0, max)`.
  int nextInt(int max) {
    RangeError.checkValueInInterval(max, 1, 1 << 30, 'max');
    _state =
        (_state * 6364136223846793005 + 1442695040888963407) &
        0x7fffffffffffffff;
    return (_state >> 33) % max;
  }

  T pick<T>(List<T> items) => items[nextInt(items.length)];
}
