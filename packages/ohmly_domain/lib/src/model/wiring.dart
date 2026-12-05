import 'terminal.dart';
import 'wire.dart';

/// The wires in a room: the level's given wires plus the player's.
///
/// Immutable. Given wires cannot be removed by the player; hint wires are
/// locked the same way.
final class Wiring {
  Wiring({Iterable<Wire> given = const [], Iterable<Wire> placed = const []})
    : given = Set.unmodifiable(given),
      placed = Set.unmodifiable(placed.where((w) => !given.contains(w)));

  const Wiring._(this.given, this.placed);

  static const empty = Wiring._(<Wire>{}, <Wire>{});

  final Set<Wire> given;
  final Set<Wire> placed;

  /// Every wire in the room.
  Iterable<Wire> get all => given.followedBy(placed);

  /// Wires the player placed; this is what counts against par.
  int get placedCount => placed.length;

  /// Wires landed on screw [t], given first.
  Iterable<Wire> at(TerminalRef t) => all.where((w) => w.touches(t));

  /// How many of [screws] have at least one wire.
  int landedCount(Iterable<TerminalRef> screws) =>
      screws.where((t) => at(t).isNotEmpty).length;

  bool contains(Wire w) => given.contains(w) || placed.contains(w);

  /// Adds a player wire. Adding a wire that is already there changes nothing.
  Wiring add(Wire w) =>
      contains(w) ? this : Wiring._(given, Set.unmodifiable({...placed, w}));

  /// Removes a player wire. Given wires stay.
  Wiring remove(Wire w) => placed.contains(w)
      ? Wiring._(given, Set.unmodifiable({...placed}..remove(w)))
      : this;
}
