import '../../../../core/content/level_place.dart';
import '../../../town/domain/usecases/load_town.dart';

/// The level the pass card's Next level opens: the next built home on the
/// same street, else the first built home of the next chapter that is
/// open (chapters with no levels yet are skipped). Null when there is
/// none, when that chapter is still locked, or when [levelId] has no
/// place in the town (showcase rooms). Call it after the pass is saved,
/// so a chapter it opens counts.
class FindNextLevel {
  const FindNextLevel(this._loadTown);

  final LoadTown _loadTown;

  Future<String?> call(String levelId) async {
    final place = LevelPlace.of(levelId);
    if (place == null) return null;
    // An unreadable town only costs the Next button.
    final town = (await _loadTown()).when(ok: (t) => t, err: (_) => null);
    if (town == null) return null;
    for (final area in town.areas.where((a) => a.chapter >= place.chapter)) {
      final later = [
        for (final home in area.homes)
          if (home.level != null &&
              (area.chapter > place.chapter || home.number > place.number))
            home.level!.id,
      ];
      if (later.isEmpty) continue;
      return area.isOpen ? later.first : null;
    }
    return null;
  }
}
