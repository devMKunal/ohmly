import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/room.dart';

/// The wires joining P straight to N for these switch positions; empty
/// when there is no short. They flash when the MCB trips.
class FindShortPath {
  const FindShortPath(this._shortPath);

  final ShortPath _shortPath;

  List<Wire> call(Room room, Map<String, int> switchStates) => _shortPath.find(
    fittings: room.fittings,
    wiring: room.wiring,
    switchStates: switchStates,
  );
}
