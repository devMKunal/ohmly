import 'package:drift/drift.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/error/exceptions.dart';
import '../models/hint_wallet_model.dart';
import 'hint_wallet_local_data_source.dart';

/// The wallet as the single row of the `hint_wallet` table.
class DriftHintWalletLocalDataSource implements HintWalletLocalDataSource {
  const DriftHintWalletLocalDataSource(this._db);

  /// The one row's key.
  static const _rowId = 1;

  final AppDatabase _db;

  @override
  Future<HintWalletModel?> read() => _storage(() async {
    final row = await (_db.select(
      _db.hintWalletTable,
    )..where((t) => t.id.equals(_rowId))).getSingleOrNull();
    return row == null ? null : HintWalletModel.fromRow(row);
  });

  @override
  Future<void> write(HintWalletModel wallet) => _storage(
    () => _db
        .into(_db.hintWalletTable)
        .insertOnConflictUpdate(
          HintWalletTableCompanion.insert(
            id: const Value(_rowId),
            freeTokens: wallet.freeTokens,
            bonusTokens: wallet.bonusTokens,
            refillDay: wallet.refillDay,
            streakDays: wallet.streakDays,
            lastPlayedDay: Value(wallet.lastPlayedDay),
          ),
        ),
  );

  /// Database errors become [StorageException].
  Future<T> _storage<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on Exception catch (e) {
      throw StorageException('$e');
    }
  }
}
