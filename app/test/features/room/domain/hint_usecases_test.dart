import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/features/room/data/datasources/hint_data_source.dart';
import 'package:ohmly/features/room/data/repositories/hint_repository_impl.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';
import 'package:ohmly/features/room/domain/usecases/apply_saved_wires.dart';
import 'package:ohmly/features/room/domain/usecases/find_hint.dart';
import 'package:ohmly/features/room/domain/usecases/place_hint_wire.dart';
import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import '../../../helpers/fakes.dart';

/// Records what the repository hands the search, and answers [outcome].
class _SpySource implements HintDataSource {
  Level? level;
  Wiring? wiring;
  HintOutcome outcome = const HintNotNeeded();
  Object? error;

  @override
  Future<HintOutcome> find(Level level, Wiring wiring) async {
    this.level = level;
    this.wiring = wiring;
    if (error case final e?) throw e;
    return outcome;
  }
}

void main() {
  late Room room;
  final hint = Wire.parse('db.N', 'lamp1.N');

  setUp(() async {
    final demo = await demoRoom();
    room = Room(
      id: 'blank',
      title: 'Blank',
      fittings: demo.fittings,
      wiring: Wiring.empty,
      scenarios: demo.scenarios,
      par: 3,
      solution: demo.wiring.given.toList(),
    );
  });

  test('PlaceHintWire lands the wire locked', () {
    final placed = const PlaceHintWire()(room, hint);
    expect(placed.wiring.placed, {hint});
    expect(placed.wiring.locked, {hint});
  });

  test('ApplySavedWires puts locked wires back locked', () {
    final other = Wire.parse('db.P', 's1.A');
    final applied = const ApplySavedWires()(room, [other], locked: [hint]);
    expect(applied.wiring.placed, {other, hint});
    expect(applied.wiring.locked, {hint});
  });

  test(
    'FindHint hands the search the room as a level, and its wiring',
    () async {
      final source = _SpySource()..outcome = HintWire(hint);
      final find = FindHint(
        HintRepositoryImpl(source, RecordingErrorReporter()),
      );
      final wired = room.copyWith(
        wiring: room.wiring.add(Wire.parse('db.P', 's1.A')),
      );
      expect(okValue(await find(wired)), HintWire(hint));
      expect(source.level?.id, 'blank');
      expect(source.level?.solution, room.solution);
      expect(source.level?.par, 3);
      expect(source.wiring, wired.wiring);
    },
  );

  test('a search that throws is reported and becomes a failure', () async {
    final reporter = RecordingErrorReporter();
    final source = _SpySource()..error = StateError('boom');
    final result = await FindHint(HintRepositoryImpl(source, reporter))(room);
    result.when(
      ok: (_) => fail('expected Err'),
      err: (f) => expect(f, isA<UnexpectedFailure>()),
    );
    expect(reporter.errors, isNotEmpty);
  });
}
