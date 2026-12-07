import 'package:ohmly_domain/ohmly_domain.dart';

import '../walk_test.dart';

/// Turns lamps the right way round in a solved wiring. A lamp is the same
/// resistor either way, so the solver may find one with L on the neutral
/// (a [LampPolaritySwapped] warning: allowed, but not what a wireman would
/// show). Swapping a lamp's L and N wires passes the same tests with the
/// same number of wires, so each lamp is flipped when that means fewer
/// warnings. Lamps with given wires stay as they are.
final class LampPolarity {
  const LampPolarity([this._walkTest = const LevelWalkTest()]);

  final LevelWalkTest _walkTest;

  Wiring tidy(Level level, Wiring wiring) {
    var best = wiring;
    for (final f in level.fittings) {
      final load = f.kind.load;
      if (load == null || f.kind.states.any((links) => links.isNotEmpty)) {
        continue;
      }
      final a = f.terminal(load.a), b = f.terminal(load.b);
      if (best.given.any((w) => w.touches(a) || w.touches(b))) continue;
      TerminalRef swap(TerminalRef t) => t == a ? b : (t == b ? a : t);
      final flipped = Wiring(
        given: best.given,
        placed: [for (final w in best.placed) Wire(swap(w.a), swap(w.b))],
      );
      if (_swapped(level, flipped, f.id) < _swapped(level, best, f.id) &&
          _walkTest.passes(level, flipped)) {
        best = flipped;
      }
    }
    return best;
  }

  int _swapped(Level level, Wiring wiring, String id) => _walkTest
      .run(level, wiring)
      .cases
      .where(
        (c) => c.result.warnings.any(
          (w) => w is LampPolaritySwapped && w.fittingId == id,
        ),
      )
      .length;
}
