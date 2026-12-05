import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// The one local database (offline-first: progress lives on the phone and
/// travels with Android Auto Backup). Features read it through their own
/// data sources, never directly from widgets or blocs.
@DriftDatabase(tables: [LevelProgressTable, MetaTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;
}
