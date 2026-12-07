import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/room.dart';

/// Lands a hint's wire and locks it (design doc, Hints: "places one
/// correct wire and locks it"): Undo and Start over leave it.
class PlaceHintWire {
  const PlaceHintWire();

  Room call(Room room, Wire wire) =>
      room.copyWith(wiring: room.wiring.lock(wire));
}
