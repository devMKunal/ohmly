import '../../../../core/error/exceptions.dart';
import '../../domain/entities/progress_snapshot.dart';
import 'level_progress_model.dart';

/// The versioned JSON form of a [ProgressSnapshot]. Bump [currentVersion]
/// and add a migration in [fromJson] whenever the shape changes.
final class ProgressSnapshotModel {
  const ProgressSnapshotModel({
    required this.playerId,
    required this.updatedAt,
    required this.levels,
  });

  factory ProgressSnapshotModel.fromEntity(ProgressSnapshot s) =>
      ProgressSnapshotModel(
        playerId: s.playerId,
        updatedAt: s.updatedAt,
        levels: [
          for (final p in s.levels.values) LevelProgressModel.fromEntity(p),
        ],
      );

  /// Throws [ContentException] for an unknown version or a bad shape.
  factory ProgressSnapshotModel.fromJson(Map<String, Object?> json) {
    final version = json[_schemaVersion];
    if (version != currentVersion) {
      throw ContentException('unsupported progress schemaVersion $version');
    }
    try {
      return ProgressSnapshotModel(
        playerId: json[_playerId]! as String,
        updatedAt: DateTime.parse(json[_updatedAt]! as String),
        levels: [
          for (final l in json[_levels]! as List<Object?>)
            LevelProgressModel.fromJson(l! as Map<String, Object?>),
        ],
      );
    } on Object catch (e) {
      throw ContentException('bad progress snapshot: $e');
    }
  }

  static const currentVersion = 1;

  static const _schemaVersion = 'schemaVersion';
  static const _playerId = 'playerId';
  static const _updatedAt = 'updatedAt';
  static const _levels = 'levels';

  final String playerId;
  final DateTime updatedAt;
  final List<LevelProgressModel> levels;

  Map<String, Object?> toJson() => {
    _schemaVersion: currentVersion,
    _playerId: playerId,
    _updatedAt: updatedAt.toUtc().toIso8601String(),
    _levels: [for (final l in levels) l.toJson()],
  };

  ProgressSnapshot toEntity() => ProgressSnapshot(
    playerId: playerId,
    updatedAt: updatedAt,
    levels: Map.unmodifiable({for (final l in levels) l.levelId: l.toEntity()}),
  );
}
