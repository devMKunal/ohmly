import '../model/fitting.dart';
import '../model/terminal.dart';
import '../model/wire.dart';
import '../model/wiring.dart';

/// Why a screw tap did not place a wire. The game shows a short shake.
enum PickRejection {
  /// The screw is not on any fitting in the room.
  unknownScrew,

  /// That wire is already there (given or placed).
  duplicateWire,
}

/// What one screw tap did.
sealed class PickOutcome {
  const PickOutcome();
}

/// The first end of a new wire is held at [end].
final class WireStarted extends PickOutcome {
  const WireStarted(this.end);

  final TerminalRef end;
}

/// A wire was landed; [wiring] includes it.
final class WirePlaced extends PickOutcome {
  const WirePlaced(this.wiring, this.wire);

  final Wiring wiring;
  final Wire wire;
}

/// The held end was tapped again and let go.
final class WireCancelled extends PickOutcome {
  const WireCancelled();
}

/// Nothing changed; any held end stays held.
final class PickRejected extends PickOutcome {
  const PickRejected(this.reason);

  final PickRejection reason;
}

/// The rule for placing wires by tapping two screws (design: open a
/// fitting, pick a screw, then pick the other end in any fitting).
///
/// Both ends in the same fitting make a jumper, which is allowed.
final class ScrewPicker {
  const ScrewPicker();

  PickOutcome pick({
    required List<Fitting> fittings,
    required Wiring wiring,
    required TerminalRef? held,
    required TerminalRef picked,
  }) {
    final exists = fittings.any(
      (f) => f.id == picked.fittingId && f.kind.hasTerminal(picked.terminal),
    );
    if (!exists) return const PickRejected(PickRejection.unknownScrew);
    if (held == null) return WireStarted(picked);
    if (held == picked) return const WireCancelled();

    final wire = Wire(held, picked);
    if (wiring.contains(wire)) {
      return const PickRejected(PickRejection.duplicateWire);
    }
    return WirePlaced(wiring.add(wire), wire);
  }

  /// Removes the last wire the player placed. Given and locked hint wires
  /// stay.
  Wiring undo(Wiring wiring) => switch (wiring.removable.lastOrNull) {
    null => wiring,
    final last => wiring.remove(last),
  };
}
