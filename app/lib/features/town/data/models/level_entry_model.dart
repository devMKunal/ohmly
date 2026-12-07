import '../../../../core/content/level_place.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/level_entry.dart';

/// The parts of a level file the town reads: its id and title.
final class LevelEntryModel {
  const LevelEntryModel({required this.id, required this.title});

  /// Throws [ContentException] when the file has no id or title.
  factory LevelEntryModel.fromJson(Map<String, Object?> json) {
    final id = json['id'], title = json['title'];
    if (id is! String || title is! String) {
      throw ContentException('Level file without id or title: $id');
    }
    return LevelEntryModel(id: id, title: title);
  }

  final String id;
  final String title;

  /// Throws [ContentException] when the id names no chapter and level.
  LevelEntry toEntity() {
    final place = LevelPlace.of(id);
    if (place == null) {
      throw ContentException('Level id $id is not like c01_l01');
    }
    return LevelEntry(id: id, title: title, place: place);
  }
}
