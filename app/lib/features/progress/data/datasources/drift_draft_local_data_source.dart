import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/error/exceptions.dart';
import '../models/wire_list_codec.dart';
import 'draft_local_data_source.dart';

/// Drafts kept in the app's SQLite database (Drift).
class DriftDraftLocalDataSource implements DraftLocalDataSource {
  const DriftDraftLocalDataSource(this._db);

  final AppDatabase _db;

  @override
  Future<List<Wire>> read(String levelId) => _storage(() async {
    final row = await (_db.select(
      _db.levelDraftTable,
    )..where((t) => t.levelId.equals(levelId))).getSingleOrNull();
    return row == null ? const [] : WireListCodec.decode(row.wires);
  });

  @override
  Future<void> write(String levelId, List<Wire> wires, DateTime at) =>
      _storage(() async {
        if (wires.isEmpty) {
          await (_db.delete(
            _db.levelDraftTable,
          )..where((t) => t.levelId.equals(levelId))).go();
          return;
        }
        await _db
            .into(_db.levelDraftTable)
            .insertOnConflictUpdate(
              LevelDraftTableCompanion.insert(
                levelId: levelId,
                wires: WireListCodec.encode(wires),
                updatedAt: at,
              ),
            );
      });

  /// Database and parse errors become [StorageException].
  Future<T> _storage<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on Exception catch (e) {
      throw StorageException('$e');
    }
  }
}
