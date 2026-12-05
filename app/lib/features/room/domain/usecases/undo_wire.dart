import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/room.dart';

/// Takes back the last wire the player placed. Given wires stay.
class UndoWire {
  const UndoWire(this._picker);

  final ScrewPicker _picker;

  Room call(Room room) => room.copyWith(wiring: _picker.undo(room.wiring));
}
