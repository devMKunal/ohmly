import 'dart:isolate';

import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import 'level_review_data_source.dart';

/// Reviews on a background isolate: the solver's search can take seconds
/// on a big level, and the editor must keep drawing meanwhile.
class IsolateLevelReviewDataSource implements LevelReviewDataSource {
  const IsolateLevelReviewDataSource(this._reviewer);

  final LevelReviewer _reviewer;

  @override
  Future<LevelReview> review(Level level) {
    final reviewer = _reviewer;
    return Isolate.run(() => reviewer.review(level));
  }
}
