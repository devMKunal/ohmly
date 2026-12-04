import '../models/room_model.dart';

/// Reads raw room data. The demo source today; the bundled level JSON
/// source in week 4. Throws [ContentException] when a room is missing.
abstract interface class RoomDataSource {
  /// Every room this source has, in play order.
  Future<List<RoomModel>> readAll();

  Future<RoomModel> read(String roomId);
}
