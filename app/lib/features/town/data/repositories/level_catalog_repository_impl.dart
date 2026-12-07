import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/level_entry.dart';
import '../../domain/repositories/level_catalog_repository.dart';
import '../datasources/level_catalog_data_source.dart';

class LevelCatalogRepositoryImpl implements LevelCatalogRepository {
  const LevelCatalogRepositoryImpl(this._source, this._reporter);

  final LevelCatalogDataSource _source;
  final ErrorReporter _reporter;

  @override
  Future<Result<List<LevelEntry>>> loadAll() => guard(
    () async => [for (final m in await _source.readAll()) m.toEntity()],
    reporter: _reporter,
  );
}
