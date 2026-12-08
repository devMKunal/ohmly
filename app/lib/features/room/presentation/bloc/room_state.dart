import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/case_replay.dart';
import '../../domain/entities/room.dart';
import '../../domain/entities/room_pass.dart';

/// What the last Hint press said, when it did not simply place a wire.
enum HintNotice {
  /// No token left today.
  noTokens,

  /// The wiring already passes: run Walk · Test.
  notNeeded,

  /// A placed wire cannot be part of a working room: take one back first.
  stuck,

  /// The search ran out of time on these wires: take one or two back.
  notFound,

  /// The search or the token store failed; nothing was spent.
  failed,
}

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
    this.pass,
    this.saveFailure,
    this.openFittingId,
    this.held,
    this.rejection,
    this.layout,
    this.best = const [],
    this.resumed = false,
    this.hintTokens,
    this.hintBusy = false,
    this.hintNotice,
    this.streakBonus = 0,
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

  /// The pass screen of the last Walk · Test, while it is open: shown once
  /// the walk ends. Null after a failed test, after the player closes it
  /// or when the wiring changes.
  final RoomPass? pass;

  /// The pass screen is on screen now: a pass, its bulbs, and no walk or
  /// replay still playing. It fills the whole screen, with no app bar.
  bool get showsPass =>
      pass != null && bulbs != null && !walkPlaying && replay == null;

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

  /// Hint tokens left, or null if they could not be read (Hint is off).
  final int? hintTokens;

  /// A Hint is being worked out.
  final bool hintBusy;

  /// Why the last Hint placed nothing, if it did not.
  final HintNotice? hintNotice;

  /// Bonus hint tokens the last passed test earned for the streak; 0 for
  /// none.
  final int streakBonus;

  /// Hint wires in the room: any one costs the "no hints" bulb.
  int get hintsUsed => room.wiring.locked.length;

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
    RoomPass? Function()? pass,
    Failure? Function()? saveFailure,
    String? Function()? openFittingId,
    TerminalRef? Function()? held,
    PickRejection? Function()? rejection,
    RouteResult? Function()? layout,
    List<Wire>? best,
    bool? resumed,
    int? Function()? hintTokens,
    bool? hintBusy,
    HintNotice? Function()? hintNotice,
    int? streakBonus,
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
    pass: pass != null ? pass() : this.pass,
    saveFailure: saveFailure != null ? saveFailure() : this.saveFailure,
    openFittingId: openFittingId != null ? openFittingId() : this.openFittingId,
    held: held != null ? held() : this.held,
    rejection: rejection != null ? rejection() : this.rejection,
    layout: layout != null ? layout() : this.layout,
    best: best ?? this.best,
    resumed: resumed ?? this.resumed,
    hintTokens: hintTokens != null ? hintTokens() : this.hintTokens,
    hintBusy: hintBusy ?? this.hintBusy,
    hintNotice: hintNotice != null ? hintNotice() : this.hintNotice,
    streakBonus: streakBonus ?? this.streakBonus,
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
    pass,
    saveFailure,
    openFittingId,
    held,
    rejection,
    layout,
    best,
    resumed,
    hintTokens,
    hintBusy,
    hintNotice,
    streakBonus,
  ];
}

final class RoomLoadFailed extends RoomState {
  const RoomLoadFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
