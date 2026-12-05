import '../../../../core/content/level_assets.dart';
import '../models/room_model.dart';
import 'room_data_source.dart';

/// Rooms from the bundled level files, in play order.
class AssetRoomDataSource implements RoomDataSource {
  const AssetRoomDataSource(this._assets);

  final LevelAssets _assets;

  @override
  Future<List<RoomModel>> readAll() async => [
    for (final id in await _assets.ids()) await read(id),
  ];

  @override
  Future<RoomModel> read(String roomId) async =>
      RoomModel.fromJson(await _assets.read(roomId));
}
