import '../../../../core/error/result.dart';
import '../entities/room.dart';

/// Where rooms come from. The asset-backed level repository replaces the
/// demo in week 4. Never throws: failures come back as [Err].
abstract interface class RoomRepository {
  Future<Result<Room>> load(String roomId);
}
