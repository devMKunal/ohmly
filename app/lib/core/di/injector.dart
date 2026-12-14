import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show ModalRoute, RouteObserver;
import 'package:drift_flutter/drift_flutter.dart';
import 'package:get_it/get_it.dart';

import '../../features/chapter_finale/chapter_finale_injection.dart';
import '../../features/hints/hints_injection.dart';
import '../../features/progress/progress_injection.dart';
import '../../features/room/room_injection.dart';
import '../../features/town/town_injection.dart';
import '../../features/level_editor/level_editor_injection.dart';
import '../config/flavor.dart';
import '../content/level_assets.dart';
import '../db/app_database.dart';
import '../error/error_reporter.dart';
import '../id/id_generator.dart';
import '../time/clock.dart';

final getIt = GetIt.instance;

/// The on-device database file (no extension; drift_flutter adds it).
const _databaseName = 'ohmly';

/// Registers shared services, then each feature's own module. A new feature
/// adds one `registerXFeature(getIt)` line. Tests call [GetIt.reset] and
/// register fakes instead, or pass an in-memory [database].
void configureDependencies(Flavor flavor, {QueryExecutor? database}) {
  getIt
    ..registerSingleton<Flavor>(flavor)
    ..registerSingleton<ErrorReporter>(const DebugErrorReporter())
    ..registerSingleton<Clock>(const SystemClock())
    ..registerLazySingleton<IdGenerator>(UuidV4Generator.new)
    ..registerLazySingleton(() => LevelAssets(rootBundle))
    // Lets a screen notice when the player comes back to it.
    ..registerLazySingleton<RouteObserver<ModalRoute<void>>>(RouteObserver.new)
    ..registerLazySingleton<AppDatabase>(
      () => AppDatabase(database ?? driftDatabase(name: _databaseName)),
      dispose: (db) => db.close(),
    );

  registerProgressFeature(getIt);
  registerHintsFeature(getIt);
  registerTownFeature(getIt);
  registerRoomFeature(getIt);
  registerChapterFinaleFeature(getIt);
  // Dev builds only; the editor and its tools are tree-shaken from prod.
  if (Flavor.isDev) registerLevelEditorFeature(getIt);
}
