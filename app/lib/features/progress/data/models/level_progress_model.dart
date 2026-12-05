import 'package:drift/drift.dart' show Value;
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/db/app_database.dart';
import '../../domain/entities/level_progress.dart';
import 'wire_list_codec.dart';

/// One level's saved best, as stored in the database and in snapshots.
final class LevelProgressModel {
  const LevelProgressModel({
    required this.levelId,
    required this.solved,
    required this.withinPar,
    required this.noHints,
    required this.bestWires,
    required this.updatedAt,
    this.bestWiring = const [],
  });

  factory LevelProgressModel.fromEntity(LevelProgress p) => LevelProgressModel(
    levelId: p.levelId,
    solved: p.bulbs.solved,
    withinPar: p.bulbs.withinPar,
    noHints: p.bulbs.noHints,
    bestWires: p.bestWires,
    updatedAt: p.updatedAt,
    bestWiring: p.bestWiring,
  );

  factory LevelProgressModel.fromRow(LevelProgressRow row) =>
      LevelProgressModel(
        levelId: row.levelId,
        solved: row.solved,
        withinPar: row.withinPar,
        noHints: row.noHints,
        bestWires: row.bestWires,
        updatedAt: row.updatedAt,
        bestWiring: WireListCodec.decode(row.bestWiring),
      );

  /// Throws [FormatException] or a [TypeError] on a bad map; the snapshot
  /// model turns either into a `ContentException`.
  factory LevelProgressModel.fromJson(Map<String, Object?> json) =>
      LevelProgressModel(
        levelId: json[_levelId]! as String,
        solved: json[_solved]! as bool,
        withinPar: json[_withinPar]! as bool,
        noHints: json[_noHints]! as bool,
        bestWires: json[_bestWires]! as int,
        updatedAt: DateTime.parse(json[_updatedAt]! as String),
        bestWiring: WireListCodec.fromJson(
          json[_bestWiring] as List<Object?>? ?? const [],
        ),
      );

  final String levelId;
  final bool solved;
  final bool withinPar;
  final bool noHints;
  final int bestWires;
  final DateTime updatedAt;
  final List<Wire> bestWiring;

  static const _levelId = 'levelId';
  static const _solved = 'solved';
  static const _withinPar = 'withinPar';
  static const _noHints = 'noHints';
  static const _bestWires = 'bestWires';
  static const _updatedAt = 'updatedAt';
  static const _bestWiring = 'bestWiring';

  Map<String, Object?> toJson() => {
    _levelId: levelId,
    _solved: solved,
    _withinPar: withinPar,
    _noHints: noHints,
    _bestWires: bestWires,
    _updatedAt: updatedAt.toUtc().toIso8601String(),
    _bestWiring: WireListCodec.toJson(bestWiring),
  };

  LevelProgressTableCompanion toCompanion() =>
      LevelProgressTableCompanion.insert(
        levelId: levelId,
        solved: solved,
        withinPar: withinPar,
        noHints: noHints,
        bestWires: bestWires,
        updatedAt: updatedAt,
        bestWiring: Value(WireListCodec.encode(bestWiring)),
      );

  LevelProgress toEntity() => LevelProgress(
    levelId: levelId,
    bulbs: Bulbs(solved: solved, withinPar: withinPar, noHints: noHints),
    bestWires: bestWires,
    updatedAt: updatedAt,
    bestWiring: bestWiring,
  );
}
