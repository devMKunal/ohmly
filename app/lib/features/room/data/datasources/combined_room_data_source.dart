import '../../../../core/error/exceptions.dart';
import '../models/room_model.dart';
import 'room_data_source.dart';

/// Several sources read as one, in order: the first source that has a room
/// serves it. Dev builds add the showcase rooms after the real levels.
class CombinedRoomDataSource implements RoomDataSource {
  const CombinedRoomDataSource(this._sources);

  final List<RoomDataSource> _sources;

  @override
  Future<List<RoomModel>> readAll() async => [
    for (final s in _sources) ...await s.readAll(),
  ];

  @override
  Future<RoomModel> read(String roomId) async {
    for (final s in _sources) {
      final ids = [for (final m in await s.readAll()) m.level.id];
      if (ids.contains(roomId)) return s.read(roomId);
    }
    throw ContentException('No room $roomId');
  }
}
