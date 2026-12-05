import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/features/room/domain/usecases/apply_saved_wires.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../helpers/fakes.dart';

void main() {
  test(
    'replaces placed wires, keeps given ones, drops unknown screws',
    () async {
      final room = await demoRoom();
      final wire = Wire.parse('db.N', 's1.A');
      final applied = const ApplySavedWires()(room, [
        wire,
        Wire.parse('db.P', 'ghost.X'),
      ]);
      expect(applied.wiring.given, room.wiring.given);
      expect(
        applied.wiring.placed.where((w) => !room.wiring.given.contains(w)),
        [wire],
      );
      expect(applied.wiring.all.any((w) => w.a.fittingId == 'ghost'), isFalse);
    },
  );
}
