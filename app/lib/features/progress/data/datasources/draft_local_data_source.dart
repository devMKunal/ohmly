import '../../domain/entities/wiring_draft.dart';

/// Half-finished wiring per level on this device. May throw
/// `StorageException`.
abstract interface class DraftLocalDataSource {
  /// The saved draft, or [WiringDraft.empty] if there is none.
  Future<WiringDraft> read(String levelId);

  /// Replaces the draft; an empty one deletes it.
  Future<void> write(String levelId, WiringDraft draft, DateTime at);
}
