import 'package:ohmly_domain/ohmly_domain.dart';

/// A tiny seeded generator (64-bit LCG), so random tests repeat exactly.
final class SeededRandom {
  SeededRandom(int seed) : _state = seed;

  int _state;

  int nextInt(int max) {
    _state =
        (_state * 6364136223846793005 + 1442695040888963407) &
        0x7fffffffffffffff;
    return (_state >> 33) % max;
  }

  T pick<T>(List<T> items) => items[nextInt(items.length)];
}

/// Small random rooms whose tests come from a random hidden wiring, so
/// they are always solvable: a DB, one or two loads, one or two switches,
/// scenarios read off the hidden wiring (at least one lights something),
/// and a few of its wires given, not enough to pass already.
Level randomRoom(SeededRandom r, String id) {
  while (true) {
    final level = _tryRoom(r, id);
    if (level == null) continue;
    final lit = level.scenarios.any(
      (s) => s.expect.values.contains(ExpectedLoad.on),
    );
    if (!lit) continue;
    final given = const ScenarioRunner().run(
      fittings: level.fittings,
      wiring: level.given,
      scenarios: level.scenarios,
      safety: level.safety,
    );
    if (!given.passed) return level;
  }
}

Level? _tryRoom(SeededRandom r, String id) {
  final switchKinds = [
    FittingKinds.switch1,
    FittingKinds.switch2,
    FittingKinds.intermediate,
  ];
  final fittings = <Fitting>[
    const Fitting(id: 'db', kind: FittingKinds.db, anchor: 'a'),
    for (var i = 1; i <= 1 + r.nextInt(2); i++)
      Fitting(id: 'lamp$i', kind: FittingKinds.lamp, anchor: 'a'),
    for (var i = 1; i <= 1 + r.nextInt(2); i++)
      Fitting(id: 's$i', kind: r.pick(switchKinds), anchor: 'a'),
  ];
  final screws = [for (final f in fittings) ...f.terminalRefs];
  final hidden = <Wire>{};
  final wanted = 3 + r.nextInt(4);
  while (hidden.length < wanted) {
    final a = r.pick(screws), b = r.pick(screws);
    if (a != b) hidden.add(Wire(a, b));
  }
  final switches = [
    for (final f in fittings)
      if (f.kind.isSwitch) f,
  ];
  final lamps = [
    for (final f in fittings)
      if (f.kind.load != null) f.id,
  ];
  const sim = CircuitSimulator();
  final scenarios = <Scenario>[];
  final seen = <String>{};
  for (var k = 0; k < 4; k++) {
    final positions = {
      for (final s in switches) s.id: r.nextInt(s.kind.stateCount),
    };
    if (!seen.add('$positions')) continue;
    final result = sim.simulate(
      fittings: fittings,
      wiring: Wiring(given: hidden),
      switchStates: positions,
    );
    if (result.mcbTripped) continue;
    scenarios.add(
      Scenario(
        switches: positions,
        expect: {
          for (final id in lamps)
            id: result.loads[id] == LoadState.off
                ? ExpectedLoad.off
                : ExpectedLoad.on,
        },
      ),
    );
  }
  if (scenarios.isEmpty) return null;
  final keep = 2 + r.nextInt(8);
  final given = hidden.where((_) => r.nextInt(keep) == 0).toList();
  return Level(
    id: id,
    title: id,
    fittings: fittings,
    given: Wiring(given: given),
    scenarios: scenarios,
    safety: r.nextInt(2) == 0 ? SafetyRule.warn : SafetyRule.fail,
  );
}
