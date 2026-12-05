import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/editor_start.dart';
import '../../domain/repositories/level_library_repository.dart';
import '../datasources/level_file_data_source.dart';
import '../datasources/scene_catalog_data_source.dart';
import '../models/level_file_model.dart';

class LevelLibraryRepositoryImpl implements LevelLibraryRepository {
  const LevelLibraryRepositoryImpl(this._files, this._scenes, this._reporter);

  final LevelFileDataSource _files;
  final SceneCatalogDataSource _scenes;
  final ErrorReporter _reporter;

  @override
  Future<Result<EditorStart>> start() => guard(
    () async =>
        EditorStart(levelIds: await _files.ids(), scenes: _scenes.scenes()),
    reporter: _reporter,
  );

  @override
  Future<Result<Level>> open(String levelId) => guard(
    () async => LevelFileModel.fromJson(await _files.read(levelId)).toEntity(),
    reporter: _reporter,
  );
}
