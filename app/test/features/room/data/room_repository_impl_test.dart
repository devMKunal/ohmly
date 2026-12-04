import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/room/data/datasources/demo_room_data_source.dart';
import 'package:ohmly/features/room/data/datasources/room_data_source.dart';
import 'package:ohmly/features/room/data/models/room_model.dart';
import 'package:ohmly/features/room/data/repositories/room_repository_impl.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';

import '../../../helpers/fakes.dart';

class _MockSource extends Mock implements RoomDataSource {}

void main() {
  late RecordingErrorReporter reporter;

  setUp(() => reporter = RecordingErrorReporter());

  test('maps the data source model to a Room', () async {
    final repo = RoomRepositoryImpl(const DemoRoomDataSource(), reporter);
    final room = okValue(await repo.load('demo'));
    expect(room.fittings.map((f) => f.id), ['db', 's1', 'lamp1']);
    expect(room.wiring.given, hasLength(3));
  });

  test('a missing room becomes a ContentFailure, not reported', () async {
    final source = _MockSource();
    when(() => source.read(any())).thenThrow(const ContentException('gone'));
    final r = await RoomRepositoryImpl(source, reporter).load('x');
    expect((r as Err<Room>).failure, isA<ContentFailure>());
    expect(reporter.errors, isEmpty);
  });

  test('an unknown fitting kind in the data is a ContentFailure', () async {
    final source = _MockSource();
    when(() => source.read(any())).thenAnswer(
      (_) async => RoomModel.fromJson({
        'id': 'x',
        'fittings': [
          {'id': 'd', 'kind': 'dimmer', 'at': 'a'},
        ],
      }),
    );
    final r = await RoomRepositoryImpl(source, reporter).load('x');
    expect((r as Err<Room>).failure, isA<ContentFailure>());
  });

  test('malformed JSON throws ContentException', () {
    expect(
      () => RoomModel.fromJson({'id': 'x', 'fittings': 'nope'}),
      throwsA(isA<ContentException>()),
    );
  });
}
