import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/room.dart';

/// Puts saved player wires (a draft or the best solution) into a room,
/// replacing what was placed. Given wires stay; [locked] hint wires are
/// put back locked. Wires that name a screw the room no longer has are
/// dropped, so an updated level file never breaks a resume.
class ApplySavedWires {
  const ApplySavedWires();

  Room call(Room room, List<Wire> saved, {Iterable<Wire> locked = const []}) {
    final screws = {for (final f in room.fittings) ...f.terminalRefs};
    bool known(Wire w) => screws.contains(w.a) && screws.contains(w.b);
    return room.copyWith(
      wiring: Wiring(
        given: room.wiring.given,
        placed: saved.where(known),
        locked: locked.where(known),
      ),
    );
  }
}
