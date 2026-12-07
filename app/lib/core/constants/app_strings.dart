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
  static const hint = 'Hint';

  /// Shown under the buttons until a hint is used on this attempt.
  static const hintCostsBulb =
      'Hint places one correct wire and locks it. It costs the No hints bulb.';
  static const hintNoTokens =
      'No hint tokens left today. New ones come tomorrow; pass a level '
      'each day for streak bonuses.';
  static const hintNotNeeded = 'This wiring already works. Press Walk · Test.';
  static const hintStuck =
      'A wire you placed cannot be part of a working room. Take one back '
      'with Undo, then ask again. No token was used.';
  static const hintNotFound =
      'Hint could not find a wire that fits the wires you placed. Take one '
      'or two back with Undo and ask again. No token was used.';
  static const hintFailed = 'Hint could not work this out. No token was used.';
  static const hintLocked = 'hint wire, locked';

  /// After a passed test that hit a streak day.
  static String streakBonus(int tokens) =>
      'Streak bonus: +$tokens hint token${tokens == 1 ? '' : 's'}';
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

  /// Walk · Test walk (design canvas "Test results with walk"). The
  /// walker's name comes from the design.
  static const walker = 'Ravi';
  static const skipWalk = 'Skip';
  static const results = 'Results';
  static const passedOf = 'passed';
  static const tapToReplay =
      'Tap a failed row to replay it slowly with the path current took.';
  static const replayAgain = 'Replay again';
  static const closeReplay = 'Back to the room';
  static const replaying = 'Replay';
  static const theLamp = 'The lamp';
  static const lamp = 'Lamp';
  static const start = 'Start';
  static const notReached = 'not reached';
  static String walkStep(int step, int of) => 'Walk step $step of $of';
  static String walkComesIn(String name) => '$name comes in.';
  static String walkFlips(String name, String sw) => '$name flips $sw.';
  static String flipRow(String sw) => 'Flip $sw';
  static String shouldBe(String load, String state) =>
      '$load should be $state.';
  static String stayed(String load, String state) => '$load stayed $state.';
  static const tripped = 'The MCB tripped: the switch joined phase to neutral.';
  static const trippedAtStart =
      'The MCB tripped as soon as the power came on: phase is joined to '
      'neutral.';
  static const mcbShort = 'MCB tripped';
  static const walkPassed = 'Every step works.';
}
