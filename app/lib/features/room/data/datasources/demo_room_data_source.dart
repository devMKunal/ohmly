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
      'par': 3,
      'lanes': _roomLanes,
      'scenarios': [
        _case({'s1': 0}, {'lamp1': 'off'}),
        _case({'s1': 1}, {'lamp1': 'on'}),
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
      'par': 4,
      'lanes': _roomLanes,
      'scenarios': [
        _case({'s1': 0}, {'lamp1': 'off', 'lamp2': 'off'}),
        _case({'s1': 1}, {'lamp1': 'dim', 'lamp2': 'dim'}),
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
      'par': 5,
      'lanes': _roomLanes,
      'scenarios': [
        _case({'s1': 0}, {'lamp1': 'off', 'lamp2': 'off'}),
        _case({'s1': 1}, {'lamp1': 'bright', 'lamp2': 'bright'}),
      ],
    },
    {
      'id': 'demo_switch_on_neutral',
      'title': 'Faulty: switch on the neutral',
      'fittings': [_db, _sp('s1'), _lamp('lamp1')],
      'given': [
        ['db.P', 'lamp1.L'],
        ['lamp1.N', 's1.A'],
        ['s1.B', 'db.N'],
      ],
      'par': 3,
      'lanes': _roomLanes,
      'rules': {'switchOnPhase': 'fail'},
      'scenarios': [
        _case({'s1': 0}, {'lamp1': 'off'}),
        _case({'s1': 1}, {'lamp1': 'on'}),
      ],
    },
    {
      'id': 'demo_short',
      'title': 'Faulty: switch across the supply',
      'fittings': [_db, _sp('s1'), _lamp('lamp1')],
      'given': [
        ['db.P', 'lamp1.L'],
        ['lamp1.N', 'db.N'],
        ['db.P', 's1.A'],
        ['s1.B', 'db.N'],
      ],
      'par': 3,
      'lanes': _roomLanes,
      'scenarios': [
        _case({'s1': 0}, {'lamp1': 'on'}),
        _case({'s1': 1}, {'lamp1': 'on'}),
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
      'par': 5,
      'lanes': _stairLanes,
      'toggles': [
        {
          'load': 'lamp1',
          'switches': ['s1', 's2'],
        },
      ],
    },
    {
      'id': 'demo_staircase_crossed',
      'title': 'Staircase: travellers crossed',
      'fittings': [_db, _twoWay('s1'), _twoWay('s2'), _lamp('lamp1')],
      'given': [
        ['db.P', 's1.C'],
        ['s1.L1', 's2.L2'],
        ['s1.L2', 's2.L1'],
        ['s2.C', 'lamp1.L'],
        ['lamp1.N', 'db.N'],
      ],
      'par': 5,
      'lanes': _stairLanes,
      'toggles': [
        {
          'load': 'lamp1',
          'switches': ['s1', 's2'],
        },
      ],
    },
    {
      'id': 'wire_one_lamp',
      'title': 'Wire it: one lamp, one switch',
      'fittings': [_db, _sp('s1'), _lamp('lamp1')],
      'given': <List<String>>[],
      'par': 3,
      'lanes': _roomLanes,
      'scenarios': [
        _case({'s1': 0}, {'lamp1': 'off'}),
        _case({'s1': 1}, {'lamp1': 'on'}),
      ],
      'rules': {'switchOnPhase': 'fail'},
    },
    {
      'id': 'wire_staircase',
      'title': 'Wire it: staircase',
      'fittings': [_db, _twoWay('s1'), _twoWay('s2'), _lamp('lamp1')],
      'given': <List<String>>[],
      'par': 5,
      'lanes': _stairLanes,
      'toggles': [
        {
          'load': 'lamp1',
          'switches': ['s1', 's2'],
        },
      ],
      'rules': {'switchOnPhase': 'fail'},
    },
  ];

  /// One storey, 3 m by 2.8 m: DB and switch on the wall, lamps on the
  /// ceiling, a main lane above them and a neutral lane round the outside.
  static const _roomLanes = {
    'nodes': {
      'db': [0.4, 1.6],
      's1': [1.0, 1.25],
      'l1': [1.8, 2.6],
      'l2': [2.5, 2.6],
      'dbTop': [0.4, 2.6],
      's1Top': [1.0, 2.6],
      'nDb': [0.2, 1.6],
      'nTop': [0.2, 2.75],
      'nL1': [1.8, 2.75],
      'nL2': [2.5, 2.75],
    },
    'edges': [
      ['db', 'dbTop', 4, 1, 0],
      ['s1', 's1Top', 4, 1, 0],
      ['dbTop', 's1Top', 4, 0, -1],
      ['s1Top', 'l1', 4, 0, -1],
      ['l1', 'l2', 4, 0, -1],
      ['db', 'nDb', 2, 0, 1],
      ['nDb', 'nTop', 2, 1, 0],
      ['nTop', 'nL1', 2, 0, -1],
      ['nL1', 'nL2', 2, 0, -1],
      ['nL1', 'l1', 2, 1, 0],
      ['nL2', 'l2', 2, 1, 0],
    ],
    'ports': {
      'ground_wall_left': 'db',
      'wall_s1': 's1',
      'ceiling_lamp1': 'l1',
      'ceiling_lamp2': 'l2',
    },
  };

  /// Two storeys: DB and S1 downstairs, S2 upstairs, lamp on the top
  /// ceiling, a main riser and a neutral riser (design canvas, level 6-4).
  static const _stairLanes = {
    'nodes': {
      's1': [0.3, 1.25],
      'db': [0.3, 1.6],
      's2': [0.3, 4.25],
      'top': [0.3, 5.6],
      'lamp': [2.6, 5.6],
      'nDb': [0.1, 1.6],
      'nTop': [0.1, 5.8],
      'nLamp': [2.6, 5.8],
    },
    'edges': [
      ['s1', 'db', 4, 1, 0],
      ['db', 's2', 4, 1, 0],
      ['s2', 'top', 4, 1, 0],
      ['top', 'lamp', 4, 0, -1],
      ['db', 'nDb', 2, 0, 1],
      ['nDb', 'nTop', 2, 1, 0],
      ['nTop', 'nLamp', 2, 0, -1],
      ['nLamp', 'lamp', 2, 1, 0],
    ],
    'ports': {
      'wall_s1': 's1',
      'ground_wall_left': 'db',
      'wall_s2': 's2',
      'ceiling_lamp1': 'lamp',
    },
  };

  static Map<String, Object> _case(
    Map<String, int> switches,
    Map<String, String> expect,
  ) => {'switches': switches, 'expect': expect};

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
