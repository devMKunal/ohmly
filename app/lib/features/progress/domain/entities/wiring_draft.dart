import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

/// Half-finished wiring of one level: the player's wires in the order they
/// were placed, and which of them are locked hint wires.
class WiringDraft extends Equatable {
  const WiringDraft({this.placed = const [], this.locked = const []});

  static const empty = WiringDraft();

  /// Every player wire in order, hint wires included.
  final List<Wire> placed;

  /// The hint wires among [placed].
  final List<Wire> locked;

  bool get isEmpty => placed.isEmpty;

  @override
  List<Object?> get props => [placed, locked];
}
