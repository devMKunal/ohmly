import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/case_replay.dart';
import '../../domain/entities/room.dart';

sealed class RoomState extends Equatable {
  const RoomState();

  @override
  List<Object?> get props => [];
}

final class RoomLoading extends RoomState {
  const RoomLoading();
}

final class RoomReady extends RoomState {
  const RoomReady({
    required this.room,
    required this.switchStates,
    required this.check,
    this.live = const {},
    this.short = const [],
    this.report,
    this.walk,
    this.walkPlaying = false,
    this.replay,
    this.bulbs,
    this.saveFailure,
    this.openFittingId,
    this.held,
    this.rejection,
    this.layout,
    this.best = const [],
    this.resumed = false,
  });

  final Room room;
  final Map<String, int> switchStates;
  final SimResult check;

  /// Wires carrying current now, each with the end the current enters
  /// from (see `TraceCurrent`).
  final Map<Wire, TerminalRef> live;

  /// The wires of a short (P joined straight to N), flashing while the MCB
  /// is tripped; empty otherwise.
  final List<Wire> short;

  /// The last Walk · Test, or null before the first one or after the
  /// wiring changed.
  final TestReport? report;

  /// The walk of the last Walk · Test, on levels that have one.
  final WalkReport? walk;

  /// The walker is on the move: results and bulbs wait until the walk
  /// ends.
  final bool walkPlaying;

  /// A failed row being replayed slowly, if any.
  final CaseReplay? replay;

  /// Bulbs earned by [report].
  final Bulbs? bulbs;

  /// Saving the passed test failed; the bulbs still show, a note says the
  /// result was not kept.
  final Failure? saveFailure;

  /// The fitting whose close-up is open, if any.
  final String? openFittingId;

  /// The first end of a wire being placed, if any.
  final TerminalRef? held;

  /// Why the last screw tap did nothing, for the shake.
  final PickRejection? rejection;

  /// The wires laid along the room's lanes, or null with no lane map.
  final RouteResult? layout;

  /// The wires of the player's best pass on this level; empty if none.
  final List<Wire> best;

  /// The wiring came back from a draft and has not been changed yet.
  final bool resumed;

  /// Nullable fields take a getter so they can be cleared.
  RoomReady copyWith({
    Room? room,
    Map<String, int>? switchStates,
    SimResult? check,
    Map<Wire, TerminalRef>? live,
    List<Wire>? short,
    TestReport? Function()? report,
    WalkReport? Function()? walk,
    bool? walkPlaying,
    CaseReplay? Function()? replay,
    Bulbs? Function()? bulbs,
    Failure? Function()? saveFailure,
    String? Function()? openFittingId,
    TerminalRef? Function()? held,
    PickRejection? Function()? rejection,
    RouteResult? Function()? layout,
    List<Wire>? best,
    bool? resumed,
  }) => RoomReady(
    room: room ?? this.room,
    switchStates: switchStates ?? this.switchStates,
    check: check ?? this.check,
    live: live ?? this.live,
    short: short ?? this.short,
    report: report != null ? report() : this.report,
    walk: walk != null ? walk() : this.walk,
    walkPlaying: walkPlaying ?? this.walkPlaying,
    replay: replay != null ? replay() : this.replay,
    bulbs: bulbs != null ? bulbs() : this.bulbs,
    saveFailure: saveFailure != null ? saveFailure() : this.saveFailure,
    openFittingId: openFittingId != null ? openFittingId() : this.openFittingId,
    held: held != null ? held() : this.held,
    rejection: rejection != null ? rejection() : this.rejection,
    layout: layout != null ? layout() : this.layout,
    best: best ?? this.best,
    resumed: resumed ?? this.resumed,
  );

  @override
  List<Object?> get props => [
    room,
    switchStates,
    check,
    live,
    short,
    report,
    walk,
    walkPlaying,
    replay,
    bulbs,
    saveFailure,
    openFittingId,
    held,
    rejection,
    layout,
    best,
    resumed,
  ];
}

final class RoomLoadFailed extends RoomState {
  const RoomLoadFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
