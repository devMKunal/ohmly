import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/result.dart';
import '../../domain/repositories/draft_repository.dart';
import '../datasources/draft_local_data_source.dart';

class DraftRepositoryImpl implements DraftRepository {
  const DraftRepositoryImpl(this._source, this._reporter);

  final DraftLocalDataSource _source;
  final ErrorReporter _reporter;

  @override
  Future<Result<List<Wire>>> load(String levelId) =>
      guard(() => _source.read(levelId), reporter: _reporter);

  @override
  Future<Result<void>> save(String levelId, List<Wire> wires, DateTime at) =>
      guard(() => _source.write(levelId, wires, at), reporter: _reporter);
}
