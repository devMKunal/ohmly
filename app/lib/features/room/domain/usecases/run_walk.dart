import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/room.dart';

/// Walk · Test on staircase, corridor and godown levels: plays the level's
/// walk on the room's wiring. Null when the room has no walk.
class RunWalk {
  const RunWalk(this._runner);

  final WalkRunner _runner;

  WalkReport? call(Room room) => switch (room.walk) {
    null => null,
    final walk => _runner.run(
      fittings: room.fittings,
      wiring: room.wiring,
      walk: walk,
      scenarios: room.scenarios,
      toggles: room.toggles,
      safety: room.safety,
    ),
  };
}
