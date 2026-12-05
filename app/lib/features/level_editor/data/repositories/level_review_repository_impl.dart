import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/result.dart';
import '../../domain/repositories/level_review_repository.dart';
import '../datasources/level_review_data_source.dart';

class LevelReviewRepositoryImpl implements LevelReviewRepository {
  const LevelReviewRepositoryImpl(this._source, this._reporter);

  final LevelReviewDataSource _source;
  final ErrorReporter _reporter;

  @override
  Future<Result<LevelReview>> review(Level level) =>
      guard(() => _source.review(level), reporter: _reporter);
}
