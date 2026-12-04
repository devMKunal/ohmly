import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/room/domain/repositories/room_repository.dart';
import 'package:ohmly/features/room/presentation/bloc/room_list_cubit.dart';
import 'package:ohmly/features/room/presentation/bloc/room_list_state.dart';

import '../../../../helpers/fakes.dart';

class _MockRepo extends Mock implements RoomRepository {}

void main() {
  late _MockRepo repo;

  setUp(() => repo = _MockRepo());

  blocTest<RoomListCubit, RoomListState>(
    'emits the rooms',
    setUp: () async {
      final room = await demoRoom();
      when(() => repo.loadAll()).thenAnswer((_) async => Ok([room]));
    },
    build: () => RoomListCubit(repository: repo),
    act: (c) => c.load(),
    expect: () => [isA<RoomListReady>()],
  );

  blocTest<RoomListCubit, RoomListState>(
    'emits the failure',
    setUp: () =>
        when(() => repo.loadAll())
            .thenAnswer((_) async => const Err(ContentFailure())),
    build: () => RoomListCubit(repository: repo),
    act: (c) => c.load(),
    expect: () => [const RoomListFailed(ContentFailure())],
  );
}
