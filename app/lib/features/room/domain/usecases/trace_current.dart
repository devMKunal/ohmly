import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/room.dart';

/// Which wires carry current for the given switch positions, each with the
/// end the current comes in from, so the room can light them up.
class TraceCurrent {
  const TraceCurrent(this._flow);

  final CurrentFlow _flow;

  Map<Wire, TerminalRef> call(Room room, Map<String, int> switchStates) =>
      _flow.live(
        fittings: room.fittings,
        wiring: room.wiring,
        switchStates: switchStates,
      );
}
