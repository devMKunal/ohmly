import 'package:get_it/get_it.dart';

import 'data/datasources/draft_local_data_source.dart';
import 'data/datasources/drift_draft_local_data_source.dart';
import 'data/datasources/drift_progress_local_data_source.dart';
import 'data/datasources/progress_local_data_source.dart';
import 'data/repositories/draft_repository_impl.dart';
import 'data/repositories/progress_repository_impl.dart';
import 'domain/repositories/draft_repository.dart';
import 'domain/repositories/progress_repository.dart';
import 'domain/usecases/clear_draft.dart';
import 'domain/usecases/export_progress.dart';
import 'domain/usecases/load_all_progress.dart';
import 'domain/usecases/load_draft.dart';
import 'domain/usecases/load_level_progress.dart';
import 'domain/usecases/record_level_result.dart';
import 'domain/usecases/save_draft.dart';

/// Saved progress and half-finished drafts. Needs the shared `AppDatabase`, `Clock`,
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
    ..registerLazySingleton(() => ExportProgress(di(), di()))
    ..registerLazySingleton(() => LoadLevelProgress(di()))
    ..registerLazySingleton<DraftLocalDataSource>(
      () => DriftDraftLocalDataSource(di()),
    )
    ..registerLazySingleton<DraftRepository>(
      () => DraftRepositoryImpl(di(), di()),
    )
    ..registerLazySingleton(() => LoadDraft(di()))
    ..registerLazySingleton(() => SaveDraft(di(), di()))
    ..registerLazySingleton(() => ClearDraft(di(), di()));
}
