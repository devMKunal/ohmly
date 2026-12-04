import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/room.dart';

/// Works out what the room does for the given switch positions: MCB trip,
/// each load's brightness and any safety warnings.
class RunRoomCheck {
  const RunRoomCheck(this._simulator);

  final CircuitSimulator _simulator;

  SimResult call(Room room, Map<String, int> switchStates) =>
      _simulator.simulate(
        fittings: room.fittings,
        wiring: room.wiring,
        switchStates: switchStates,
      );
}
