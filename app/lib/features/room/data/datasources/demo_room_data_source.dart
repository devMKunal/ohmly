import '../models/room_model.dart';
import 'room_data_source.dart';

/// One hard-coded room (Practical A: one lamp, one SP switch, pre-wired)
/// so the app runs end to end before level JSON loading exists. Written
/// in the level-file shape so the JSON source can replace it as is.
class DemoRoomDataSource implements RoomDataSource {
  const DemoRoomDataSource();

  @override
  Future<RoomModel> read(String roomId) async => RoomModel.fromJson({
    'id': roomId,
    'fittings': [
      {'id': 'db', 'kind': 'db', 'at': 'ground_wall_left'},
      {'id': 's1', 'kind': 'switch1', 'at': 'ground_wall_door'},
      {'id': 'lamp1', 'kind': 'lamp', 'at': 'ceiling_centre'},
    ],
    'given': [
      ['db.P', 's1.A'],
      ['s1.B', 'lamp1.L'],
      ['lamp1.N', 'db.N'],
    ],
  });
}
