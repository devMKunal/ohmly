import 'package:get_it/get_it.dart';

import 'domain/usecases/load_chapter_finale.dart';
import 'presentation/bloc/chapter_finale_cubit.dart';

/// The chapter finale. Needs the town feature registered first.
void registerChapterFinaleFeature(GetIt di) {
  di
    ..registerLazySingleton(() => LoadChapterFinale(di()))
    ..registerFactory(() => ChapterFinaleCubit(di()));
}
