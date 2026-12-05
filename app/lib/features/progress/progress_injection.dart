import 'package:get_it/get_it.dart';

import 'data/datasources/drift_progress_local_data_source.dart';
import 'data/datasources/progress_local_data_source.dart';
import 'data/repositories/progress_repository_impl.dart';
import 'domain/repositories/progress_repository.dart';
import 'domain/usecases/export_progress.dart';
import 'domain/usecases/load_all_progress.dart';
import 'domain/usecases/record_level_result.dart';

/// Saved progress. Needs the shared `AppDatabase`, `Clock`,
/// `IdGenerator` and `ErrorReporter` from `configureDependencies`.
void registerProgressFeature(GetIt di) {
  di
    ..registerLazySingleton<ProgressLocalDataSource>(
      () => DriftProgressLocalDataSource(di(), di()),
    )
    ..registerLazySingleton<ProgressRepository>(
      () => ProgressRepositoryImpl(di(), di()),
    )
    ..registerLazySingleton(() => RecordLevelResult(di(), di()))
    ..registerLazySingleton(() => LoadAllProgress(di()))
    ..registerLazySingleton(() => ExportProgress(di(), di()));
}
