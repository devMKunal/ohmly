import 'package:ohmly_tools/ohmly_tools.dart';

import '../../../../core/error/result.dart';
import '../entities/room.dart';

/// Finds the wire a Hint would place in a room as wired now.
abstract interface class HintRepository {
  Future<Result<HintOutcome>> find(Room room);
}
