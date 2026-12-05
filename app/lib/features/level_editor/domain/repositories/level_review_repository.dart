import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import '../../../../core/error/result.dart';

/// The level checks CI runs, plus the solver's par. Never throws.
abstract interface class LevelReviewRepository {
  Future<Result<LevelReview>> review(Level level);
}
