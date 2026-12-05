import '../../../../core/db/app_database.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/id/id_generator.dart';
import '../models/level_progress_model.dart';
import 'progress_local_data_source.dart';

/// Progress kept in the app's SQLite database (Drift).
class DriftProgressLocalDataSource implements ProgressLocalDataSource {
  const DriftProgressLocalDataSource(this._db, this._ids);

  final AppDatabase _db;
  final IdGenerator _ids;

  static const _playerIdKey = 'player_id';

  @override
  Future<LevelProgressModel?> read(String levelId) => _storage(() async {
    final row = await (_db.select(
      _db.levelProgressTable,
    )..where((t) => t.levelId.equals(levelId))).getSingleOrNull();
    return row == null ? null : LevelProgressModel.fromRow(row);
  });

  @override
  Future<List<LevelProgressModel>> readAll() => _storage(() async {
    final rows = await _db.select(_db.levelProgressTable).get();
    return [for (final r in rows) LevelProgressModel.fromRow(r)];
  });

  @override
  Future<void> write(LevelProgressModel progress) => _storage(
    () => _db
        .into(_db.levelProgressTable)
        .insertOnConflictUpdate(progress.toCompanion()),
  );

  @override
  Future<String> playerId() => _storage(
    () => _db.transaction(() async {
      final row = await (_db.select(
        _db.metaTable,
      )..where((t) => t.key.equals(_playerIdKey))).getSingleOrNull();
      if (row != null) return row.value;
      final id = _ids.newId();
      await _db
          .into(_db.metaTable)
          .insert(MetaTableCompanion.insert(key: _playerIdKey, value: id));
      return id;
    }),
  );

  /// Database errors become [StorageException]; programming errors pass
  /// through to the repository's `guard`, which reports them.
  Future<T> _storage<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on Exception catch (e) {
      throw StorageException('$e');
    }
  }
}
