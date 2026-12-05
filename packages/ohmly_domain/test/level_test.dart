import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

void main() {
  final json = <String, Object?>{
    'id': 'l1',
    'fittings': [
      {'id': 'db', 'kind': 'db', 'at': 'wall'},
      {'id': 's1', 'kind': 'switch2', 'at': 'wall_s1'},
      {'id': 'lamp1', 'kind': 'lamp', 'at': 'ceiling'},
    ],
    'given': [
      ['db.P', 's1.C'],
    ],
    'par': 2,
    'rules': {'switchOnPhase': 'fail'},
    'scenarios': [
      {
        'switches': {'s1': 1},
        'expect': {'lamp1': 'on'},
      },
    ],
    'toggles': [
      {
        'load': 'lamp1',
        'switches': ['s1'],
      },
    ],
    'lanes': {
      'nodes': {
        'a': [0, 1],
        'b': [1, 1.5],
      },
      'edges': [
        ['a', 'b', 3, 0, -1],
      ],
      'ports': {'wall': 'a'},
    },
    'scene': {
      'art': 'stairwell_a2',
      'size': [3.58, 4.7],
    },
  };

  test('reads every field', () {
    final l = Level.fromJson(json);
    expect(l.title, 'l1');
    expect(l.fittings.map((f) => f.kind), [
      FittingKinds.db,
      FittingKinds.switch2,
      FittingKinds.lamp,
    ]);
    expect(l.given.given, {Wire.parse('db.P', 's1.C')});
    expect(l.par, 2);
    expect(l.safety, SafetyRule.fail);
    expect(l.scenarios.single.expect, {'lamp1': ExpectedLoad.on});
    expect(l.toggles.single.switches, ['s1']);
    expect(l.lanes!.edges.single.tracks, 3);
    expect(l.lanes!.nodes['b'], const LanePoint(1, 1.5));
    expect(
      l.scene,
      const SceneRef(art: 'stairwell_a2', width: 3.58, height: 4.7),
    );
    expect(l.scene!.contains(const LanePoint(1, 1.5)), isTrue);
    expect(l.scene!.contains(const LanePoint(4, 1)), isFalse);
  });

  test('scene is optional', () {
    expect(Level.fromJson({...json}..remove('scene')).scene, isNull);
  });

  test('bad input is a FormatException naming the level', () {
    for (final bad in <Map<String, Object?>>[
      {...json, 'fittings': 'nope'},
      {
        ...json,
        'fittings': [
          {'id': 'x', 'kind': 'toaster', 'at': 'a'},
        ],
      },
      {
        ...json,
        'given': [
          ['db.P', 'db.P'],
        ],
      },
      {...json, 'lanes': 3},
      {...json, 'scene': 'x'},
      {
        ...json,
        'scene': {
          'art': 'a',
          'size': [0, 2],
        },
      },
    ]) {
      expect(
        () => Level.fromJson(bad),
        throwsA(
          isA<FormatException>().having((e) => e.message, 'm', contains('l1')),
        ),
      );
    }
    expect(() => Level.fromJson(const {}), throwsFormatException);
  });
}
