import '../../../../core/error/result.dart';
import '../entities/wiring_draft.dart';

/// Half-finished wiring, kept per level on this device only.
abstract interface class DraftRepository {
  /// The draft; [WiringDraft.empty] when there is none.
  Future<Result<WiringDraft>> load(String levelId);

  /// Replaces the draft, stamped [at]; an empty one clears it.
  Future<Result<void>> save(String levelId, WiringDraft draft, DateTime at);
}
