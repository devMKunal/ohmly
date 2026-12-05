import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

/// The best a player has done on one level, kept across runs.
final class LevelProgress extends Equatable {
  const LevelProgress({
    required this.levelId,
    required this.bulbs,
    required this.bestWires,
    required this.updatedAt,
    this.bestWiring = const [],
  });

  final String levelId;

  /// Every bulb ever earned on this level. A bulb, once lit, stays lit.
  final Bulbs bulbs;

  /// Fewest wires placed in a passing run.
  final int bestWires;

  final DateTime updatedAt;

  /// The wires placed in the best run, in order (given wires not
  /// included). Lets the player load their solution again.
  final List<Wire> bestWiring;

  /// The conflict-free merge rule (implementation plan): each bulb is kept
  /// if either side earned it, the fewest wires win (with their wiring),
  /// the latest time wins. Order does not matter: `a.merge(b) == b.merge(a)`.
  LevelProgress merge(LevelProgress other) {
    assert(other.levelId == levelId, 'merging different levels');
    final best = _beats(other) ? this : other;
    return LevelProgress(
      levelId: levelId,
      bulbs: Bulbs(
        solved: bulbs.solved || other.bulbs.solved,
        withinPar: bulbs.withinPar || other.bulbs.withinPar,
        noHints: bulbs.noHints || other.bulbs.noHints,
      ),
      bestWires: best.bestWires,
      bestWiring: best.bestWiring,
      updatedAt: updatedAt.isAfter(other.updatedAt)
          ? updatedAt
          : other.updatedAt,
    );
  }

  /// Fewer wires wins; on a tie the newer run, then a fixed order, so the
  /// merge gives the same answer from either side.
  bool _beats(LevelProgress other) {
    if (bestWires != other.bestWires) return bestWires < other.bestWires;
    if (updatedAt != other.updatedAt) return updatedAt.isAfter(other.updatedAt);
    return '$bestWiring'.compareTo('${other.bestWiring}') <= 0;
  }

  @override
  List<Object?> get props => [levelId, bulbs, bestWires, updatedAt, bestWiring];
}
