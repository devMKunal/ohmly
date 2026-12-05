import 'package:get_it/get_it.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import 'data/datasources/demo_room_data_source.dart';
import 'data/datasources/room_data_source.dart';
import 'data/repositories/room_repository_impl.dart';
import 'domain/repositories/room_repository.dart';
import 'domain/usecases/flip_switch.dart';
import 'domain/usecases/pick_screw.dart';
import 'domain/usecases/rate_room.dart';
import 'domain/usecases/route_room.dart';
import 'domain/usecases/run_room_check.dart';
import 'domain/usecases/run_walk_test.dart';
import 'domain/usecases/undo_wire.dart';
import 'presentation/bloc/room_bloc.dart';
import 'presentation/bloc/room_list_cubit.dart';

/// Everything the room feature needs. Swapping the demo source for the
/// level JSON source in week 4 changes one line here and nothing else.
void registerRoomFeature(GetIt di) {
  di
    ..registerLazySingleton<RoomDataSource>(DemoRoomDataSource.new)
    ..registerLazySingleton<RoomRepository>(
      () => RoomRepositoryImpl(di(), di()),
    )
    ..registerLazySingleton(CircuitSimulator.new)
    ..registerLazySingleton(() => RunRoomCheck(di()))
    ..registerLazySingleton(FlipSwitch.new)
    ..registerLazySingleton(() => ScenarioRunner(di()))
    ..registerLazySingleton(() => RunWalkTest(di()))
    ..registerLazySingleton(RateRoom.new)
    ..registerLazySingleton(ScrewPicker.new)
    ..registerLazySingleton(() => PickScrew(di()))
    ..registerLazySingleton(() => UndoWire(di()))
    ..registerLazySingleton(LaneRouter.new)
    ..registerLazySingleton(() => RouteRoom(di()))
    ..registerFactory(() => RoomListCubit(repository: di()))
    ..registerFactory(
      () => RoomBloc(
        repository: di(),
        check: di(),
        flipSwitch: di(),
        runWalkTest: di(),
        rate: di(),
        pickScrew: di(),
        undoWire: di(),
        routeRoom: di(),
      ),
    );
}
