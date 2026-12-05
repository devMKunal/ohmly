import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/room_repository.dart';
import '../../domain/usecases/flip_switch.dart';
import '../../domain/usecases/rate_room.dart';
import '../../domain/usecases/run_room_check.dart';
import '../../domain/usecases/run_walk_test.dart';
import 'room_event.dart';
import 'room_state.dart';

/// One room session. Rules live in use cases; the bloc only turns events
/// into use-case calls and results into states.
class RoomBloc extends Bloc<RoomEvent, RoomState> {
  RoomBloc({
    required this._repository,
    required this._check,
    required this._flipSwitch,
    required this._runWalkTest,
    required this._rate,
  }) : super(const RoomLoading()) {
    on<RoomStarted>(_onStarted);
    on<SwitchFlipped>(_onSwitchFlipped);
    on<TestPressed>(_onTestPressed);
  }

  final RoomRepository _repository;
  final RunRoomCheck _check;
  final FlipSwitch _flipSwitch;
  final RunWalkTest _runWalkTest;
  final RateRoom _rate;

  Future<void> _onStarted(RoomStarted event, Emitter<RoomState> emit) async {
    final result = await _repository.load(event.roomId);
    emit(
      result.when(
        ok: (room) {
          final states = {for (final s in room.switches) s.id: 0};
          return RoomReady(
            room: room,
            switchStates: Map.unmodifiable(states),
            check: _check(room, states),
          );
        },
        err: RoomLoadFailed.new,
      ),
    );
  }

  void _onSwitchFlipped(SwitchFlipped event, Emitter<RoomState> emit) {
    if (state case final RoomReady current) {
      final next = _flipSwitch(
        current.room,
        current.switchStates,
        event.switchId,
      );
      emit(
        current.copyWith(switchStates: next, check: _check(current.room, next)),
      );
    }
  }

  void _onTestPressed(TestPressed event, Emitter<RoomState> emit) {
    if (state case final RoomReady current) {
      final report = _runWalkTest(current.room);
      // Hints arrive with the hint tokens feature; none can be used yet.
      final bulbs = _rate(current.room, report, hintsUsed: 0);
      emit(current.copyWith(report: report, bulbs: bulbs));
    }
  }
}
