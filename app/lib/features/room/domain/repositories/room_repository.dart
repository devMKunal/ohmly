import '../../../../core/error/result.dart';
import '../entities/room.dart';

/// Where rooms come from. The asset-backed level repository replaces the
/// demo in week 4. Never throws: failures come back as [Err].
abstract interface class RoomRepository {
  /// Every playable room, in order (the All levels list).
  Future<Result<List<Room>>> loadAll();

  Future<Result<Room>> load(String roomId);
}
