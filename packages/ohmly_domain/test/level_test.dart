import 'dart:convert';
import 'dart:io';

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
    'walk': {
      'kind': 'stairs',
      'steps': ['s1'],
      'path': [
        [0.3, 0.2],
        [1, 0.2, 's1'],
        [0.5, 0.2],
      ],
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
    expect(l.walk!.kind, WalkKind.stairs);
    expect(l.walk!.steps, ['s1']);
    expect(l.walk!.path[1], const WalkPoint(LanePoint(1, 0.2), flip: 's1'));
  });

  test('walk is optional', () {
    expect(Level.fromJson({...json}..remove('walk')).walk, isNull);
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
      {...json, 'walk': 'x'},
      // Steps that do not match the path's stops.
      {
        ...json,
        'walk': {
          'kind': 'stairs',
          'steps': ['s1', 's1'],
          'path': [
            [0, 0],
            [1, 0, 's1'],
          ],
        },
      },
      // Flipping a lamp.
      {
        ...json,
        'walk': {
          'kind': 'stairs',
          'steps': ['lamp1'],
          'path': [
            [0, 0],
            [1, 0, 'lamp1'],
          ],
        },
      },
      {
        ...json,
        'walk': {
          'kind': 'lift',
          'steps': <String>[],
          'path': [
            [0, 0],
          ],
        },
      },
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

  group('toJson', () {
    test('reads back to the same file for every bundled level', () {
      final dir = Directory('../../app/assets/levels');
      for (final file in dir.listSync().whereType<File>()) {
        if (file.path.endsWith('index.json')) continue;
        final level = Level.fromJson(
          jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
        );
        final written = level.toJson();
        expect(Level.fromJson(written).toJson(), written, reason: file.path);
      }
    });

    test('writes what the file said', () {
      final written = Level.fromJson(json).toJson();
      expect(written['given'], [
        ['db.P', 's1.C'],
      ]);
      expect(written['rules'], {'switchOnPhase': 'fail'});
      expect((written['lanes']! as Map)['edges'], [
        ['a', 'b', 3, 0.0, -1.0],
      ]);
      expect(written['title'], 'l1');
    });

    test('keeps the stored solution, in order', () {
      final level = Level(
        id: 'x',
        title: 'x',
        fittings: const [],
        given: Wiring.empty,
        par: 2,
        solution: [Wire.parse('s1.B', 'lamp1.L'), Wire.parse('db.P', 's1.A')],
      );
      final written = level.toJson();
      expect(written['solution'], [
        ['lamp1.L', 's1.B'],
        ['db.P', 's1.A'],
      ]);
      expect(Level.fromJson(written).solution, level.solution);
    });

    test('keeps fitting names; a fitting without one shows its id', () {
      final level = Level.fromJson({
        'id': 'x',
        'fittings': [
          {'id': 'db', 'kind': 'db', 'at': 'a'},
          {'id': 'lamp1', 'kind': 'lamp', 'at': 'b', 'name': 'Porch lamp'},
        ],
      });
      expect(level.fittings.map((f) => f.label), ['db', 'Porch lamp']);
      final written = level.toJson()['fittings']! as List<Object?>;
      expect(written.first, {'id': 'db', 'kind': 'db', 'at': 'a'});
      expect((written.last! as Map)['name'], 'Porch lamp');
      expect(Level.fromJson(level.toJson()).fittings.last.name, 'Porch lamp');
    });

    test('keeps the brief, right after the title', () {
      final level = Level(
        id: 'x',
        title: 'X',
        brief: 'Light both lamps fully.',
        fittings: const [],
        given: Wiring.empty,
      );
      final written = level.toJson();
      expect(written.keys.take(3), ['id', 'title', 'brief']);
      expect(Level.fromJson(written).brief, 'Light both lamps fully.');
      expect(level.copyWith(par: 1).brief, level.brief);
    });

    test('leaves out what a level does not have', () {
      final written = Level(
        id: 'bare',
        title: 'Bare',
        fittings: const [],
        given: Wiring.empty,
      ).toJson();
      expect(written.keys, [
        'id',
        'title',
        'fittings',
        'given',
        'par',
        'rules',
      ]);
    });
  });

  test('copyWith keeps or drops the scene and walk', () {
    final level = Level.fromJson(json);
    expect(level.copyWith(par: 9).par, 9);
    expect(level.copyWith(title: 'T').scene, level.scene);
    expect(level.copyWith(clearScene: true).scene, isNull);
    expect(level.copyWith(clearWalk: true).walk, isNull);
  });
}
