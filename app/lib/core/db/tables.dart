import 'package:drift/drift.dart';

/// Best result per level. One row per level the player has passed.
@DataClassName('LevelProgressRow')
class LevelProgressTable extends Table {
  @override
  String get tableName => 'level_progress';

  TextColumn get levelId => text()();
  BoolColumn get solved => boolean()();
  BoolColumn get withinPar => boolean()();
  BoolColumn get noHints => boolean()();

  /// Fewest wires placed in a passing run.
  IntColumn get bestWires => integer()();
  DateTimeColumn get updatedAt => dateTime()();

  /// The wires placed in that best run, in order, as JSON
  /// (`[["db.P","s1.C"], ...]`). Added in schema 2.
  TextColumn get bestWiring => text().withDefault(const Constant('[]'))();

  @override
  Set<Column<Object>> get primaryKey => {levelId};
}

/// Half-finished wiring per level, so leaving mid-level loses nothing.
/// Device-only: never part of the progress snapshot. Added in schema 2.
@DataClassName('LevelDraftRow')
class LevelDraftTable extends Table {
  @override
  String get tableName => 'level_draft';

  TextColumn get levelId => text()();

  /// Placed wires in order, same JSON as `bestWiring`.
  TextColumn get wires => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {levelId};
}

/// Small key-value facts about this install, such as the player id.
@DataClassName('MetaRow')
class MetaTable extends Table {
  @override
  String get tableName => 'meta';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
