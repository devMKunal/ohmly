import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/result.dart';
import '../entities/exported_level.dart';

/// Writes a level file and hands it to the author. Never throws.
abstract interface class LevelExportRepository {
  Future<Result<ExportedLevel>> export(Level level);
}
