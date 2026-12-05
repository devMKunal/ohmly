import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/progress/domain/entities/level_progress.dart';
import 'package:ohmly/features/progress/domain/usecases/load_all_progress.dart';
import 'package:ohmly/features/room/domain/repositories/room_repository.dart';
import 'package:ohmly/features/room/presentation/bloc/room_list_cubit.dart';
import 'package:ohmly/features/room/presentation/bloc/room_list_state.dart';

import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

class _MockRepo extends Mock implements RoomRepository {}

class _MockLoadProgress extends Mock implements LoadAllProgress {}

void main() {
  late _MockRepo repo;
  late _MockLoadProgress loadProgress;

  final saved = LevelProgress(
    levelId: 'demo_one_lamp',
    bulbs: const Bulbs(solved: true, withinPar: false, noHints: true),
    bestWires: 4,
    updatedAt: DateTime.utc(2026, 12, 5),
  );

  setUp(() {
    repo = _MockRepo();
    loadProgress = _MockLoadProgress();
    when(() => loadProgress())
        .thenAnswer((_) async => Ok({saved.levelId: saved}));
  });

  RoomListCubit build() =>
      RoomListCubit(repository: repo, loadProgress: loadProgress);

  blocTest<RoomListCubit, RoomListState>(
    'emits the rooms',
    setUp: () async {
      final room = await demoRoom();
      when(() => repo.loadAll()).thenAnswer((_) async => Ok([room]));
    },
    build: build,
    act: (c) => c.load(),
    expect: () => [
      isA<RoomListReady>().having(
        (s) => s.progress['demo_one_lamp']?.bulbs.count,
        'saved bulbs',
        2,
      ),
    ],
  );

  blocTest<RoomListCubit, RoomListState>(
    'unreadable progress still lists the rooms, unlit',
    setUp: () async {
      final room = await demoRoom();
      when(() => repo.loadAll()).thenAnswer((_) async => Ok([room]));
      when(() => loadProgress())
          .thenAnswer((_) async => const Err(StorageFailure()));
    },
    build: build,
    act: (c) => c.load(),
    expect: () => [
      isA<RoomListReady>()
          .having((s) => s.rooms, 'rooms', hasLength(1))
          .having((s) => s.progress, 'progress', isEmpty),
    ],
  );

  blocTest<RoomListCubit, RoomListState>(
    'emits the failure',
    setUp: () =>
        when(() => repo.loadAll())
            .thenAnswer((_) async => const Err(ContentFailure())),
    build: build,
    act: (c) => c.load(),
    expect: () => [const RoomListFailed(ContentFailure())],
  );
}
