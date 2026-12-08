import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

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

/// The player opened a fitting's close-up.
final class FittingOpened extends RoomEvent {
  const FittingOpened(this.fittingId);

  final String fittingId;

  @override
  List<Object?> get props => [fittingId];
}

/// The player closed the close-up. A held wire end stays held, so the
/// other end can be landed in another fitting.
final class FittingClosed extends RoomEvent {
  const FittingClosed();
}

/// The player tapped a screw in the close-up.
final class ScrewPicked extends RoomEvent {
  const ScrewPicked(this.screw);

  final TerminalRef screw;

  @override
  List<Object?> get props => [screw];
}

/// The player pressed Undo.
final class UndoPressed extends RoomEvent {
  const UndoPressed();
}

/// The player pressed Hint: spend a token and place one correct wire.
final class HintPressed extends RoomEvent {
  const HintPressed();
}

/// The player pressed Start over: remove every placed wire except locked
/// hint wires.
final class StartOverPressed extends RoomEvent {
  const StartOverPressed();
}

/// The player pressed My best: load the wiring of their best pass.
final class MyBestPressed extends RoomEvent {
  const MyBestPressed();
}

/// The player pressed Walk · Test.
final class TestPressed extends RoomEvent {
  const TestPressed();
}

/// The walk animation ended, or the player skipped it.
final class WalkFinished extends RoomEvent {
  const WalkFinished();
}

/// The player tapped a failed row to watch it again slowly.
final class ReplayRequested extends RoomEvent {
  const ReplayRequested(this.index);

  /// The row: a walk step, or a case on levels without a walk.
  final int index;

  @override
  List<Object?> get props => [index];
}

/// The player closed the slow replay.
final class ReplayClosed extends RoomEvent {
  const ReplayClosed();
}

/// The player left the pass screen to keep wiring the room.
final class PassClosed extends RoomEvent {
  const PassClosed();
}
