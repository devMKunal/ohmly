/// The 3 glass bulbs for a level (design doc, Rating).
final class Bulbs {
  const Bulbs({
    required this.solved,
    required this.withinPar,
    required this.noHints,
  });

  static const none = Bulbs(solved: false, withinPar: false, noHints: false);

  /// Bulb 1 (porch): every test case passed.
  final bool solved;

  /// Bulb 2 (ground floor): wires used, or taps on fault levels, at or
  /// under par.
  final bool withinPar;

  /// Bulb 3 (first floor): no Hint used. Nudge is free and does not count.
  final bool noHints;

  int get count => [solved, withinPar, noHints].where((b) => b).length;

  @override
  bool operator ==(Object other) =>
      other is Bulbs &&
      other.solved == solved &&
      other.withinPar == withinPar &&
      other.noHints == noHints;

  @override
  int get hashCode => Object.hash(solved, withinPar, noHints);

  @override
  String toString() => 'Bulbs($count: $solved, $withinPar, $noHints)';
}

abstract final class BulbRating {
  /// No bulbs at all unless the level is solved; bulbs 2 and 3 only light
  /// on top of a solve.
  static Bulbs rate({
    required bool solved,
    required int moves,
    required int par,
    required int hintsUsed,
  }) {
    if (moves < 0 || par < 0 || hintsUsed < 0) {
      throw ArgumentError('moves, par and hintsUsed must be >= 0');
    }
    if (!solved) return Bulbs.none;
    return Bulbs(
      solved: true,
      withinPar: moves <= par,
      noHints: hintsUsed == 0,
    );
  }
}
