/// English placeholders until the EN and HI ARB files land in week 6.
/// Keys match the future ARB keys, so the swap is mechanical.
abstract final class AppStrings {
  static const mcbTripped = 'MCB tripped: phase and neutral are joined.';
  static const switchOnNeutral =
      'Lamp holder still live: the switch is on the neutral.';
  static const lampPolaritySwapped =
      'Lamp L and N are swapped. It works on this bayonet holder, but land '
      'the switched wire on L: screw-type holders need it.';
  static const allRooms = 'All rooms';
  static const walkTest = 'Walk · Test';
  static const casePassed = 'Pass';
  static const caseFailed = 'Fail';
  static const solved = 'Solved';
  static const withinPar = 'Within par';
  static const noHints = 'No hints';
  static const wiresPar = 'wires / par';
  static const undo = 'Undo';
  static const startOver = 'Start over';
  static const myBest = 'My best';
  static const resumed = 'Picked up where you left off.';
  static const closeBox = 'Close box';
  static const flip = 'Flip';
  static const inside = 'Inside';
  static const wiresLanded = 'wires landed';
  static const phase = 'Phase';
  static const neutral = 'Neutral';
  static const noWireYet = 'no wire yet';

  /// Fitting names and the house convention for each (IS 732: the switch
  /// in the phase; see docs/wiring-standards.md). Keyed by fitting kind id.
  static const kindNames = {
    'db': 'Distribution board',
    'lamp': 'Lamp holder',
    'fan': 'Fan',
    'socket': 'Socket',
    'socket_plugged': 'Socket',
    'junction': 'Junction box',
    'switch1': '1-way switch',
    'switch2': '2-way switch',
    'intermediate': 'Intermediate switch',
    'fuse': 'Fuse',
  };
  static const kindConventions = {
    'db': 'Phase leaves from P, neutral from N.',
    'lamp': 'Switched phase on L, neutral on N.',
    'fan': 'Switched phase on L, neutral on N.',
    'switch1': 'Phase in on one screw, switched phase out on the other.',
    'switch2': 'Phase on C. Travellers on L1 and L2.',
    'intermediate': 'Travellers in on one pair, out on the other.',
  };
  static const openHint = 'Tap a fitting to open it, then pick two screws.';
  static const pickOtherEnd = 'pick the other screw';
  static const wireFrom = 'Wire from';
  static const tapAgainToDrop = 'Tap it again to let go.';
  static const noWire = 'No wire yet';
  static const alreadyWired = 'That wire is already there.';
  static const notInRoom = 'That screw is not in this room.';
  static const allLanded = '✓';
  static const of = 'of';
  static const bulbs = 'bulbs';
  static const routeFailed = 'These wires do not fit the lanes.';
  static const saveFailed = 'Could not save this result on the phone.';
  static const on = 'ON';
  static const off = 'OFF';
}
