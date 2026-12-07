import '../level/scene_ref.dart';
import '../model/fitting_kind.dart';
import '../model/scenario.dart';
import '../model/wire.dart';
import '../routing/lane_map.dart';
import '../walk/walk.dart';

/// One change an author makes to a level in the level editor. Apply it
/// with [LevelEditor.apply]; positions are in scene metres.
sealed class LevelEdit {
  const LevelEdit();
}

/// Puts a new fitting of [kind] at [at]. It gets the next free id for its
/// kind (`s1`, `s2`, `lamp1`, `db`), its own anchor and a lane node there.
final class AddFitting extends LevelEdit {
  const AddFitting(this.kind, this.at);

  final FittingKind kind;
  final LanePoint at;
}

/// Moves a fitting (its lane node) to [to].
final class MoveFitting extends LevelEdit {
  const MoveFitting(this.fittingId, this.to);

  final String fittingId;
  final LanePoint to;
}

/// Removes a fitting and everything that names it: its given wires, its
/// toggles and case entries, and its walk stops (they become plain walk
/// points). Its lane node stays if lanes still run through it.
final class RemoveFitting extends LevelEdit {
  const RemoveFitting(this.fittingId);

  final String fittingId;
}

/// Adds a plain lane node (a corner or a junction of lanes) at [at].
final class AddLaneNode extends LevelEdit {
  const AddLaneNode(this.at);

  final LanePoint at;
}

final class MoveLaneNode extends LevelEdit {
  const MoveLaneNode(this.nodeId, this.to);

  final String nodeId;
  final LanePoint to;
}

/// Removes a lane node and its lanes. Refused while a fitting sits on it.
final class RemoveLaneNode extends LevelEdit {
  const RemoveLaneNode(this.nodeId);

  final String nodeId;
}

/// Runs a lane from [a] to [b] with room for [tracks] wires. Its wall side
/// starts as "down" for a level lane (wires hang below the ceiling) and
/// "right" for an upright one; [FlipLaneSide] swaps it.
final class ConnectLanes extends LevelEdit {
  const ConnectLanes(this.a, this.b, {required this.tracks});

  final String a;
  final String b;
  final int tracks;
}

/// Stacks the lane's tracks out to the other side.
final class FlipLaneSide extends LevelEdit {
  const FlipLaneSide(this.a, this.b);

  final String a;
  final String b;
}

final class SetLaneTracks extends LevelEdit {
  const SetLaneTracks(this.a, this.b, this.tracks);

  final String a;
  final String b;
  final int tracks;
}

final class RemoveLane extends LevelEdit {
  const RemoveLane(this.a, this.b);

  final String a;
  final String b;
}

/// A wire already in the room when the level opens.
final class AddGivenWire extends LevelEdit {
  const AddGivenWire(this.wire);

  final Wire wire;
}

final class RemoveGivenWire extends LevelEdit {
  const RemoveGivenWire(this.wire);

  final Wire wire;
}

/// Adds a point to the end of the walk; with [flip], the walker flips that
/// switch there. Starts a walk of [kind] if the level has none.
final class AddWalkPoint extends LevelEdit {
  const AddWalkPoint(this.at, {this.flip, this.kind = WalkKind.stairs});

  final LanePoint at;
  final String? flip;
  final WalkKind kind;
}

final class MoveWalkPoint extends LevelEdit {
  const MoveWalkPoint(this.index, this.to);

  final int index;
  final LanePoint to;
}

/// Removes one walk point; removing the last one removes the walk.
final class RemoveWalkPoint extends LevelEdit {
  const RemoveWalkPoint(this.index);

  final int index;
}

final class SetWalkKind extends LevelEdit {
  const SetWalkKind(this.kind);

  final WalkKind kind;
}

final class ClearWalk extends LevelEdit {
  const ClearWalk();
}

/// A multi-way switching rule: each flip of [switches] toggles [load].
final class AddToggle extends LevelEdit {
  const AddToggle(this.load, this.switches);

  final String load;
  final List<String> switches;
}

final class RemoveToggle extends LevelEdit {
  const RemoveToggle(this.index);

  final int index;
}

/// One Walk · Test case: switch positions and what each load must do.
final class AddScenario extends LevelEdit {
  const AddScenario(this.scenario);

  final Scenario scenario;
}

final class RemoveScenario extends LevelEdit {
  const RemoveScenario(this.index);

  final int index;
}

/// The level's id (file name), title, par and switch-on-neutral rule.
final class SetLevelInfo extends LevelEdit {
  const SetLevelInfo({
    required this.id,
    required this.title,
    required this.par,
    required this.safety,
  });

  final String id;
  final String title;
  final int par;
  final SafetyRule safety;
}

/// The stored solution hints place wires from: the solver's wiring when
/// the author takes its par.
final class SetSolution extends LevelEdit {
  const SetSolution(this.solution);

  final List<Wire> solution;
}

/// The painted room the level plays in; null for none.
final class SetScene extends LevelEdit {
  const SetScene(this.scene);

  final SceneRef? scene;
}
