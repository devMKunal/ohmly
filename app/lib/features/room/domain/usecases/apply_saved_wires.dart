import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/room.dart';

/// Puts saved player wires (a draft or the best solution) into a room,
/// replacing what was placed. Given wires stay. Wires that name a screw the
/// room no longer has are dropped, so an updated level file never breaks a
/// resume.
class ApplySavedWires {
  const ApplySavedWires();

  Room call(Room room, List<Wire> saved) {
    final screws = {for (final f in room.fittings) ...f.terminalRefs};
    var wiring = Wiring(given: room.wiring.given);
    for (final w in saved) {
      if (screws.contains(w.a) && screws.contains(w.b)) wiring = wiring.add(w);
    }
    return room.copyWith(wiring: wiring);
  }
}
