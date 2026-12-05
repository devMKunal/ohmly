import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/result.dart';
import '../../../../core/time/clock.dart';
import '../entities/level_progress.dart';
import '../repositories/progress_repository.dart';

/// Saves a finished Walk · Test. Failed tests earn nothing (no farming by
/// spamming Test), so they save nothing and give `Ok(null)`.
class RecordLevelResult {
  const RecordLevelResult(this._repository, this._clock);

  final ProgressRepository _repository;
  final Clock _clock;

  Future<Result<LevelProgress?>> call({
    required String levelId,
    required Bulbs bulbs,
    required Wiring wiring,
  }) async {
    if (!bulbs.solved) return const Ok(null);
    return _repository.save(
      LevelProgress(
        levelId: levelId,
        bulbs: bulbs,
        bestWires: wiring.placedCount,
        updatedAt: _clock.now(),
        bestWiring: wiring.placed.toList(),
      ),
    );
  }
}
