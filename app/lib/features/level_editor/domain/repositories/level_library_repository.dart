import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/result.dart';
import '../entities/editor_start.dart';

/// The levels and scenes the editor can start from. Never throws.
abstract interface class LevelLibraryRepository {
  Future<Result<EditorStart>> start();

  Future<Result<Level>> open(String levelId);
}
