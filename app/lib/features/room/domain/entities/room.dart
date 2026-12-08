import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import 'fitting_names.dart';

/// A room the player wires: fixed fittings plus the current wiring.
class Room extends Equatable {
  const Room({
    required this.id,
    required this.title,
    this.brief,
    required this.fittings,
    required this.wiring,
    this.scenarios = const [],
    this.toggles = const [],
    this.safety = SafetyRule.warn,
    this.par = 0,
    this.solution = const [],
    this.lanes,
    this.scene,
    this.walk,
  });

  final String id;
  final String title;

  /// One line saying what to do, shown above the goal list; may be null.
  final String? brief;
  final List<Fitting> fittings;
  final Wiring wiring;

  /// Walk · Test cases; all must pass to solve the room.
  final List<Scenario> scenarios;

  /// Multi-way switching rules: each flip must toggle the load.
  final List<ToggleCheck> toggles;

  /// Whether a switch on the neutral warns or fails.
  final SafetyRule safety;

  /// Fewest wires the player must place (from the solver).
  final int par;

  /// The level file's stored par wiring (player wires only); Hint places
  /// wires from it. Empty for rooms without one.
  final List<Wire> solution;

  /// Where wires can run in this room, or null if it has no lane map.
  final LaneMap? lanes;

  /// The painted room, or null while a level has no art yet.
  final SceneRef? scene;

  /// The Walk · Test walk, or null to test without a walker.
  final Walk? walk;

  /// Phase or neutral for every wire, from what it is joined to (drawing
  /// colours; see [wireRoles]).
  Map<Wire, WireRole> get roles => wireRoles(fittings, wiring.all);

  /// What the player reads for each fitting id.
  FittingNames get names => FittingNames.of(fittings);

  Iterable<Fitting> get switches => fittings.where((f) => f.kind.isSwitch);
  Iterable<Fitting> get loads => fittings.where((f) => f.kind.load != null);

  Room copyWith({Wiring? wiring}) => Room(
    id: id,
    title: title,
    brief: brief,
    fittings: fittings,
    wiring: wiring ?? this.wiring,
    scenarios: scenarios,
    toggles: toggles,
    safety: safety,
    par: par,
    solution: solution,
    lanes: lanes,
    scene: scene,
    walk: walk,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    brief,
    fittings,
    wiring.given,
    wiring.placed,
    wiring.locked,
    scenarios,
    toggles,
    safety,
    par,
    solution,
    lanes,
    scene,
    walk,
  ];
}
