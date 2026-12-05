import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import '../../../../core/error/result.dart';
import '../repositories/level_review_repository.dart';

/// Runs the CI level checks and the par solver on the level being edited.
class ReviewLevel {
  const ReviewLevel(this._repository);

  final LevelReviewRepository _repository;

  Future<Result<LevelReview>> call(Level level) => _repository.review(level);
}
