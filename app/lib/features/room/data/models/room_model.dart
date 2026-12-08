import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/room.dart';

/// A room read from a level file. Parsing is the engine's [Level.fromJson],
/// shared with the level tools; this model only maps it to a [Room].
class RoomModel {
  const RoomModel(this.level);

  /// Throws [ContentException] on any malformed field.
  factory RoomModel.fromJson(Map<String, Object?> json) {
    try {
      return RoomModel(Level.fromJson(json));
    } on FormatException catch (e) {
      throw ContentException(e.message);
    }
  }

  final Level level;

  Room toEntity() => Room(
    id: level.id,
    title: level.title,
    brief: level.brief,
    fittings: level.fittings,
    wiring: level.given,
    scenarios: level.scenarios,
    toggles: level.toggles,
    safety: level.safety,
    par: level.par,
    solution: level.solution,
    lanes: level.lanes,
    scene: level.scene,
    walk: level.walk,
  );
}
