import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/room_repository.dart';
import '../../domain/usecases/flip_switch.dart';
import '../../domain/usecases/run_room_check.dart';
import 'room_event.dart';
import 'room_state.dart';

/// One room session. Rules live in use cases; the bloc only turns events
/// into use-case calls and results into states.
class RoomBloc extends Bloc<RoomEvent, RoomState> {
  RoomBloc({
    required this._repository,
    required this._check,
    required this._flipSwitch,
  }) : super(const RoomLoading()) {
    on<RoomStarted>(_onStarted);
    on<SwitchFlipped>(_onSwitchFlipped);
  }

  final RoomRepository _repository;
  final RunRoomCheck _check;
  final FlipSwitch _flipSwitch;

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
    if (state case RoomReady(:final room, :final switchStates)) {
      final next = _flipSwitch(room, switchStates, event.switchId);
      emit(
        RoomReady(room: room, switchStates: next, check: _check(room, next)),
      );
    }
  }
}
