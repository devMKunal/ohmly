import 'package:ohmly_tools/ohmly_tools.dart';

import '../../../../core/error/result.dart';
import '../entities/room.dart';
import '../repositories/hint_repository.dart';

/// One correct wire for the room as wired now, or why there is none.
class FindHint {
  const FindHint(this._repository);

  final HintRepository _repository;

  Future<Result<HintOutcome>> call(Room room) => _repository.find(room);
}
