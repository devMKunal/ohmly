import '../../../../core/content/level_place.dart';
import '../../../town/domain/usecases/load_town.dart';
import '../entities/chapter_progress.dart';

/// The chapter progress of [levelId]'s street, from the town. Null when
/// the level has no place in the town (showcase rooms) or the town can't
/// be read: the pass screen then shows no street.
class LoadChapterProgress {
  const LoadChapterProgress(this._loadTown);

  final LoadTown _loadTown;

  Future<ChapterProgress?> call(String levelId) async {
    final place = LevelPlace.of(levelId);
    if (place == null) return null;
    final town = (await _loadTown()).when(ok: (t) => t, err: (_) => null);
    if (town == null || !town.contains(levelId)) return null;
    final area = town.area(place.chapter);
    return ChapterProgress(
      chapter: place.chapter,
      homes: [for (final h in area.homes) h.playable ? h.bulbs : null],
      current: place.number,
    );
  }
}
