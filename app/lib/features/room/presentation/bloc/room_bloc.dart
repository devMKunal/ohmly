import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import '../../../hints/domain/usecases/load_hint_tokens.dart';
import '../../../hints/domain/usecases/record_play_day.dart';
import '../../../hints/domain/usecases/spend_hint_token.dart';
import '../../../progress/domain/entities/wiring_draft.dart';
import '../../../progress/domain/usecases/clear_draft.dart';
import '../../../progress/domain/usecases/load_draft.dart';
import '../../../progress/domain/usecases/load_level_progress.dart';
import '../../../progress/domain/usecases/record_level_result.dart';
import '../../../progress/domain/usecases/save_draft.dart';
import '../../domain/entities/room.dart';
import '../../../../core/error/result.dart';
import '../../domain/repositories/room_repository.dart';
import '../../domain/usecases/apply_saved_wires.dart';
import '../../domain/usecases/build_replay.dart';
import '../../domain/usecases/build_room_pass.dart';
import '../../domain/usecases/find_hint.dart';
import '../../domain/usecases/find_next_level.dart';
import '../../domain/usecases/load_chapter_progress.dart';
import '../../domain/usecases/find_short_path.dart';
import '../../domain/usecases/flip_switch.dart';
import '../../domain/usecases/pick_screw.dart';
import '../../domain/usecases/place_hint_wire.dart';
import '../../domain/usecases/rate_room.dart';
import '../../domain/usecases/route_room.dart';
import '../../domain/usecases/run_room_check.dart';
import '../../domain/usecases/run_walk.dart';
import '../../domain/usecases/run_walk_test.dart';
import '../../domain/usecases/trace_current.dart';
import '../../domain/usecases/undo_wire.dart';
import 'room_event.dart';
import 'room_state.dart';

/// One room session. Rules live in use cases; the bloc only turns events
/// into use-case calls and results into states.
class RoomBloc extends Bloc<RoomEvent, RoomState> {
  RoomBloc({
    required this._repository,
    required this._check,
    required this._traceCurrent,
    required this._findShort,
    required this._flipSwitch,
    required this._runWalkTest,
    required this._runWalk,
    required this._buildReplay,
    required this._rate,
    required this._pickScrew,
    required this._undoWire,
    required this._routeRoom,
    required this._recordResult,
    required this._loadProgress,
    required this._loadDraft,
    required this._saveDraft,
    required this._clearDraft,
    required this._applyWires,
    required this._findHint,
    required this._placeHint,
    required this._loadHintTokens,
    required this._spendHintToken,
    required this._recordPlayDay,
    required this._buildPass,
    required this._findNext,
    required this._chapterProgress,
  }) : super(const RoomLoading()) {
    on<RoomStarted>(_onStarted);
    on<SwitchFlipped>(_onSwitchFlipped);
    on<TestPressed>(_onTestPressed);
    on<FittingOpened>(_onFittingOpened);
    on<FittingClosed>(_onFittingClosed);
    on<ScrewPicked>(_onScrewPicked);
    on<UndoPressed>(_onUndoPressed);
    on<HintPressed>(_onHintPressed);
    on<StartOverPressed>(_onStartOver);
    on<MyBestPressed>(_onMyBest);
    on<WalkFinished>(_onWalkFinished);
    on<ReplayRequested>(_onReplayRequested);
    on<ReplayClosed>(_onReplayClosed);
    on<PassClosed>(_onPassClosed);
  }

  final RoomRepository _repository;
  final RunRoomCheck _check;
  final TraceCurrent _traceCurrent;
  final FindShortPath _findShort;
  final FlipSwitch _flipSwitch;
  final RunWalkTest _runWalkTest;
  final RunWalk _runWalk;
  final BuildReplay _buildReplay;
  final RateRoom _rate;
  final PickScrew _pickScrew;
  final UndoWire _undoWire;
  final RouteRoom _routeRoom;
  final RecordLevelResult _recordResult;
  final LoadLevelProgress _loadProgress;
  final LoadDraft _loadDraft;
  final SaveDraft _saveDraft;
  final ClearDraft _clearDraft;
  final ApplySavedWires _applyWires;
  final FindHint _findHint;
  final PlaceHintWire _placeHint;
  final LoadHintTokens _loadHintTokens;
  final SpendHintToken _spendHintToken;
  final RecordPlayDay _recordPlayDay;
  final BuildRoomPass _buildPass;
  final FindNextLevel _findNext;
  final LoadChapterProgress _chapterProgress;

  Future<void> _onStarted(RoomStarted event, Emitter<RoomState> emit) async {
    final result = await _repository.load(event.roomId);
    switch (result) {
      case Err(:final failure):
        emit(RoomLoadFailed(failure));
      case Ok(value: final level):
        // Drafts and bests are conveniences: if either cannot be read the
        // room still opens, fresh. The repositories report anything odd.
        final draft = (await _loadDraft(level.id))
            .when(ok: (d) => d, err: (_) => WiringDraft.empty);
        final best = (await _loadProgress(level.id)).when(
          ok: (p) => p?.bestWiring ?? const <Wire>[],
          err: (_) => const <Wire>[],
        );
        // Hint stays off if the tokens cannot be read.
        final tokens = (await _loadHintTokens()).when<int?>(
          ok: (wallet) => wallet.total,
          err: (_) => null,
        );
        final room = draft.isEmpty
            ? level
            : _applyWires(level, draft.placed, locked: draft.locked);
        final states = {for (final s in room.switches) s.id: 0};
        emit(
          RoomReady(
            room: room,
            switchStates: Map.unmodifiable(states),
            check: _check(room, states),
            live: _traceCurrent(room, states),
            short: _findShort(room, states),
            layout: _routeRoom(room),
            best: best,
            resumed: room.wiring.placed.isNotEmpty,
            hintTokens: tokens,
          ),
        );
    }
  }

  void _onSwitchFlipped(SwitchFlipped event, Emitter<RoomState> emit) {
    // The walker owns the switches while the walk plays.
    if (state case final RoomReady current when !current.walkPlaying) {
      final next = _flipSwitch(
        current.room,
        current.switchStates,
        event.switchId,
      );
      emit(
        current.copyWith(
          switchStates: next,
          check: _check(current.room, next),
          live: _traceCurrent(current.room, next),
          short: _findShort(current.room, next),
        ),
      );
    }
  }

  Future<void> _onTestPressed(
    TestPressed event,
    Emitter<RoomState> emit,
  ) async {
    if (state case final RoomReady current) {
      if (current.walkPlaying) return;
      final report = _runWalkTest(current.room);
      final walk = _runWalk(current.room);
      final bulbs = _rate(current.room, report, hintsUsed: current.hintsUsed);
      // Passed: the pass screen shows the room lit and the wiring drawn.
      final pass = bulbs.solved ? _buildPass(current.room) : null;
      emit(
        current.copyWith(
          pass: () => pass,
          report: () => report,
          walk: () => walk,
          walkPlaying: walk != null,
          replay: () => null,
          openFittingId: () => null,
          bulbs: () => bulbs,
          saveFailure: () => null,
          hintNotice: () => null,
          streakBonus: 0,
        ),
      );
      // The chapter as it was, to tell whether this pass completes it.
      final before = pass == null
          ? null
          : await _chapterProgress(current.room.id);
      final saved = await _recordResult(
        levelId: current.room.id,
        bulbs: bulbs,
        wiring: current.room.wiring,
      );
      if (saved case Ok(value: final progress?)) {
        // Passed: the next visit starts fresh, with "My best" to reload it.
        unawaited(_clearDraft(current.room.id));
        if (state case final RoomReady now) {
          emit(now.copyWith(best: progress.bestWiring));
        }
        // A passed test counts today towards the hint streak.
        if ((await _recordPlayDay()) case Ok(value: final update)) {
          if (state case final RoomReady now) {
            emit(
              now.copyWith(
                hintTokens: () => update.wallet.total,
                streakBonus: update.earned,
              ),
            );
          }
        }
      }
      // The pass screen's Next level and street of homes, once the save
      // may have lit a home or opened a chapter.
      if (pass != null) {
        final next = await _findNext(current.room.id);
        final chapter = (await _chapterProgress(current.room.id))
            ?.since(before);
        if (next != null || chapter != null) {
          if (state case final RoomReady now when now.pass == pass) {
            emit(
              now.copyWith(
                pass: () =>
                    pass.withFollowUp(nextLevelId: next, chapter: chapter),
              ),
            );
          }
        }
      }
      // Only flag a failure if the player is still looking at this test.
      if (state case final RoomReady now when now.report == report) {
        saved.when(
          ok: (_) {},
          err: (failure) => emit(now.copyWith(saveFailure: () => failure)),
        );
      }
    }
  }

  void _onFittingOpened(FittingOpened event, Emitter<RoomState> emit) {
    if (state case final RoomReady current when !current.walkPlaying) {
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
      if (current.room.wiring.removable.isEmpty) return;
      emit(_rewired(current, _undoWire(current.room)));
    }
  }

  /// Finds a wire first and only then spends a token, so a Hint that
  /// cannot help costs nothing. Taps while it works are ignored, and a
  /// wiring change meanwhile drops the answer.
  Future<void> _onHintPressed(
    HintPressed event,
    Emitter<RoomState> emit,
  ) async {
    if (state case final RoomReady current) {
      if (current.walkPlaying || current.hintBusy) return;
      if (current.hintTokens == null) return;
      if (current.hintTokens == 0) {
        emit(current.copyWith(hintNotice: () => HintNotice.noTokens));
        return;
      }
      emit(current.copyWith(hintBusy: true, hintNotice: () => null));
      final found = await _findHint(current.room);
      if (state case final RoomReady now when now.room == current.room) {
        final notice = switch (found) {
          Err() => HintNotice.failed,
          Ok(value: HintNotNeeded()) => HintNotice.notNeeded,
          Ok(value: HintStuck()) => HintNotice.stuck,
          Ok(value: HintNotFound()) => HintNotice.notFound,
          Ok(value: HintWire()) => null,
        };
        if (found case Ok(value: HintWire(:final wire))) {
          await _spendAndPlace(wire, emit);
        } else {
          emit(now.copyWith(hintBusy: false, hintNotice: () => notice));
        }
      } else if (state case final RoomReady now) {
        emit(now.copyWith(hintBusy: false));
      }
    }
  }

  Future<void> _spendAndPlace(Wire wire, Emitter<RoomState> emit) async {
    final spent = await _spendHintToken();
    if (state case final RoomReady now) {
      switch (spent) {
        case Ok(value: final wallet?):
          // Placed on the wiring there now: the token is spent either way.
          emit(
            _rewired(
              now,
              _placeHint(now.room, wire),
            ).copyWith(hintTokens: () => wallet.total, hintBusy: false),
          );
        case Ok(value: null):
          emit(
            now.copyWith(
              hintTokens: () => 0,
              hintBusy: false,
              hintNotice: () => HintNotice.noTokens,
            ),
          );
        case Err():
          emit(
            now.copyWith(hintBusy: false, hintNotice: () => HintNotice.failed),
          );
      }
    }
  }

  void _onStartOver(StartOverPressed event, Emitter<RoomState> emit) {
    if (state case final RoomReady current) {
      final wiring = current.room.wiring;
      if (wiring.removable.isEmpty) return;
      emit(
        _rewired(
          current,
          _applyWires(current.room, const [], locked: wiring.locked),
        ),
      );
    }
  }

  void _onMyBest(MyBestPressed event, Emitter<RoomState> emit) {
    if (state case final RoomReady current) {
      if (current.best.isEmpty) return;
      // Hint wires stay: the bulb they cost is already gone this attempt.
      final locked = current.room.wiring.locked;
      emit(
        _rewired(
          current,
          _applyWires(current.room, current.best, locked: locked),
        ),
      );
    }
  }

  void _onWalkFinished(WalkFinished event, Emitter<RoomState> emit) {
    if (state case final RoomReady current when current.walkPlaying) {
      emit(current.copyWith(walkPlaying: false));
    }
  }

  void _onReplayRequested(ReplayRequested event, Emitter<RoomState> emit) {
    if (state case final RoomReady current when !current.walkPlaying) {
      final replay = _buildReplay(
        current.room,
        index: event.index,
        walk: current.walk,
        report: current.report,
      );
      if (replay != null) emit(current.copyWith(replay: () => replay));
    }
  }

  void _onReplayClosed(ReplayClosed event, Emitter<RoomState> emit) {
    if (state case final RoomReady current when current.replay != null) {
      emit(current.copyWith(replay: () => null));
    }
  }

  void _onPassClosed(PassClosed event, Emitter<RoomState> emit) {
    if (state case final RoomReady current when current.pass != null) {
      emit(current.copyWith(pass: () => null));
    }
  }

  /// New wiring: keep it as the draft, re-check the room and drop the stale
  /// test report. The draft write is not awaited so taps never wait on
  /// disk; writes still land in order, and a failed one only costs the
  /// resume (the repository reports anything unexpected).
  RoomReady _rewired(RoomReady current, Room room) {
    unawaited(_saveDraft(room.id, room.wiring));
    return current.copyWith(
      room: room,
      check: _check(room, current.switchStates),
      live: _traceCurrent(room, current.switchStates),
      short: _findShort(room, current.switchStates),
      layout: () => _routeRoom(room),
      report: () => null,
      walk: () => null,
      walkPlaying: false,
      replay: () => null,
      bulbs: () => null,
      pass: () => null,
      saveFailure: () => null,
      held: () => null,
      rejection: () => null,
      resumed: false,
      hintNotice: () => null,
      streakBonus: 0,
    );
  }
}
