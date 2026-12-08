import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../entities/room.dart';
import '../entities/room_pass.dart';
import 'run_room_check.dart';
import 'trace_current.dart';

/// Builds the pass screen for a passed room: the switch positions that
/// light it best (with what the room does in them), and the wiring drawn
/// as a circuit diagram.
class BuildRoomPass {
  const BuildRoomPass(this._check, this._traceCurrent, this._schematic);

  final RunRoomCheck _check;
  final TraceCurrent _traceCurrent;
  final SchematicBuilder _schematic;

  RoomPass call(Room room) {
    final states = Map<String, int>.unmodifiable(_brightest(room));
    return RoomPass(
      litStates: states,
      lit: _check(room, states),
      live: _traceCurrent(room, states),
      diagram: _schematic.build(fittings: room.fittings, wiring: room.wiring),
    );
  }

  /// Tries every set of switch positions (up to
  /// [GameRules.passLightSearchLimit] of them, in a fixed order) and keeps
  /// the first that lights the most: a bright lamp counts 2, a dim one 1.
  /// A trip scores nothing. All switches at 0 when none does better.
  Map<String, int> _brightest(Room room) {
    final switches = room.switches.toList();
    var best = {for (final s in switches) s.id: 0};
    var bestScore = _score(room, best);
    var combos = 1;
    for (final s in switches) {
      combos *= s.kind.stateCount;
    }
    if (combos > GameRules.passLightSearchLimit) return best;
    for (var i = 1; i < combos; i++) {
      var rest = i;
      final states = <String, int>{};
      for (final s in switches) {
        states[s.id] = rest % s.kind.stateCount;
        rest ~/= s.kind.stateCount;
      }
      final score = _score(room, states);
      if (score > bestScore) {
        best = states;
        bestScore = score;
      }
    }
    return best;
  }

  int _score(Room room, Map<String, int> states) {
    final result = _check(room, states);
    if (result.mcbTripped) return 0;
    return result.loads.values.fold(
      0,
      (sum, s) =>
          sum +
          switch (s) {
            LoadState.bright => 2,
            LoadState.dim => 1,
            LoadState.off => 0,
          },
    );
  }
}
