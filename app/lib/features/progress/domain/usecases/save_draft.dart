import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/result.dart';
import '../../../../core/time/clock.dart';
import '../repositories/draft_repository.dart';

/// Keeps the player's placed wires for [levelId]. Called after every wiring
/// change; no wires clears the draft.
class SaveDraft {
  const SaveDraft(this._repository, this._clock);

  final DraftRepository _repository;
  final Clock _clock;

  Future<Result<void>> call(String levelId, Wiring wiring) =>
      _repository.save(levelId, wiring.placed.toList(), _clock.now());
}
