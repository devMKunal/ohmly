import 'package:equatable/equatable.dart';

sealed class RoomEvent extends Equatable {
  const RoomEvent();

  @override
  List<Object?> get props => [];
}

/// Load the room and check it with every switch off.
final class RoomStarted extends RoomEvent {
  const RoomStarted(this.roomId);

  final String roomId;

  @override
  List<Object?> get props => [roomId];
}

/// The player tapped a switch in the room.
final class SwitchFlipped extends RoomEvent {
  const SwitchFlipped(this.switchId);

  final String switchId;

  @override
  List<Object?> get props => [switchId];
}

/// The player pressed Walk · Test.
final class TestPressed extends RoomEvent {
  const TestPressed();
}
