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

  /// Placed wires in order, same JSON as `bestWiring`. Hint wires are in
  /// here too.
  TextColumn get wires => text()();

  /// The hint wires among [wires] (locked: Undo leaves them), same JSON.
  /// Added in schema 3.
  TextColumn get locked => text().withDefault(const Constant('[]'))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {levelId};
}

/// Hint tokens on this install: one row (id 1). Device-only, never synced
/// (design: "tokens not synced"). Days are local calendar days since
/// 1 Jan 1970 (`LocalDay`). Added in schema 3.
@DataClassName('HintWalletRow')
class HintWalletTable extends Table {
  @override
  String get tableName => 'hint_wallet';

  IntColumn get id => integer()();

  /// Today's free tokens left.
  IntColumn get freeTokens => integer()();

  /// Streak tokens, kept across days.
  IntColumn get bonusTokens => integer()();

  /// The day the free tokens were last topped up.
  IntColumn get refillDay => integer()();

  /// Days in a row ending on [lastPlayedDay] with a passed Walk · Test.
  IntColumn get streakDays => integer()();
  IntColumn get lastPlayedDay => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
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
