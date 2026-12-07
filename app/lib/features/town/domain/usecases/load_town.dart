import '../../../../core/error/result.dart';
import '../../../progress/domain/entities/level_progress.dart';
import '../../../progress/domain/repositories/progress_repository.dart';
import '../entities/town.dart';
import '../repositories/level_catalog_repository.dart';
import 'build_town.dart';

/// The town from the bundled levels and the saved progress.
class LoadTown {
  const LoadTown(this._levels, this._progress, this._build);

  final LevelCatalogRepository _levels;
  final ProgressRepository _progress;
  final BuildTown _build;

  Future<Result<Town>> call() async {
    final levels = await _levels.loadAll();
    // Unreadable progress must not hide the town: show it unlit. The
    // repository has already reported anything unexpected.
    final progress = (await _progress.loadAll()).when(
      ok: (p) => p,
      err: (_) => const <String, LevelProgress>{},
    );
    return levels.when(ok: (l) => Ok(_build(l, progress)), err: Err.new);
  }
}
