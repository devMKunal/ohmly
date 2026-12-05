import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

/// The best a player has done on one level, kept across runs.
final class LevelProgress extends Equatable {
  const LevelProgress({
    required this.levelId,
    required this.bulbs,
    required this.bestWires,
    required this.updatedAt,
  });

  final String levelId;

  /// Every bulb ever earned on this level. A bulb, once lit, stays lit.
  final Bulbs bulbs;

  /// Fewest wires placed in a passing run.
  final int bestWires;

  final DateTime updatedAt;

  /// The conflict-free merge rule (implementation plan): each bulb is kept
  /// if either side earned it, the fewest wires win, the latest time wins.
  /// Order does not matter: `a.merge(b) == b.merge(a)`.
  LevelProgress merge(LevelProgress other) {
    assert(other.levelId == levelId, 'merging different levels');
    return LevelProgress(
      levelId: levelId,
      bulbs: Bulbs(
        solved: bulbs.solved || other.bulbs.solved,
        withinPar: bulbs.withinPar || other.bulbs.withinPar,
        noHints: bulbs.noHints || other.bulbs.noHints,
      ),
      bestWires: bestWires < other.bestWires ? bestWires : other.bestWires,
      updatedAt: updatedAt.isAfter(other.updatedAt)
          ? updatedAt
          : other.updatedAt,
    );
  }

  @override
  List<Object?> get props => [levelId, bulbs, bestWires, updatedAt];
}
