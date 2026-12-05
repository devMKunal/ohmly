import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/result.dart';
import '../entities/exported_level.dart';
import '../repositories/level_export_repository.dart';

/// Writes the level file and hands it over (dev builds: the clipboard).
class ExportLevel {
  const ExportLevel(this._repository);

  final LevelExportRepository _repository;

  Future<Result<ExportedLevel>> call(Level level) => _repository.export(level);
}
