import '../../../../core/error/result.dart';
import '../entities/level_progress.dart';
import '../repositories/progress_repository.dart';

/// The saved best for one level, or `Ok(null)` if it was never passed.
class LoadLevelProgress {
  const LoadLevelProgress(this._repository);

  final ProgressRepository _repository;

  Future<Result<LevelProgress?>> call(String levelId) =>
      _repository.load(levelId);
}
