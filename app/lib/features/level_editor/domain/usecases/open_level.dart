import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/result.dart';
import '../repositories/level_library_repository.dart';

/// Opens a bundled level for editing.
class OpenLevel {
  const OpenLevel(this._library);

  final LevelLibraryRepository _library;

  Future<Result<Level>> call(String levelId) => _library.open(levelId);
}
