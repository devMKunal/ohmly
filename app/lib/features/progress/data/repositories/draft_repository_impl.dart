import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/wiring_draft.dart';
import '../../domain/repositories/draft_repository.dart';
import '../datasources/draft_local_data_source.dart';

class DraftRepositoryImpl implements DraftRepository {
  const DraftRepositoryImpl(this._source, this._reporter);

  final DraftLocalDataSource _source;
  final ErrorReporter _reporter;

  @override
  Future<Result<WiringDraft>> load(String levelId) =>
      guard(() => _source.read(levelId), reporter: _reporter);

  @override
  Future<Result<void>> save(String levelId, WiringDraft draft, DateTime at) =>
      guard(() => _source.write(levelId, draft, at), reporter: _reporter);
}
