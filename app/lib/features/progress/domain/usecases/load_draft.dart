import '../../../../core/error/result.dart';
import '../entities/wiring_draft.dart';
import '../repositories/draft_repository.dart';

/// The wires the player had placed when they last left [levelId], hint
/// wires marked.
class LoadDraft {
  const LoadDraft(this._repository);

  final DraftRepository _repository;

  Future<Result<WiringDraft>> call(String levelId) => _repository.load(levelId);
}
