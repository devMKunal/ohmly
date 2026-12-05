import '../level/level.dart';

/// Why the level editor refused an edit.
enum EditRefusal {
  unknownFitting,
  unknownNode,
  nodeInUse,
  sameNode,
  laneExists,
  unknownLane,
  badTracks,
  unknownTerminal,
  wireExists,
  notASwitch,
  notALoad,
  badPosition,
  emptyCase,
  walkStartsAtStop,
  noWalk,
  noSuchItem,
  badId,
  badPar,
}

/// What applying a [LevelEdit] gave: the changed level, or why not.
sealed class EditOutcome {
  const EditOutcome();
}

final class Edited extends EditOutcome {
  const Edited(this.level);

  final Level level;
}

final class Refused extends EditOutcome {
  const Refused(this.reason);

  final EditRefusal reason;

  @override
  String toString() => 'Refused(${reason.name})';
}
