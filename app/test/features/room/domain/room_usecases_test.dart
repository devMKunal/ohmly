import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/constants/app_constants.dart';
import 'package:ohmly/features/room/data/datasources/demo_room_data_source.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';
import 'package:ohmly/features/room/domain/usecases/flip_switch.dart';
import 'package:ohmly/features/room/domain/usecases/pick_screw.dart';
import 'package:ohmly/features/room/domain/usecases/rate_room.dart';
import 'package:ohmly/features/room/domain/usecases/route_room.dart';
import 'package:ohmly/features/room/domain/usecases/run_room_check.dart';
import 'package:ohmly/features/room/domain/usecases/run_walk_test.dart';
import 'package:ohmly/features/room/domain/usecases/trace_current.dart';
import 'package:ohmly/features/room/domain/usecases/undo_wire.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../helpers/fakes.dart';

void main() {
  const check = RunRoomCheck(CircuitSimulator());
  final flip = FlipSwitch();

  group('RunRoomCheck', () {
    test('lamp follows the switch', () async {
      final room = await demoRoom();
      expect(check(room, {'s1': 0}).loads['lamp1'], LoadState.off);
      expect(check(room, {'s1': 1}).loads['lamp1'], LoadState.bright);
    });

    test('a short trips the MCB and turns every load off', () async {
      final room = await demoRoom();
      final shorted = room.copyWith(
        wiring: room.wiring.add(Wire.parse('s1.B', 'db.N')),
      );
      final result = check(shorted, {'s1': 1});
      expect(result.mcbTripped, isTrue);
      expect(result.isOn('lamp1'), isFalse);
    });
  });

  test('TraceCurrent lights the loop only while the switch is on', () async {
    final room = await demoRoom();
    const trace = TraceCurrent(CurrentFlow());
    expect(trace(room, {'s1': 0}), isEmpty);
    final live = trace(room, {'s1': 1});
    expect(live.keys.toSet(), room.wiring.all.toSet());
  });

  test('RunRoomCheck reports a switch on the neutral', () async {
    final room = await demoRoom();
    final unsafe = room.copyWith(
      wiring: Wiring(
        given: [
          Wire.parse('db.P', 'lamp1.L'),
          Wire.parse('lamp1.N', 's1.A'),
          Wire.parse('s1.B', 'db.N'),
        ],
      ),
    );
    expect(check(unsafe, {'s1': 0}).warnings, [const SwitchOnNeutral('lamp1')]);
  });

  group('FlipSwitch', () {
    test('toggles a switch and leaves the input untouched', () async {
      final room = await demoRoom();
      final before = {'s1': 0};
      expect(flip(room, before, 's1'), {'s1': 1});
      expect(before, {'s1': 0});
    });

    test('ignores ids that are not switches', () async {
      final room = await demoRoom();
      final states = {'s1': 0};
      expect(flip(room, states, 'lamp1'), same(states));
      expect(flip(room, states, 'nope'), same(states));
    });
  });

  group('RunWalkTest on the demo rooms', () {
    const walk = RunWalkTest(ScenarioRunner());
    Future<bool> passes(String id) async =>
        walk((await const DemoRoomDataSource().read(id)).toEntity()).passed;

    test('correct rooms pass', () async {
      for (final id in [
        'demo_one_lamp',
        'demo_series',
        'demo_parallel',
        'demo_staircase',
        'demo_staircase_crossed',
      ]) {
        expect(await passes(id), isTrue, reason: id);
      }
    });

    test('unsafe and shorted rooms fail', () async {
      expect(await passes('demo_switch_on_neutral'), isFalse);
      expect(await passes('demo_short'), isFalse);
    });
  });

  group('RateRoom', () {
    const rate = RateRoom();

    Future<Room> roomWithPar(int par) async {
      final base = await demoRoom();
      // The player places the two switch-side wires; only the neutral is given.
      return Room(
        id: base.id,
        title: base.title,
        fittings: base.fittings,
        wiring: Wiring(
          given: [Wire.parse('lamp1.N', 'db.N')],
          placed: [Wire.parse('db.P', 's1.A'), Wire.parse('s1.B', 'lamp1.L')],
        ),
        scenarios: base.scenarios,
        par: par,
      );
    }

    test('placed wires within par keep the second bulb', () async {
      final room = await roomWithPar(2);
      final report = const RunWalkTest(ScenarioRunner())(room);
      expect(rate(room, report, hintsUsed: 0).count, 3);
    });

    test('placed wires over par lose the second bulb', () async {
      final room = await roomWithPar(1);
      final report = const RunWalkTest(ScenarioRunner())(room);
      final bulbs = rate(room, report, hintsUsed: 0);
      expect(bulbs.withinPar, isFalse);
      expect(bulbs.count, 2);
    });

    test('a failed test earns no bulbs', () async {
      final room = (await roomWithPar(2))
          .copyWith(wiring: Wiring(given: [Wire.parse('lamp1.N', 'db.N')]));
      final report = const RunWalkTest(ScenarioRunner())(room);
      expect(rate(room, report, hintsUsed: 0), Bulbs.none);
    });

    test('a hint costs the third bulb', () async {
      final room = await demoRoom();
      final report = const RunWalkTest(ScenarioRunner())(room);
      expect(rate(room, report, hintsUsed: 1).noHints, isFalse);
    });
  });

  group('PickScrew and UndoWire', () {
    const pick = PickScrew(ScrewPicker());
    const undo = UndoWire(ScrewPicker());

    test('picks against the room fittings and wiring', () async {
      final room = await demoRoom();
      // db.P-s1.A is a given wire in the demo room.
      final o = pick(
        room,
        held: TerminalRef.parse('db.P'),
        picked: TerminalRef.parse('s1.A'),
      );
      expect(o, isA<PickRejected>());
      expect(pick(room, picked: TerminalRef.parse('db.P')), isA<WireStarted>());
    });

    test('undo removes the last placed wire only', () async {
      final room = await demoRoom();
      final extra = room.copyWith(
        wiring: room.wiring.add(Wire.parse('db.P', 'lamp1.L')),
      );
      expect(undo(extra).wiring.placed, isEmpty);
      expect(undo(extra).wiring.given, room.wiring.given);
      expect(undo(room), room);
    });
  });

  group('RouteRoom', () {
    const route = RouteRoom(LaneRouter());

    test('every correctly wired demo room lays out with no crossing', () async {
      for (final id in [
        'demo_one_lamp',
        'demo_series',
        'demo_parallel',
        'demo_staircase',
        'demo_staircase_crossed',
      ]) {
        final room = (await const DemoRoomDataSource().read(id)).toEntity();
        final out = route(room)! as RouteLaidOut;
        expect(out.routes, hasLength(room.wiring.all.length), reason: id);
        expect(
          LaneGeometry(
            room.lanes!,
            spacing: AppSizes.laneSpacing,
          ).crossings(out.routes),
          0,
          reason: id,
        );
      }
    });

    test('a room without lanes has nothing to route', () async {
      final room = await demoRoom();
      final bare = Room(
        id: room.id,
        title: room.title,
        fittings: room.fittings,
        wiring: room.wiring,
      );
      expect(route(bare), isNull);
    });
  });
}
