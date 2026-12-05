import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/result.dart';
import '../repositories/draft_repository.dart';

/// The wires the player had placed when they last left [levelId].
class LoadDraft {
  const LoadDraft(this._repository);

  final DraftRepository _repository;

  Future<Result<List<Wire>>> call(String levelId) => _repository.load(levelId);
}
