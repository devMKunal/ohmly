import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/features/room/data/models/room_model.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

Map<String, Object?> _json({Map<String, Object?> extra = const {}}) => {
  'id': 'r1',
  'fittings': [
    {'id': 'db', 'kind': 'db', 'at': 'wall'},
    {'id': 's1', 'kind': 'switch1', 'at': 'wall'},
    {'id': 'lamp1', 'kind': 'lamp', 'at': 'ceiling'},
  ],
  'given': [
    ['db.P', 's1.A'],
  ],
  ...extra,
};

void main() {
  test('reads scenarios, rules and par into the entity', () {
    final room = RoomModel.fromJson(
      _json(
        extra: {
          'title': 'Room one',
          'par': 2,
          'rules': {'switchOnPhase': 'fail'},
          'scenarios': [
            {
              'switches': {'s1': 1},
              'expect': {'lamp1': 'bright'},
            },
          ],
        },
      ),
    ).toEntity();

    expect(room.title, 'Room one');
    expect(room.par, 2);
    expect(room.safety, SafetyRule.fail);
    expect(room.scenarios.single.switches, {'s1': 1});
    expect(room.scenarios.single.expect, {'lamp1': ExpectedLoad.bright});
  });

  test('reads toggles into ToggleCheck', () {
    final room = RoomModel.fromJson(
      _json(
        extra: {
          'toggles': [
            {
              'load': 'lamp1',
              'switches': ['s1'],
            },
          ],
        },
      ),
    ).toEntity();
    expect(room.toggles.single.load, 'lamp1');
    expect(room.toggles.single.switches, ['s1']);
  });

  test('reads a lane map; a bad one is a ContentException', () {
    final lanes = {
      'nodes': {
        'p': [0, 0],
        'q': [1, 0.5],
      },
      'edges': [
        ['p', 'q', 2, 0, 1],
      ],
      'ports': {'wall': 'p'},
    };
    final room = RoomModel.fromJson(_json(extra: {'lanes': lanes})).toEntity();
    expect(room.lanes!.nodes['q'], const LanePoint(1, 0.5));
    expect(room.lanes!.edges.single.tracks, 2);
    expect(room.lanes!.ports, {'wall': 'p'});

    expect(
      () => RoomModel.fromJson(
        _json(
          extra: {
            'lanes': {
              ...lanes,
              'ports': {'wall': 'nowhere'},
            },
          },
        ),
      ),
      throwsA(isA<ContentException>()),
    );
  });

  test('defaults: title is the id, no scenarios, warn, par 0', () {
    final room = RoomModel.fromJson(_json()).toEntity();
    expect(room.title, 'r1');
    expect(room.scenarios, isEmpty);
    expect(room.toggles, isEmpty);
    expect(room.safety, SafetyRule.warn);
    expect(room.par, 0);
    expect(room.lanes, isNull);
    expect(room.scene, isNull);
  });

  test('reads the scene art and size', () {
    final room = RoomModel.fromJson(
      _json(
        extra: {
          'scene': {
            'art': 'stairwell_a2',
            'size': [3.58, 4.7],
          },
        },
      ),
    ).toEntity();
    expect(
      room.scene,
      const SceneRef(art: 'stairwell_a2', width: 3.58, height: 4.7),
    );
  });

  test('a missing field is a ContentException', () {
    expect(
      () => RoomModel.fromJson(const {'id': 'r1'}),
      throwsA(isA<ContentException>()),
    );
  });

  test('an unknown expected state is a ContentException', () {
    expect(
      () => RoomModel.fromJson(
        _json(
          extra: {
            'scenarios': [
              {
                'switches': {'s1': 1},
                'expect': {'lamp1': 'sparkly'},
              },
            ],
          },
        ),
      ),
      throwsA(isA<ContentException>()),
    );
  });

  test('reads the walk; a walk that flips a lamp is a ContentException', () {
    final room = RoomModel.fromJson(
      _json(
        extra: {
          'walk': {
            'kind': 'corridor',
            'steps': ['s1'],
            'path': [
              [0, 0],
              [1, 0, 's1'],
            ],
          },
        },
      ),
    ).toEntity();
    expect(room.walk!.kind, WalkKind.corridor);
    expect(room.walk!.steps, ['s1']);
    expect(room.copyWith(wiring: Wiring()).walk, room.walk);
    expect(RoomModel.fromJson(_json()).toEntity().walk, isNull);

    expect(
      () => RoomModel.fromJson(
        _json(
          extra: {
            'walk': {
              'kind': 'corridor',
              'steps': ['lamp1'],
              'path': [
                [0, 0],
                [1, 0, 'lamp1'],
              ],
            },
          },
        ),
      ),
      throwsA(isA<ContentException>()),
    );
  });
}
