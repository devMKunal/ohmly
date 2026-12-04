import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/features/room/domain/usecases/flip_switch.dart';
import 'package:ohmly/features/room/domain/usecases/run_room_check.dart';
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
}
