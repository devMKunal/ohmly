import 'package:ohmly_domain/ohmly_domain.dart';

/// Half-finished wiring per level on this device. May throw
/// `StorageException`.
abstract interface class DraftLocalDataSource {
  /// The saved placed wires in order, or empty if there is no draft.
  Future<List<Wire>> read(String levelId);

  /// Replaces the draft; an empty list deletes it.
  Future<void> write(String levelId, List<Wire> wires, DateTime at);
}
