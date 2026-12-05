import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/failure.dart';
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
    this.report,
    this.bulbs,
    this.openFittingId,
    this.held,
    this.rejection,
    this.layout,
  });

  final Room room;
  final Map<String, int> switchStates;
  final SimResult check;

  /// The last Walk · Test, or null before the first one or after the
  /// wiring changed.
  final TestReport? report;

  /// Bulbs earned by [report].
  final Bulbs? bulbs;

  /// The fitting whose close-up is open, if any.
  final String? openFittingId;

  /// The first end of a wire being placed, if any.
  final TerminalRef? held;

  /// Why the last screw tap did nothing, for the shake.
  final PickRejection? rejection;

  /// The wires laid along the room's lanes, or null with no lane map.
  final RouteResult? layout;

  /// Nullable fields take a getter so they can be cleared.
  RoomReady copyWith({
    Room? room,
    Map<String, int>? switchStates,
    SimResult? check,
    TestReport? Function()? report,
    Bulbs? Function()? bulbs,
    String? Function()? openFittingId,
    TerminalRef? Function()? held,
    PickRejection? Function()? rejection,
    RouteResult? Function()? layout,
  }) => RoomReady(
    room: room ?? this.room,
    switchStates: switchStates ?? this.switchStates,
    check: check ?? this.check,
    report: report != null ? report() : this.report,
    bulbs: bulbs != null ? bulbs() : this.bulbs,
    openFittingId: openFittingId != null ? openFittingId() : this.openFittingId,
    held: held != null ? held() : this.held,
    rejection: rejection != null ? rejection() : this.rejection,
    layout: layout != null ? layout() : this.layout,
  );

  @override
  List<Object?> get props => [
    room,
    switchStates,
    check,
    report,
    bulbs,
    openFittingId,
    held,
    rejection,
    layout,
  ];
}

final class RoomLoadFailed extends RoomState {
  const RoomLoadFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
