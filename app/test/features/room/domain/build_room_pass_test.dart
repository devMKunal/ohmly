import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/constants/app_constants.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';
import 'package:ohmly/features/room/domain/usecases/build_room_pass.dart';
import 'package:ohmly/features/room/domain/usecases/run_room_check.dart';
import 'package:ohmly/features/room/domain/usecases/trace_current.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../helpers/fakes.dart';

void main() {
  const build = BuildRoomPass(
    RunRoomCheck(CircuitSimulator()),
    TraceCurrent(CurrentFlow()),
    SchematicBuilder(),
  );
  Fitting f(String id, FittingKind kind) =>
      Fitting(id: id, kind: kind, anchor: id);

  test('shows the room with its switch on, and draws the wiring', () async {
    final pass = build(await demoRoom());
    expect(pass.litStates, {'s1': 1});
    expect(pass.diagram, isNotNull);
    expect(pass.diagram!.symbols.map((s) => s.fittingId), ['s1', 'lamp1']);
  });

  test('staircase: picks positions that light the lamp', () {
    final room = Room(
      id: 'stairs',
      title: 'Stairs',
      fittings: [
        f('db', FittingKinds.db),
        f('s1', FittingKinds.switch2),
        f('s2', FittingKinds.switch2),
        f('lamp1', FittingKinds.lamp),
      ],
      wiring: Wiring(
        placed: [
          Wire.parse('db.P', 's1.C'),
          Wire.parse('s1.L1', 's2.L1'),
          Wire.parse('s1.L2', 's2.L2'),
          Wire.parse('lamp1.L', 's2.C'),
          Wire.parse('db.N', 'lamp1.N'),
        ],
      ),
    );
    final pass = build(room);
    final lit = const RunRoomCheck(CircuitSimulator())(room, pass.litStates);
    expect(lit.loads['lamp1'], LoadState.bright);
    // The first such positions, in a fixed order: both switches at 0.
    expect(pass.litStates, {'s1': 0, 's2': 0});
  });

  test('a room with no switch keeps no positions', () {
    final room = Room(
      id: 'porch',
      title: 'Porch',
      fittings: [f('db', FittingKinds.db), f('lamp1', FittingKinds.lamp)],
      wiring: Wiring(
        placed: [Wire.parse('db.P', 'lamp1.L'), Wire.parse('db.N', 'lamp1.N')],
      ),
    );
    expect(build(room).litStates, isEmpty);
  });

  test('too many switches to try: all stay at 0', () {
    final switches = [
      for (var i = 0; i < 9; i++) f('s$i', FittingKinds.switch1),
    ];
    expect(GameRules.passLightSearchLimit, lessThan(1 << switches.length));
    final room = Room(
      id: 'big',
      title: 'Big',
      fittings: [f('db', FittingKinds.db), ...switches],
      wiring: Wiring.empty,
    );
    expect(build(room).litStates.values, everyElement(0));
  });

  test('no diagram when the wiring cannot be drawn cleanly', () {
    final room = Room(
      id: 'fan',
      title: 'Fan',
      fittings: [f('db', FittingKinds.db), f('fan1', FittingKinds.fan)],
      wiring: Wiring(
        placed: [Wire.parse('db.P', 'fan1.L'), Wire.parse('db.N', 'fan1.N')],
      ),
    );
    expect(build(room).diagram, isNull);
  });
}
