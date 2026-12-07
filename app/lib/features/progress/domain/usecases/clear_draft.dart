import '../../../../core/error/result.dart';
import '../../../../core/time/clock.dart';
import '../entities/wiring_draft.dart';
import '../repositories/draft_repository.dart';

/// Drops the draft for [levelId], for example once the level is passed.
class ClearDraft {
  const ClearDraft(this._repository, this._clock);

  final DraftRepository _repository;
  final Clock _clock;

  Future<Result<void>> call(String levelId) =>
      _repository.save(levelId, WiringDraft.empty, _clock.now());
}
