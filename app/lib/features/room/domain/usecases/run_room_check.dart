import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/room.dart';
import '../entities/room_check.dart';

/// Works out which loads are on for the given switch positions.
///
/// Connectivity only for now: a load is on when one end is on phase and the
/// other on neutral. The nodal simulator (dim lamps, safety check) replaces
/// this inside ohmly_domain in week 1 to 2, with the same inputs.
class RunRoomCheck {
  RoomCheck call(Room room, Map<String, int> switchStates) {
    final graph = CircuitGraph.build(
      fittings: room.fittings,
      wiring: room.wiring,
      switchStates: switchStates,
    );
    final supply = room.fittings.firstWhere((f) => f.kind.isSupply);
    final p = supply.terminal('P'), n = supply.terminal('N');
    final tripped = graph.connected(p, n);

    bool on(Fitting f) {
      if (tripped) return false;
      final load = f.kind.load!;
      final a = f.terminal(load.a), b = f.terminal(load.b);
      return (graph.connected(a, p) && graph.connected(b, n)) ||
          (graph.connected(a, n) && graph.connected(b, p));
    }

    return RoomCheck(
      loadsOn: {for (final f in room.loads) f.id: on(f)},
      mcbTripped: tripped,
    );
  }
}
