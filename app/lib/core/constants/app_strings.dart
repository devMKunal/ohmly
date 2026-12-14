import 'package:ohmly_domain/ohmly_domain.dart';

/// English placeholders until the EN and HI ARB files land in week 6.
/// Keys match the future ARB keys, so the swap is mechanical.
abstract final class AppStrings {
  static const mcbTripped = 'MCB tripped: phase and neutral are joined.';
  static const switchOnNeutral =
      'Lamp holder still live: the switch is on the neutral.';
  static const liveHolderOpenCircuit =
      'Lamp holder still live: phase reaches it, but its way back to '
      'neutral is open.';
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

  // Pass screen (design canvas "WireA2Lit", "Bulb reward").
  static const roomLightsUp = 'The room lights up!';
  static const diagramCaption =
      'Your wiring as a diagram, in the same colours as on the wall.';
  static const diagramSemantics = 'Circuit diagram of your wiring';
  static String diagramKey(String designation, String name) =>
      '$designation $name';
  static const wellDone = 'Well done!';
  static String levelSolved(String label) => 'Level $label solved';
  static const levelSolvedPlain = 'Room solved';
  static String wiresAgainstPar(int placed, int par) =>
      '$placed wires · par $par';
  static String casesPassed(int passed, int of) => '$passed/$of passed';
  static const nextLevel = 'Next level';
  static const replayLevel = 'Replay';
  static const backToRoom = 'Back to the room';

  /// Chapter progress on the pass screen and the chapter finale.
  static String homesLitOf(int lit, int of) => '$lit / $of homes lit';
  static String chapterStrip(String area, int chapter) =>
      '${area.toUpperCase()} · CHAPTER $chapter';
  static const streetComplete = 'Street complete!';
  static const finishChapter = 'Finish chapter';
  static String chapterComplete(int chapter) => 'Chapter $chapter complete';
  static String areaLit(String area) => '$area is lit!';
  static String bulbsOf(int bulbs, int of) => '$bulbs / $of bulbs';
  static const finaleNote =
      'Every home on the street has light. Come back for missing bulbs any '
      'time.';
  static const openNextArea = 'Open the next area';
  static const moreAreasSoon = 'More areas are coming soon.';
  static const backToStreet = 'Back to the street';
  static const newAreaUnlocked = 'New area unlocked';
  static String newHomes(int homes) => '$homes new homes to light.';
  static String startChapter(int chapter) => 'Start chapter $chapter';
  static const tryForAllBulbs =
      'Rewire with fewer wires or no hints to light every bulb.';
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

  /// How a load looks, in test results.
  static String loadWord(LoadState s) => switch (s) {
    LoadState.off => 'off',
    LoadState.dim => 'dim',
    LoadState.bright => 'bright',
  };
  static String expectWord(ExpectedLoad e) => switch (e) {
    ExpectedLoad.on => 'on',
    ExpectedLoad.off => 'off',
    ExpectedLoad.dim => 'dim',
    ExpectedLoad.bright => 'bright',
  };
  static const goal = 'Goal';
  static String caseGoal(String switches, String loads) => '$switches: $loads';
  static String toggleGoal(String load, List<String> switches) =>
      'Each flip of ${switches.join(' or ')} turns $load on or off';
  static String shouldBeShort(String state) => 'should be $state';
  static String loadWas(String load, String state, String expected) =>
      '$load is $state, needs $expected';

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

  // Town and street (design canvas "Town", "Street").
  static const appName = 'Ohmly';
  static const allLevels = 'All levels';
  static const allLevelsButton = 'All levels as a list';
  static const back = 'Back';
  static const play = 'Play';
  static const tapLitArea = 'Tap a lit area to walk its street';
  static const walkTheStreet = 'Walk the street';
  static const comingSoon = 'Coming soon';
  static const tapToEnter = 'tap to enter';
  static const nextHome = 'Next home · 3 lights to switch on';
  static const streetAllLit = 'Every home on this street is lit.';
  static const streetBuiltLit = 'Every home built so far is lit. More soon.';
  static const backToTown = 'Back to town';
  static const homeNotBuilt = 'not built yet';
  static const lightUpHome = 'Light up the home';
  static const chapterLocked = 'This chapter is still locked.';
  static const lockedLevel = 'locked';
  static String bulbsTotal(int n) => '$n bulbs';
  static String chapterBadge(int chapter) => 'Ch $chapter';
  static String continueLevel(String label, String title) =>
      'Continue · $label $title';
  static String homesLit(int lit, int of) => '$lit of $of lit';
  static String chapterCaption(int chapter) =>
      'Chapter $chapter · ${chapterLab[chapter]}';
  static String opensAfter(int chapter) => 'opens after Ch ${chapter - 1}';
  static String solveMore(int n, int chapter) =>
      'Solve $n more in Ch ${chapter - 1}';
  static String conceptAfter(int chapter) => 'Concept card\nafter $chapter-8';
  static String homeLabel(String label, String title, int bulbs) =>
      'Home $label, $title, $bulbs $of 3 $bulbsWord';
  static const bulbsWord = 'bulbs';

  /// Chapter titles and lab practicals (design doc, "v1 content").
  static const chapterTitles = {
    1: 'Close the loop',
    2: 'One lamp, one SP switch',
    3: 'Two lamps, two switches',
    4: 'Series vs parallel',
    5: 'Short circuit, fuse and MCB',
    6: 'Staircase wiring',
    7: 'Corridor, 3 locations',
    8: 'Godown (tunnel) wiring',
    9: 'Switchboard and fault finding',
  };
  static const chapterLab = {
    1: 'Basics',
    2: 'Lab practical A',
    3: 'Lab practical B',
    4: 'Basics',
    5: 'Safety',
    6: 'Lab practical C',
    7: 'Lab practical D',
    8: 'Domestic wiring',
    9: 'Domestic wiring',
  };

  /// The town area of each chapter (design canvas, progression board).
  static const areaNames = {
    1: 'Our home',
    2: "Neighbour's house",
    3: 'Chai shop row',
    4: 'Market street',
    5: 'Power house',
    6: 'Two-storey homes',
    7: 'School',
    8: 'Godown lane',
    9: 'Town hall',
  };
}
