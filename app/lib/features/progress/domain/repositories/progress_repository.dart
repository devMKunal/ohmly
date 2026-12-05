import '../../../../core/error/result.dart';
import '../entities/level_progress.dart';
import '../entities/progress_snapshot.dart';

abstract interface class ProgressRepository {
  /// Merges [result] into what is saved for its level and returns the new
  /// best.
  Future<Result<LevelProgress>> save(LevelProgress result);

  /// The saved best for [levelId], or null if it was never passed.
  Future<Result<LevelProgress?>> load(String levelId);

  /// Saved progress keyed by level id; empty on a fresh install.
  Future<Result<Map<String, LevelProgress>>> loadAll();

  /// Everything saved, stamped [at], with this install's player id.
  Future<Result<ProgressSnapshot>> snapshot({required DateTime at});
}
