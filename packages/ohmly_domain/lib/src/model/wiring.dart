import 'terminal.dart';
import 'wire.dart';

/// The wires in a room: the level's given wires plus the player's.
///
/// Immutable. Given wires cannot be removed by the player. Hint wires are
/// player wires that are [locked]: they count against par like any placed
/// wire, but Undo and [remove] leave them alone (design doc, Hints: "places
/// one correct wire and locks it").
final class Wiring {
  Wiring({
    Iterable<Wire> given = const [],
    Iterable<Wire> placed = const [],
    Iterable<Wire> locked = const [],
  }) : this._from(Set.of(given), placed, locked);

  Wiring._from(Set<Wire> given, Iterable<Wire> placed, Iterable<Wire> locked)
    : given = Set.unmodifiable(given),
      placed = Set.unmodifiable({
        ...placed.where((w) => !given.contains(w)),
        ...locked.where((w) => !given.contains(w)),
      }),
      locked = Set.unmodifiable(locked.where((w) => !given.contains(w)));

  const Wiring._(this.given, this.placed, this.locked);

  static const empty = Wiring._(<Wire>{}, <Wire>{}, <Wire>{});

  final Set<Wire> given;

  /// Every wire the player has in the room, hint wires included, in the
  /// order they were placed.
  final Set<Wire> placed;

  /// The hint wires among [placed].
  final Set<Wire> locked;

  /// Every wire in the room.
  Iterable<Wire> get all => given.followedBy(placed);

  /// Wires the player placed; this is what counts against par.
  int get placedCount => placed.length;

  /// Placed wires the player may still take back.
  Iterable<Wire> get removable => placed.where((w) => !locked.contains(w));

  /// Wires landed on screw [t], given first.
  Iterable<Wire> at(TerminalRef t) => all.where((w) => w.touches(t));

  /// How many of [screws] have at least one wire.
  int landedCount(Iterable<TerminalRef> screws) =>
      screws.where((t) => at(t).isNotEmpty).length;

  bool contains(Wire w) => given.contains(w) || placed.contains(w);

  /// Adds a player wire. Adding a wire that is already there changes nothing.
  Wiring add(Wire w) => contains(w)
      ? this
      : Wiring._(given, Set.unmodifiable({...placed, w}), locked);

  /// Adds [w] as a locked hint wire. A player wire already there becomes
  /// locked; a given wire stays given.
  Wiring lock(Wire w) => given.contains(w) || locked.contains(w)
      ? this
      : Wiring._(
          given,
          Set.unmodifiable({...placed, w}),
          Set.unmodifiable({...locked, w}),
        );

  /// Removes a player wire. Given and locked wires stay.
  Wiring remove(Wire w) => placed.contains(w) && !locked.contains(w)
      ? Wiring._(given, Set.unmodifiable({...placed}..remove(w)), locked)
      : this;
}
