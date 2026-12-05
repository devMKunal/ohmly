import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/level_progress.dart';
import '../../domain/entities/progress_snapshot.dart';
import '../../domain/repositories/progress_repository.dart';
import '../datasources/progress_local_data_source.dart';
import '../models/level_progress_model.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  const ProgressRepositoryImpl(this._source, this._reporter);

  final ProgressLocalDataSource _source;
  final ErrorReporter _reporter;

  @override
  Future<Result<LevelProgress>> save(LevelProgress result) => guard(() async {
    final saved = await _source.read(result.levelId);
    final best = saved == null ? result : saved.toEntity().merge(result);
    await _source.write(LevelProgressModel.fromEntity(best));
    return best;
  }, reporter: _reporter);

  @override
  Future<Result<LevelProgress?>> load(String levelId) => guard(
    () async => (await _source.read(levelId))?.toEntity(),
    reporter: _reporter,
  );

  @override
  Future<Result<Map<String, LevelProgress>>> loadAll() =>
      guard(() async => _byLevel(await _source.readAll()), reporter: _reporter);

  @override
  Future<Result<ProgressSnapshot>> snapshot({required DateTime at}) => guard(
    () async => ProgressSnapshot(
      playerId: await _source.playerId(),
      updatedAt: at,
      levels: _byLevel(await _source.readAll()),
    ),
    reporter: _reporter,
  );

  static Map<String, LevelProgress> _byLevel(List<LevelProgressModel> rows) =>
      Map.unmodifiable({for (final r in rows) r.levelId: r.toEntity()});
}
