import '../../../../core/error/result.dart';
import '../entities/editor_start.dart';
import '../repositories/level_library_repository.dart';

/// The bundled levels and scene art to start editing from.
class LoadEditorStart {
  const LoadEditorStart(this._library);

  final LevelLibraryRepository _library;

  Future<Result<EditorStart>> call() => _library.start();
}
