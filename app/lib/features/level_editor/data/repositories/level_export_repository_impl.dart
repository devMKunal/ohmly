import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/exported_level.dart';
import '../../domain/repositories/level_export_repository.dart';
import '../datasources/level_export_data_source.dart';
import '../models/level_file_model.dart';

class LevelExportRepositoryImpl implements LevelExportRepository {
  const LevelExportRepositoryImpl(this._sink, this._reporter);

  final LevelExportDataSource _sink;
  final ErrorReporter _reporter;

  @override
  Future<Result<ExportedLevel>> export(Level level) => guard(() async {
    final file = LevelFileModel(level);
    final exported = ExportedLevel(
      fileName: file.fileName,
      text: file.encode(),
    );
    await _sink.write(exported.fileName, exported.text);
    return exported;
  }, reporter: _reporter);
}
