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
  });

  final Room room;
  final Map<String, int> switchStates;
  final SimResult check;

  /// The last Walk · Test, or null before the first one.
  final TestReport? report;

  /// Bulbs earned by [report], or null before the first test.
  final Bulbs? bulbs;

  RoomReady copyWith({
    Map<String, int>? switchStates,
    SimResult? check,
    TestReport? report,
    Bulbs? bulbs,
  }) => RoomReady(
    room: room,
    switchStates: switchStates ?? this.switchStates,
    check: check ?? this.check,
    report: report ?? this.report,
    bulbs: bulbs ?? this.bulbs,
  );

  @override
  List<Object?> get props => [room, switchStates, check, report, bulbs];
}

final class RoomLoadFailed extends RoomState {
  const RoomLoadFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
