import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/room.dart';

/// One screw tap in a fitting close-up: starts, lands or lets go of a wire.
class PickScrew {
  const PickScrew(this._picker);

  final ScrewPicker _picker;

  PickOutcome call(
    Room room, {
    TerminalRef? held,
    required TerminalRef picked,
  }) => _picker.pick(
    fittings: room.fittings,
    wiring: room.wiring,
    held: held,
    picked: picked,
  );
}
