import 'package:drift/drift.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/wiring_draft.dart';
import '../models/wire_list_codec.dart';
import 'draft_local_data_source.dart';

/// Drafts kept in the app's SQLite database (Drift).
class DriftDraftLocalDataSource implements DraftLocalDataSource {
  const DriftDraftLocalDataSource(this._db);

  final AppDatabase _db;

  @override
  Future<WiringDraft> read(String levelId) => _storage(() async {
    final row = await (_db.select(
      _db.levelDraftTable,
    )..where((t) => t.levelId.equals(levelId))).getSingleOrNull();
    return row == null
        ? WiringDraft.empty
        : WiringDraft(
            placed: WireListCodec.decode(row.wires),
            locked: WireListCodec.decode(row.locked),
          );
  });

  @override
  Future<void> write(String levelId, WiringDraft draft, DateTime at) =>
      _storage(() async {
        if (draft.isEmpty) {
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
                wires: WireListCodec.encode(draft.placed),
                locked: Value(WireListCodec.encode(draft.locked)),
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
