import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/result.dart';

/// Half-finished wiring, kept per level on this device only.
abstract interface class DraftRepository {
  /// Placed wires in order; empty when there is no draft.
  Future<Result<List<Wire>>> load(String levelId);

  /// Replaces the draft, stamped [at]; an empty list clears it.
  Future<Result<void>> save(String levelId, List<Wire> wires, DateTime at);
}
