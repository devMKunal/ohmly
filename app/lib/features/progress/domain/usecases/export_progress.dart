import '../../../../core/error/result.dart';
import '../../../../core/time/clock.dart';
import '../entities/progress_snapshot.dart';
import '../repositories/progress_repository.dart';

/// One snapshot of all progress, ready for backup or a future account.
class ExportProgress {
  const ExportProgress(this._repository, this._clock);

  final ProgressRepository _repository;
  final Clock _clock;

  Future<Result<ProgressSnapshot>> call() =>
      _repository.snapshot(at: _clock.now());
}
