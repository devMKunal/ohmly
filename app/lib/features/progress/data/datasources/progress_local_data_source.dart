import '../models/level_progress_model.dart';

/// Raw reads and writes of saved progress on this device. May throw
/// `StorageException`; the repository turns that into a `Failure`.
abstract interface class ProgressLocalDataSource {
  Future<LevelProgressModel?> read(String levelId);

  Future<List<LevelProgressModel>> readAll();

  /// Inserts or replaces the row for `progress.levelId`.
  Future<void> write(LevelProgressModel progress);

  /// This install's player id, made and stored on first call.
  Future<String> playerId();
}
