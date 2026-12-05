import '../model/fitting.dart';
import '../model/terminal.dart';
import '../model/wire.dart';
import '../model/wiring.dart';
import '../sim/circuit_simulator.dart';
import '../sim/current_flow.dart';
import '../sim/short_path.dart';
import '../sim/sim_result.dart';

/// Everything the room shows for one set of switch positions: what the
/// simulator says, which wires carry current, and the short if there is
/// one. Walk steps and case replays are drawn from moments.
final class RoomMoment {
  RoomMoment({
    required Map<String, int> switches,
    required this.result,
    Map<Wire, TerminalRef> live = const {},
    List<Wire> short = const [],
  }) : switches = Map.unmodifiable(switches),
       live = Map.unmodifiable(live),
       short = List.unmodifiable(short);

  final Map<String, int> switches;
  final SimResult result;

  /// Wires carrying current, each with the end the current enters from.
  /// Empty after an MCB trip.
  final Map<Wire, TerminalRef> live;

  /// The wires joining P straight to N (see [ShortPath]); empty unless the
  /// MCB tripped.
  final List<Wire> short;

  @override
  String toString() => 'RoomMoment($switches, $result)';
}

/// Builds [RoomMoment]s from the engine's parts.
final class MomentTracer {
  const MomentTracer({
    this.simulator = const CircuitSimulator(),
    this.currentFlow = const CurrentFlow(),
    this.shortPath = const ShortPath(),
  });

  final CircuitSimulator simulator;
  final CurrentFlow currentFlow;
  final ShortPath shortPath;

  RoomMoment trace({
    required List<Fitting> fittings,
    required Wiring wiring,
    required Map<String, int> switches,
  }) {
    final result = simulator.simulate(
      fittings: fittings,
      wiring: wiring,
      switchStates: switches,
    );
    return RoomMoment(
      switches: switches,
      result: result,
      live: result.mcbTripped
          ? const {}
          : currentFlow.live(
              fittings: fittings,
              wiring: wiring,
              switchStates: switches,
            ),
      short: result.mcbTripped
          ? shortPath.find(
              fittings: fittings,
              wiring: wiring,
              switchStates: switches,
            )
          : const [],
    );
  }
}
