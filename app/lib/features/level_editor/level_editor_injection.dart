import 'package:get_it/get_it.dart';
import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import '../../core/constants/app_constants.dart';
import 'data/datasources/asset_level_file_data_source.dart';
import 'data/datasources/clipboard_level_export_data_source.dart';
import 'data/datasources/isolate_level_review_data_source.dart';
import 'data/datasources/level_export_data_source.dart';
import 'data/datasources/level_file_data_source.dart';
import 'data/datasources/level_review_data_source.dart';
import 'data/datasources/scene_catalog_data_source.dart';
import 'data/repositories/level_export_repository_impl.dart';
import 'data/repositories/level_library_repository_impl.dart';
import 'data/repositories/level_review_repository_impl.dart';
import 'domain/repositories/level_export_repository.dart';
import 'domain/repositories/level_library_repository.dart';
import 'domain/repositories/level_review_repository.dart';
import 'domain/usecases/apply_level_edit.dart';
import 'domain/usecases/export_level.dart';
import 'domain/usecases/find_at.dart';
import 'domain/usecases/load_editor_start.dart';
import 'domain/usecases/open_level.dart';
import 'domain/usecases/review_level.dart';
import 'domain/usecases/start_new_level.dart';
import 'presentation/bloc/level_editor_bloc.dart';

/// The debug level editor (dev builds only; `configureDependencies` calls
/// this behind `Flavor.isDev`). Opens the bundled levels, checks them with
/// the same level tools CI runs, and exports level files to the clipboard.
void registerLevelEditorFeature(GetIt di) {
  di
    ..registerLazySingleton<LevelFileDataSource>(
      () => AssetLevelFileDataSource(di()),
    )
    ..registerLazySingleton<SceneCatalogDataSource>(BundledSceneCatalog.new)
    ..registerLazySingleton<LevelReviewDataSource>(
      () => const IsolateLevelReviewDataSource(
        LevelReviewer(searchFloor: EditorLimits.solverSearchFloor),
      ),
    )
    ..registerLazySingleton<LevelExportDataSource>(
      ClipboardLevelExportDataSource.new,
    )
    ..registerLazySingleton<LevelLibraryRepository>(
      () => LevelLibraryRepositoryImpl(di(), di(), di()),
    )
    ..registerLazySingleton<LevelReviewRepository>(
      () => LevelReviewRepositoryImpl(di(), di()),
    )
    ..registerLazySingleton<LevelExportRepository>(
      () => LevelExportRepositoryImpl(di(), di()),
    )
    ..registerLazySingleton(() => LoadEditorStart(di()))
    ..registerLazySingleton(() => OpenLevel(di()))
    ..registerLazySingleton(StartNewLevel.new)
    ..registerLazySingleton(LevelEditor.new)
    ..registerLazySingleton(() => ApplyLevelEdit(di()))
    ..registerLazySingleton(LevelHitTester.new)
    ..registerLazySingleton(() => FindAt(di()))
    ..registerLazySingleton(() => ReviewLevel(di()))
    ..registerLazySingleton(() => ExportLevel(di()))
    ..registerFactory(
      () => LevelEditorBloc(
        loadStart: di(),
        openLevel: di(),
        startNew: di(),
        applyEdit: di(),
        findAt: di(),
        review: di(),
        export: di(),
      ),
    );
}
