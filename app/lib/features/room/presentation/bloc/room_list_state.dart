import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../progress/domain/entities/level_progress.dart';
import '../../domain/entities/room.dart';

sealed class RoomListState extends Equatable {
  const RoomListState();

  @override
  List<Object?> get props => [];
}

final class RoomListLoading extends RoomListState {
  const RoomListLoading();
}

final class RoomListReady extends RoomListState {
  const RoomListReady(
    this.rooms, {
    this.progress = const {},
    this.locked = const {},
  });

  final List<Room> rooms;

  /// Saved best per room id; a room missing here has no bulbs yet.
  final Map<String, LevelProgress> progress;

  /// Rooms whose chapter is still locked.
  final Set<String> locked;

  @override
  List<Object?> get props => [rooms, progress, locked];
}

final class RoomListFailed extends RoomListState {
  const RoomListFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
