import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/room.dart';

/// Walk · Test: runs every scenario of the room against its wiring.
class RunWalkTest {
  const RunWalkTest(this._runner);

  final ScenarioRunner _runner;

  TestReport call(Room room) => _runner.run(
    fittings: room.fittings,
    wiring: room.wiring,
    scenarios: room.scenarios,
    toggles: room.toggles,
    safety: room.safety,
  );
}
