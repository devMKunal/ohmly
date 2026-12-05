import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../progress/domain/usecases/record_level_result.dart';
import '../../domain/entities/room.dart';
import '../../domain/repositories/room_repository.dart';
import '../../domain/usecases/flip_switch.dart';
import '../../domain/usecases/pick_screw.dart';
import '../../domain/usecases/rate_room.dart';
import '../../domain/usecases/route_room.dart';
import '../../domain/usecases/run_room_check.dart';
import '../../domain/usecases/run_walk_test.dart';
import '../../domain/usecases/undo_wire.dart';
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
    required this._pickScrew,
    required this._undoWire,
    required this._routeRoom,
    required this._recordResult,
  }) : super(const RoomLoading()) {
    on<RoomStarted>(_onStarted);
    on<SwitchFlipped>(_onSwitchFlipped);
    on<TestPressed>(_onTestPressed);
    on<FittingOpened>(_onFittingOpened);
    on<FittingClosed>(_onFittingClosed);
    on<ScrewPicked>(_onScrewPicked);
    on<UndoPressed>(_onUndoPressed);
  }

  final RoomRepository _repository;
  final RunRoomCheck _check;
  final FlipSwitch _flipSwitch;
  final RunWalkTest _runWalkTest;
  final RateRoom _rate;
  final PickScrew _pickScrew;
  final UndoWire _undoWire;
  final RouteRoom _routeRoom;
  final RecordLevelResult _recordResult;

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
            layout: _routeRoom(room),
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

  Future<void> _onTestPressed(
    TestPressed event,
    Emitter<RoomState> emit,
  ) async {
    if (state case final RoomReady current) {
      final report = _runWalkTest(current.room);
      // Hints arrive with the hint tokens feature; none can be used yet.
      final bulbs = _rate(current.room, report, hintsUsed: 0);
      emit(
        current.copyWith(
          report: () => report,
          bulbs: () => bulbs,
          saveFailure: () => null,
        ),
      );
      final saved = await _recordResult(
        levelId: current.room.id,
        bulbs: bulbs,
        wires: current.room.wiring.placedCount,
      );
      // Only flag the failure if the player is still looking at this test.
      if (state case final RoomReady now when now.report == report) {
        saved.when(
          ok: (_) {},
          err: (failure) => emit(now.copyWith(saveFailure: () => failure)),
        );
      }
    }
  }

  void _onFittingOpened(FittingOpened event, Emitter<RoomState> emit) {
    if (state case final RoomReady current) {
      final known = current.room.fittings.any((f) => f.id == event.fittingId);
      if (!known) return;
      emit(
        current.copyWith(
          openFittingId: () => event.fittingId,
          rejection: () => null,
        ),
      );
    }
  }

  void _onFittingClosed(FittingClosed event, Emitter<RoomState> emit) {
    if (state case final RoomReady current) {
      emit(current.copyWith(openFittingId: () => null, rejection: () => null));
    }
  }

  void _onScrewPicked(ScrewPicked event, Emitter<RoomState> emit) {
    if (state case final RoomReady current) {
      final outcome = _pickScrew(
        current.room,
        held: current.held,
        picked: event.screw,
      );
      emit(switch (outcome) {
        WireStarted(:final end) => current.copyWith(
          held: () => end,
          rejection: () => null,
        ),
        WireCancelled() => current.copyWith(
          held: () => null,
          rejection: () => null,
        ),
        PickRejected(:final reason) => current.copyWith(
          rejection: () => reason,
        ),
        WirePlaced(:final wiring) => _rewired(
          current,
          current.room.copyWith(wiring: wiring),
        ),
      });
    }
  }

  void _onUndoPressed(UndoPressed event, Emitter<RoomState> emit) {
    if (state case final RoomReady current) {
      if (current.room.wiring.placed.isEmpty) return;
      emit(_rewired(current, _undoWire(current.room)));
    }
  }

  /// New wiring: re-check the room and drop the stale test report.
  RoomReady _rewired(RoomReady current, Room room) => current.copyWith(
    room: room,
    check: _check(room, current.switchStates),
    layout: () => _routeRoom(room),
    report: () => null,
    bulbs: () => null,
    saveFailure: () => null,
    held: () => null,
    rejection: () => null,
  );
}
