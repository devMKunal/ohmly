import '../entities/room.dart';

/// Flips one switch and returns the new positions. Unknown ids or
/// non-switch fittings leave the positions unchanged.
class FlipSwitch {
  Map<String, int> call(Room room, Map<String, int> states, String switchId) {
    final fitting = room.switches.where((f) => f.id == switchId).firstOrNull;
    if (fitting == null) return states;
    return Map.unmodifiable({
      ...states,
      switchId: fitting.kind.nextState(states[switchId] ?? 0),
    });
  }
}
