import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

/// Runs the level checks and the par solver on a level.
abstract interface class LevelReviewDataSource {
  Future<LevelReview> review(Level level);
}
