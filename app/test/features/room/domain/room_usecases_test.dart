import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/features/room/domain/usecases/flip_switch.dart';
import 'package:ohmly/features/room/domain/usecases/run_room_check.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../helpers/fakes.dart';

void main() {
  final check = RunRoomCheck();
  final flip = FlipSwitch();

  group('RunRoomCheck', () {
    test('lamp follows the switch', () async {
      final room = await demoRoom();
      expect(check(room, {'s1': 0}).loadsOn['lamp1'], isFalse);
      expect(check(room, {'s1': 1}).loadsOn['lamp1'], isTrue);
    });

    test('a short trips the MCB and turns every load off', () async {
      final room = await demoRoom();
      final shorted = room.copyWith(
        wiring: room.wiring.add(Wire.parse('s1.B', 'db.N')),
      );
      final result = check(shorted, {'s1': 1});
      expect(result.mcbTripped, isTrue);
      expect(result.loadsOn['lamp1'], isFalse);
    });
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
