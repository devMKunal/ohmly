import '../../../../core/error/result.dart';
import '../entities/level_progress.dart';
import '../repositories/progress_repository.dart';

/// Every level's saved best, keyed by level id.
class LoadAllProgress {
  const LoadAllProgress(this._repository);

  final ProgressRepository _repository;

  Future<Result<Map<String, LevelProgress>>> call() => _repository.loadAll();
}
