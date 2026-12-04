/// A conductive link inside a fitting, between two of its terminals.
typedef InternalLink = (String, String);

/// A load (lamp, fan, plugged socket) between two terminals, as a resistor.
final class LoadSpec {
  const LoadSpec(this.a, this.b, {this.resistance = 1.0});

  final String a;
  final String b;

  /// Relative resistance. Only ratios matter: P = 1, N = 0 in the simulator.
  final double resistance;
}

/// What a fitting is: its screws, how its states join them, and its load.
///
/// Terminal names match the labels on the close-up screws in the game.
final class FittingKind {
  const FittingKind({
    required this.id,
    required this.terminals,
    this.states = const [<InternalLink>[]],
    this.load,
    this.isSupply = false,
    this.isSwitch = false,
  });

  final String id;
  final List<String> terminals;

  /// Internal links for each state. A fitting with one state never changes.
  final List<List<InternalLink>> states;

  final LoadSpec? load;

  /// The DB: its P and N terminals are the supply.
  final bool isSupply;

  /// The player (or a walk test) can flip it.
  final bool isSwitch;

  int get stateCount => states.length;

  bool hasTerminal(String name) => terminals.contains(name);

  /// The state after one flip: cycles through every state.
  int nextState(int state) {
    RangeError.checkValidIndex(state, states, 'state');
    return (state + 1) % stateCount;
  }

  /// The internal links for [state]. Throws [RangeError] for a bad state.
  List<InternalLink> linksFor(int state) {
    RangeError.checkValidIndex(state, states, 'state');
    return states[state];
  }
}

/// The v1 fittings library (see the design doc, "Fittings and terminals").
abstract final class FittingKinds {
  /// Distribution board with MCB: phase P and neutral N.
  static const db = FittingKind(
    id: 'db',
    terminals: ['P', 'N'],
    isSupply: true,
  );

  /// Lamp holder: a load between L and N.
  static const lamp = FittingKind(
    id: 'lamp',
    terminals: ['L', 'N'],
    load: LoadSpec('L', 'N'),
  );

  /// Fan: a load between L and N.
  static const fan = FittingKind(
    id: 'fan',
    terminals: ['L', 'N'],
    load: LoadSpec('L', 'N'),
  );

  /// Socket: open unless a level plugs a load in (see [socketPlugged]).
  static const socket = FittingKind(id: 'socket', terminals: ['L', 'N', 'E']);

  /// Socket with an appliance plugged in.
  static const socketPlugged = FittingKind(
    id: 'socket_plugged',
    terminals: ['L', 'N', 'E'],
    load: LoadSpec('L', 'N'),
  );

  /// Junction (ceiling rose, connector): all terminals joined.
  static const junction = FittingKind(
    id: 'junction',
    terminals: ['T1', 'T2', 'T3'],
    states: [
      [('T1', 'T2'), ('T2', 'T3')],
    ],
  );

  /// SP (one-way) switch. State 0 = off (open), 1 = on (A joined to B).
  static const switch1 = FittingKind(
    id: 'switch1',
    terminals: ['A', 'B'],
    states: [
      [],
      [('A', 'B')],
    ],
    isSwitch: true,
  );

  /// 2-way switch. State 0 joins C to L1, state 1 joins C to L2.
  static const switch2 = FittingKind(
    id: 'switch2',
    terminals: ['C', 'L1', 'L2'],
    states: [
      [('C', 'L1')],
      [('C', 'L2')],
    ],
    isSwitch: true,
  );

  /// Intermediate switch. State 0 straight (A1-B1, A2-B2), 1 crossed.
  static const intermediate = FittingKind(
    id: 'intermediate',
    terminals: ['A1', 'A2', 'B1', 'B2'],
    states: [
      [('A1', 'B1'), ('A2', 'B2')],
      [('A1', 'B2'), ('A2', 'B1')],
    ],
    isSwitch: true,
  );

  /// Fuse: a plain conductor until the simulator finds a short.
  static const fuse = FittingKind(
    id: 'fuse',
    terminals: ['IN', 'OUT'],
    states: [
      [('IN', 'OUT')],
    ],
  );

  static const all = [
    db,
    lamp,
    fan,
    socket,
    socketPlugged,
    junction,
    switch1,
    switch2,
    intermediate,
    fuse,
  ];

  static final Map<String, FittingKind> byId = {for (final k in all) k.id: k};

  /// Looks up a kind by its level-file id. Throws [ArgumentError] if unknown.
  static FittingKind of(String id) =>
      byId[id] ?? (throw ArgumentError.value(id, 'id', 'Unknown fitting kind'));
}
