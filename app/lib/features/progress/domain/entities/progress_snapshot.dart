import 'package:equatable/equatable.dart';

import 'level_progress.dart';

/// All of one player's progress as a single value: what gets backed up or,
/// from v1.1, synced to an account. Hint tokens and Pro are not part of it.
final class ProgressSnapshot extends Equatable {
  const ProgressSnapshot({
    required this.playerId,
    required this.updatedAt,
    required this.levels,
  });

  /// Random id made once per install; becomes the account link later.
  final String playerId;
  final DateTime updatedAt;

  /// Keyed by level id.
  final Map<String, LevelProgress> levels;

  /// Union of both sides, merging levels both have. Keeps this player id.
  ProgressSnapshot merge(ProgressSnapshot other) {
    final merged = Map<String, LevelProgress>.of(levels);
    for (final entry in other.levels.entries) {
      merged.update(
        entry.key,
        (mine) => mine.merge(entry.value),
        ifAbsent: () => entry.value,
      );
    }
    return ProgressSnapshot(
      playerId: playerId,
      updatedAt: updatedAt.isAfter(other.updatedAt)
          ? updatedAt
          : other.updatedAt,
      levels: Map.unmodifiable(merged),
    );
  }

  @override
  List<Object?> get props => [playerId, updatedAt, levels];
}
