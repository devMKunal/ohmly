import 'package:get_it/get_it.dart';

import 'data/datasources/asset_level_catalog_data_source.dart';
import 'data/datasources/level_catalog_data_source.dart';
import 'data/repositories/level_catalog_repository_impl.dart';
import 'domain/repositories/level_catalog_repository.dart';
import 'domain/usecases/build_town.dart';
import 'domain/usecases/load_town.dart';
import 'presentation/bloc/street_cubit.dart';
import 'presentation/bloc/town_cubit.dart';

/// The town map and the chapter streets. Needs `LevelAssets`,
/// `ErrorReporter` and the progress feature registered first.
void registerTownFeature(GetIt di) {
  di
    ..registerLazySingleton<LevelCatalogDataSource>(
      () => AssetLevelCatalogDataSource(di()),
    )
    ..registerLazySingleton<LevelCatalogRepository>(
      () => LevelCatalogRepositoryImpl(di(), di()),
    )
    ..registerLazySingleton(() => const BuildTown())
    ..registerLazySingleton(() => LoadTown(di(), di(), di()))
    ..registerFactory(() => TownCubit(di()))
    ..registerFactory(() => StreetCubit(di()));
}
