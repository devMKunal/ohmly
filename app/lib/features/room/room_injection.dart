import 'package:get_it/get_it.dart';
import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import '../../core/config/flavor.dart';
import 'data/datasources/asset_room_data_source.dart';
import 'data/datasources/combined_room_data_source.dart';
import 'data/datasources/demo_room_data_source.dart';
import 'data/datasources/hint_data_source.dart';
import 'data/datasources/isolate_hint_data_source.dart';
import 'data/datasources/room_data_source.dart';
import 'data/repositories/hint_repository_impl.dart';
import 'data/repositories/room_repository_impl.dart';
import 'domain/repositories/hint_repository.dart';
import 'domain/repositories/room_repository.dart';
import 'domain/usecases/apply_saved_wires.dart';
import 'domain/usecases/build_replay.dart';
import 'domain/usecases/build_room_pass.dart';
import 'domain/usecases/find_hint.dart';
import 'domain/usecases/find_next_level.dart';
import 'domain/usecases/load_chapter_progress.dart';
import 'domain/usecases/find_short_path.dart';
import 'domain/usecases/flip_switch.dart';
import 'domain/usecases/pick_screw.dart';
import 'domain/usecases/place_hint_wire.dart';
import 'domain/usecases/rate_room.dart';
import 'domain/usecases/route_room.dart';
import 'domain/usecases/run_room_check.dart';
import 'domain/usecases/run_walk.dart';
import 'domain/usecases/run_walk_test.dart';
import 'domain/usecases/trace_current.dart';
import 'domain/usecases/undo_wire.dart';
import 'presentation/bloc/room_bloc.dart';
import 'presentation/bloc/room_list_cubit.dart';

/// Everything the room feature needs. Rooms come from the bundled level
/// files; dev builds also list the showcase rooms (dropped from prod).
/// Needs the progress, hints and town features registered first.
void registerRoomFeature(GetIt di) {
  di
    ..registerLazySingleton<RoomDataSource>(
      () => Flavor.isDev
          ? CombinedRoomDataSource([
              AssetRoomDataSource(di()),
              const DemoRoomDataSource(),
            ])
          : AssetRoomDataSource(di()),
    )
    ..registerLazySingleton<RoomRepository>(
      () => RoomRepositoryImpl(di(), di()),
    )
    ..registerLazySingleton(CircuitSimulator.new)
    ..registerLazySingleton(() => RunRoomCheck(di()))
    ..registerLazySingleton(CurrentFlow.new)
    ..registerLazySingleton(() => TraceCurrent(di()))
    ..registerLazySingleton(ShortPath.new)
    ..registerLazySingleton(() => FindShortPath(di()))
    ..registerLazySingleton(
      () => MomentTracer(simulator: di(), currentFlow: di(), shortPath: di()),
    )
    ..registerLazySingleton(() => WalkRunner(di()))
    ..registerLazySingleton(() => RunWalk(di()))
    ..registerLazySingleton(() => BuildReplay(di()))
    ..registerLazySingleton(FlipSwitch.new)
    ..registerLazySingleton(() => ScenarioRunner(di()))
    ..registerLazySingleton(() => RunWalkTest(di()))
    ..registerLazySingleton(RateRoom.new)
    ..registerLazySingleton(ScrewPicker.new)
    ..registerLazySingleton(() => PickScrew(di()))
    ..registerLazySingleton(() => UndoWire(di()))
    ..registerLazySingleton(LaneRouter.new)
    ..registerLazySingleton(() => RouteRoom(di()))
    ..registerLazySingleton(ApplySavedWires.new)
    ..registerLazySingleton(HintFinder.new)
    ..registerLazySingleton<HintDataSource>(() => IsolateHintDataSource(di()))
    ..registerLazySingleton<HintRepository>(
      () => HintRepositoryImpl(di(), di()),
    )
    ..registerLazySingleton(() => FindHint(di()))
    ..registerLazySingleton(PlaceHintWire.new)
    ..registerLazySingleton(SchematicBuilder.new)
    ..registerLazySingleton(() => BuildRoomPass(di(), di(), di()))
    ..registerLazySingleton(() => FindNextLevel(di()))
    ..registerLazySingleton(() => LoadChapterProgress(di()))
    ..registerFactory(
      () => RoomListCubit(repository: di(), loadProgress: di(), loadTown: di()),
    )
    ..registerFactory(
      () => RoomBloc(
        repository: di(),
        check: di(),
        traceCurrent: di(),
        findShort: di(),
        flipSwitch: di(),
        runWalkTest: di(),
        runWalk: di(),
        buildReplay: di(),
        rate: di(),
        pickScrew: di(),
        undoWire: di(),
        routeRoom: di(),
        recordResult: di(),
        loadProgress: di(),
        loadDraft: di(),
        saveDraft: di(),
        clearDraft: di(),
        applyWires: di(),
        findHint: di(),
        placeHint: di(),
        loadHintTokens: di(),
        spendHintToken: di(),
        recordPlayDay: di(),
        buildPass: di(),
        findNext: di(),
        chapterProgress: di(),
      ),
    );
}
