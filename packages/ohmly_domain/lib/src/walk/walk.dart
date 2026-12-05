import '../routing/lane_map.dart';

/// Which kind of room the walk is in (design doc: staircase, corridor and
/// godown levels play a walk).
enum WalkKind {
  stairs,
  corridor,
  godown;

  /// Parses level-file values: `stairs`, `corridor`, `godown`.
  static WalkKind parse(String value) => values.firstWhere(
    (e) => e.name == value,
    orElse: () =>
        throw FormatException('Expected stairs, corridor or godown', value),
  );
}

/// One point on the walker's path, in scene metres (the point between the
/// feet). A point with [flip] is a stop: the walker flips that switch there.
final class WalkPoint {
  const WalkPoint(this.at, {this.flip});

  final LanePoint at;

  /// The switch flipped at this point, or null to walk on.
  final String? flip;

  bool get isStop => flip != null;

  @override
  bool operator ==(Object other) =>
      other is WalkPoint && other.at == at && other.flip == flip;

  @override
  int get hashCode => Object.hash(at, flip);

  @override
  String toString() =>
      flip == null ? 'WalkPoint($at)' : 'WalkPoint($at, $flip)';
}

/// The Walk · Test walk of a level: a person enters, walks [path] and flips
/// the switches of [steps] in order, the way the room is really used.
///
/// Level file: `walk: {kind, steps: ["s1", "s2"], path: [[x, y], [x, y,
/// "s1"], ...]}`. [steps] is the design doc's field; the path's stops must
/// name the same switches in the same order.
final class Walk {
  Walk({required this.kind, required List<WalkPoint> path})
    : path = List.unmodifiable(path) {
    if (this.path.isEmpty) {
      throw ArgumentError.value(path, 'path', 'A walk needs a path');
    }
    if (this.path.first.isStop) {
      throw ArgumentError.value(
        path,
        'path',
        'The walk starts at a door, not a switch',
      );
    }
  }

  final WalkKind kind;
  final List<WalkPoint> path;

  /// The switches flipped, in order.
  List<String> get steps => [for (final p in path) ?p.flip];

  @override
  String toString() => 'Walk(${kind.name}, $steps)';
}
