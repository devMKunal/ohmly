/// Text of the debug level editor (dev builds only). The editor is a tool
/// for the team, never shown to students, so it stays English and out of
/// the ARB files.
abstract final class EditorStrings {
  static const open = 'Level editor';
  static const title = 'Level editor';
  static const startFrom = 'Edit a bundled level';
  static const newLevel = 'New level';
  static const newOnScene = 'New level on';
  static const newBlank = 'New level, no scene art';
  static const noScene = 'No scene art';
  static const undo = 'Undo';
  static const check = 'Check';
  static const export = 'Export';

  static const toolFittings = 'Fittings';
  static const toolLanes = 'Lanes';
  static const toolWalk = 'Walk';
  static const toolCases = 'Cases';
  static const toolLevel = 'Level';
  static const toolCheck = 'Check';

  static const fittingsHint =
      'Pick a kind, tap the scene to place it. Drag a fitting to move it.';
  static const screws = 'screws';
  static const delete = 'Delete';
  static const lanesHint =
      'Tap empty wall to add a node. Tap two nodes to run a lane; keep '
      'tapping to chain. Drag a node to move it.';
  static String laneFrom(String node) => 'Lane from $node: tap the next node.';
  static const stopChain = 'Stop';
  static String lane(String a, String b) => 'Lane $a – $b';
  static const tracks = 'tracks';
  static const flipSide = 'Flip side';
  static String node(String id) => 'Node $id';

  static const walkHint =
      'Tap the floor to add the next point of the walk. Pick a switch first '
      'to make the point a stop where the walker flips it.';
  static const walkOn = 'Walk to';
  static String flip(String id) => 'Flip $id';
  static const steps = 'Steps';
  static const noWalk = 'No walk yet: the first point is the door.';
  static const removeLastPoint = 'Remove last point';
  static const clearWalk = 'Clear walk';
  static String walkPoint(int i) => 'Point ${i + 1}';

  static const toggles = 'Toggles (multi-way switching)';
  static const addToggle = 'Add toggle';
  static const cases = 'Cases';
  static const addCase = 'Add case';
  static const load = 'Load';
  static const any = '–';
  static String toggleRow(String load, List<String> switches) =>
      '$load toggles from ${switches.join(', ')}';
  static String caseRow(
    Map<String, int> switches,
    Map<String, String> expect,
  ) =>
      '${switches.entries.map((e) => '${e.key}=${e.value}').join(' ')} → '
      '${expect.entries.map((e) => '${e.key} ${e.value}').join(', ')}';

  static const id = 'Id (file name)';
  static const levelTitle = 'Title';
  static const par = 'Par';
  static const switchOnNeutral = 'Switch on neutral';
  static const apply = 'Apply';
  static const scene = 'Scene art';
  static const givenWires = 'Given wires';
  static const addWire = 'Add wire';

  static const runCheck = 'Run check';
  static const checking = 'Checking: solver and level checks…';
  static const passes = 'Passes every level check.';
  static const changedSinceCheck = 'The level changed since this check.';
  static String solverPar(int par, int levelPar) =>
      'Solver par: $par (level says $levelPar)';
  static const noSolution = 'The solver found no wiring.';
  static String usePar(int par) => 'Use par $par and this wiring';
  static const solution = 'Solver wiring';

  static const exported = 'Level file';
  static String exportedHint(String fileName) =>
      'Copied. Save it as app/assets/levels/$fileName and list it in '
      'index.json, then run ohmly_tools validate.';
  static const close = 'Close';

  /// Why an edit was refused, keyed by `EditRefusal.name`.
  static const refusals = {
    'unknownFitting': 'That fitting is not in the level.',
    'unknownNode': 'That lane node is not in the level.',
    'nodeInUse': 'A fitting sits on that node: remove the fitting first.',
    'sameNode': 'A lane needs two different nodes.',
    'laneExists': 'Those nodes already have a lane.',
    'unknownLane': 'That lane is not in the level.',
    'badTracks': 'A lane needs at least one track.',
    'unknownTerminal': 'That screw is not in the level.',
    'wireExists': 'That wire is already given.',
    'notASwitch': 'Only switches can be flipped.',
    'notALoad': 'Only lamps, fans and plugged sockets can be expected.',
    'badPosition': 'That switch has no such position.',
    'emptyCase': 'A case must expect something of a load.',
    'walkStartsAtStop': 'The walk starts at the door, not at a switch.',
    'noWalk': 'The level has no walk yet.',
    'noSuchItem': 'That item is gone.',
    'badId': 'Use lower-case letters, digits and _ for the id.',
    'badPar': 'Par cannot be negative.',
  };
}
