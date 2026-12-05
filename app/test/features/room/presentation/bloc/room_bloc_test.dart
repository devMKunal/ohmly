import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';
import 'package:ohmly/features/room/domain/repositories/room_repository.dart';
import 'package:ohmly/features/room/domain/usecases/flip_switch.dart';
import 'package:ohmly/features/room/domain/usecases/rate_room.dart';
import 'package:ohmly/features/room/domain/usecases/run_room_check.dart';
import 'package:ohmly/features/room/domain/usecases/run_walk_test.dart';
import 'package:ohmly/features/room/presentation/bloc/room_bloc.dart';
import 'package:ohmly/features/room/presentation/bloc/room_event.dart';
import 'package:ohmly/features/room/presentation/bloc/room_state.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

class _MockRepo extends Mock implements RoomRepository {}

void main() {
  late _MockRepo repo;
  late Room room;

  setUp(() async {
    repo = _MockRepo();
    room = await demoRoom();
  });

  RoomBloc build() => RoomBloc(
    repository: repo,
    check: const RunRoomCheck(CircuitSimulator()),
    flipSwitch: FlipSwitch(),
    runWalkTest: const RunWalkTest(ScenarioRunner()),
    rate: const RateRoom(),
  );

  blocTest<RoomBloc, RoomState>(
    'loads with the lamp off, then flipping s1 turns it on',
    setUp: () => when(() => repo.load(any())).thenAnswer((_) async => Ok(room)),
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SwitchFlipped('s1'));
    },
    expect: () => [
      isA<RoomReady>().having(
        (s) => s.check.loads['lamp1'],
        'lamp',
        LoadState.off,
      ),
      isA<RoomReady>().having(
        (s) => s.check.loads['lamp1'],
        'lamp',
        LoadState.bright,
      ),
    ],
  );

  blocTest<RoomBloc, RoomState>(
    'a failed load shows the failure',
    setUp: () =>
        when(() => repo.load(any()))
            .thenAnswer((_) async => const Err(ContentFailure('gone'))),
    build: build,
    act: (bloc) => bloc.add(const RoomStarted('nope')),
    expect: () => [const RoomLoadFailed(ContentFailure('gone'))],
  );

  blocTest<RoomBloc, RoomState>(
    'ignores switch taps before the room loads',
    build: build,
    act: (bloc) => bloc.add(const SwitchFlipped('s1')),
    expect: () => <RoomState>[],
  );

  blocTest<RoomBloc, RoomState>(
    'Walk · Test on the correct demo room passes and lights all 3 bulbs',
    setUp: () => when(() => repo.load(any())).thenAnswer((_) async => Ok(room)),
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
    },
    skip: 1,
    expect: () => [
      isA<RoomReady>()
          .having((s) => s.report?.passed, 'passed', isTrue)
          .having((s) => s.bulbs?.count, 'bulbs', 3),
    ],
  );

  blocTest<RoomBloc, RoomState>(
    'a later switch flip keeps the last test report',
    setUp: () => when(() => repo.load(any())).thenAnswer((_) async => Ok(room)),
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
      bloc.add(const SwitchFlipped('s1'));
    },
    verify: (bloc) {
      final s = bloc.state as RoomReady;
      expect(s.report, isNotNull);
      expect(s.switchStates['s1'], 1);
    },
  );
}
