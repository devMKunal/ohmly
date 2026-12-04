import '../../../../core/error/exceptions.dart';
import '../models/room_model.dart';
import 'room_data_source.dart';

/// Hand-written rooms, in the level-file shape, that show off each thing
/// the engine can do until real levels load from JSON (week 4).
class DemoRoomDataSource implements RoomDataSource {
  const DemoRoomDataSource();

  static final _rooms = [
    {
      'id': 'demo_one_lamp',
      'title': 'One lamp, one switch',
      'fittings': [_db, _sp('s1'), _lamp('lamp1')],
      'given': [
        ['db.P', 's1.A'],
        ['s1.B', 'lamp1.L'],
        ['lamp1.N', 'db.N'],
      ],
    },
    {
      'id': 'demo_series',
      'title': 'Two lamps in series (dim)',
      'fittings': [_db, _sp('s1'), _lamp('lamp1'), _lamp('lamp2')],
      'given': [
        ['db.P', 's1.A'],
        ['s1.B', 'lamp1.L'],
        ['lamp1.N', 'lamp2.L'],
        ['lamp2.N', 'db.N'],
      ],
    },
    {
      'id': 'demo_parallel',
      'title': 'Two lamps in parallel (bright)',
      'fittings': [_db, _sp('s1'), _lamp('lamp1'), _lamp('lamp2')],
      'given': [
        ['db.P', 's1.A'],
        ['s1.B', 'lamp1.L'],
        ['s1.B', 'lamp2.L'],
        ['lamp1.N', 'db.N'],
        ['lamp2.N', 'db.N'],
      ],
    },
    {
      'id': 'demo_switch_on_neutral',
      'title': 'Switch on the neutral (unsafe)',
      'fittings': [_db, _sp('s1'), _lamp('lamp1')],
      'given': [
        ['db.P', 'lamp1.L'],
        ['lamp1.N', 's1.A'],
        ['s1.B', 'db.N'],
      ],
    },
    {
      'id': 'demo_short',
      'title': 'Switch across the supply (MCB trips)',
      'fittings': [_db, _sp('s1'), _lamp('lamp1')],
      'given': [
        ['db.P', 'lamp1.L'],
        ['lamp1.N', 'db.N'],
        ['db.P', 's1.A'],
        ['s1.B', 'db.N'],
      ],
    },
    {
      'id': 'demo_staircase',
      'title': 'Staircase: two 2-way switches',
      'fittings': [_db, _twoWay('s1'), _twoWay('s2'), _lamp('lamp1')],
      'given': [
        ['db.P', 's1.C'],
        ['s1.L1', 's2.L1'],
        ['s1.L2', 's2.L2'],
        ['s2.C', 'lamp1.L'],
        ['lamp1.N', 'db.N'],
      ],
    },
  ];

  static const _db = {'id': 'db', 'kind': 'db', 'at': 'ground_wall_left'};
  static Map<String, String> _sp(String id) => {
    'id': id,
    'kind': 'switch1',
    'at': 'wall_$id',
  };
  static Map<String, String> _twoWay(String id) => {
    'id': id,
    'kind': 'switch2',
    'at': 'wall_$id',
  };
  static Map<String, String> _lamp(String id) => {
    'id': id,
    'kind': 'lamp',
    'at': 'ceiling_$id',
  };

  @override
  Future<List<RoomModel>> readAll() async => [
    for (final r in _rooms) RoomModel.fromJson(r),
  ];

  @override
  Future<RoomModel> read(String roomId) async {
    final json = _rooms.where((r) => r['id'] == roomId).firstOrNull;
    if (json == null) throw ContentException('No demo room $roomId');
    return RoomModel.fromJson(json);
  }
}
