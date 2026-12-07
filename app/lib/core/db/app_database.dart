import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [LevelProgressTable, MetaTable, LevelDraftTable, HintWalletTable],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Bump with every table change and add a step to [migration].
  /// 1: level_progress, meta. 2: level_progress.best_wiring, level_draft.
  /// 3: level_draft.locked, hint_wallet.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(levelProgressTable, levelProgressTable.bestWiring);
        await m.createTable(levelDraftTable);
      }
      if (from < 3) {
        // A draft table made in step 2 above already has the column.
        if (from >= 2) {
          await m.addColumn(levelDraftTable, levelDraftTable.locked);
        }
        await m.createTable(hintWalletTable);
      }
    },
  );
}
