import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import '../../../../core/error/exceptions.dart';

/// A level file as the editor reads and writes it. Parsing and the field
/// layout are the engine's ([Level.fromJson], [Level.toJson]); the text
/// layout is the tools' [LevelFileWriter], so an exported file diffs
/// cleanly against the one it came from.
class LevelFileModel {
  const LevelFileModel(this.level);

  /// Throws [ContentException] on any malformed field.
  factory LevelFileModel.fromJson(Map<String, Object?> json) {
    try {
      return LevelFileModel(Level.fromJson(json));
    } on FormatException catch (e) {
      throw ContentException(e.message);
    }
  }

  final Level level;

  Level toEntity() => level;

  String get fileName => '${level.id}.json';

  /// The hand-written files' text layout ([LevelFileWriter], shared with
  /// the level generator).
  String encode() => const LevelFileWriter().write(level);
}
