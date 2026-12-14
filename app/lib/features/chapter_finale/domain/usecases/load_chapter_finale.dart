import '../../../../core/error/result.dart';
import '../../../town/domain/entities/town.dart';
import '../../../town/domain/usecases/load_town.dart';
import '../entities/chapter_finale.dart';

/// The finale of [chapter], from the town: its area, and the first later
/// chapter that has levels, if it is open. Chapters not built yet are
/// skipped, as on the pass screen's Next level.
class LoadChapterFinale {
  const LoadChapterFinale(this._loadTown);

  final LoadTown _loadTown;

  Future<Result<ChapterFinale>> call(int chapter) async {
    final town = await _loadTown();
    return town.when(
      ok: (t) {
        final next = t.areas
            .where((a) => a.chapter > chapter)
            .where((a) => a.state != AreaState.comingSoon)
            .firstOrNull;
        return Ok(
          ChapterFinale(
            area: t.area(chapter),
            nextArea: next != null && next.isOpen ? next : null,
          ),
        );
      },
      err: Err.new,
    );
  }
}
