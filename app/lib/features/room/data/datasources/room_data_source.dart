import '../models/room_model.dart';

/// Reads raw room data: the bundled level files, plus showcase rooms in dev
/// builds. Throws [ContentException] when a room is missing.
abstract interface class RoomDataSource {
  /// Every room this source has, in play order.
  Future<List<RoomModel>> readAll();

  Future<RoomModel> read(String roomId);
}
