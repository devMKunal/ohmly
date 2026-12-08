import 'dart:convert';
import 'dart:io';

import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:test/test.dart';

Map<String, Object?> chapter({
  Map<String, Object?>? level,
  Map<String, Object?>? wall,
}) => {
  'rules': {'switchOnPhase': 'fail'},
  'scenes': {
    'room': {
      'size': [4, 3.4],
      'db': [0.4, 2.24],
      'runY': 3,
      'switchY': 1.49,
      'ceiling': {'lamp_spot': 2},
      'wall': wall ?? {'switch_spot': 1.5},
    },
  },
  'levels': [
    level ??
        {
          'id': 'x',
          'title': 'T',
          'brief': 'B',
          'scene': 'room',
          'fittings': [
            {'id': 'db', 'kind': 'db', 'name': 'DB'},
            {
              'id': 's1',
              'kind': 'switch1',
              'name': 'S',
              'at': ['switch_spot'],
            },
            {
              'id': 'lamp1',
              'kind': 'lamp',
              'name': 'L',
              'at': ['lamp_spot'],
            },
          ],
          'control': {'lamp1': 's1'},
          'given': 'fault',
          'targetPar': 1,
        },
  ],
};

Map<String, Object?> levelWith(Map<String, Object?> changes) => {
  ...(chapter()['levels']! as List<Object?>).first! as Map<String, Object?>,
  ...changes,
};

void main() {
  test('reads a chapter blueprint', () {
    final b = ChapterBlueprint.fromJson(chapter());
    expect(b.safety, SafetyRule.fail);
    final kit = b.scenes['room']!;
    expect(kit.scene, isA<SceneRef>());
    expect(kit.db, const LanePoint(0.4, 2.24));
    expect(kit.wall, {'switch_spot': 1.5});
    final r = b.levels.single;
    expect(r.given, GivenPlan.fault);
    expect(r.targetPar, 1);
    expect(r.control['lamp1'], isA<FollowsSwitch>());
    expect(r.fittings[1].kind, FittingKinds.switch1);
  });

  test('chapter 2 blueprint reads', () {
    final b = ChapterBlueprint.fromJson(
      jsonDecode(File('blueprints/c02.json').readAsStringSync())
          as Map<String, Object?>,
    );
    expect(b.levels, hasLength(8));
  });

  group('rejects', () {
    void rejects(Map<String, Object?> json, String why) => expect(
      () => ChapterBlueprint.fromJson(json),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains(why),
        ),
      ),
    );

    test('a switch on a ceiling spot', () {
      rejects(
        chapter(
          level: levelWith({
            'fittings': [
              {'id': 'db', 'kind': 'db', 'name': 'DB'},
              {
                'id': 's1',
                'kind': 'switch1',
                'name': 'S',
                'at': ['lamp_spot'],
              },
              {
                'id': 'lamp1',
                'kind': 'lamp',
                'name': 'L',
                'at': ['lamp_spot'],
              },
            ],
          }),
        ),
        'cannot sit on',
      );
    });

    test('a load with no control', () {
      rejects(
        chapter(level: levelWith({'control': <String, Object?>{}})),
        'say what lamp1',
      );
    });

    test('control following a switch that is not there', () {
      rejects(
        chapter(
          level: levelWith({
            'control': {'lamp1': 's9'},
          }),
        ),
        'follows s9',
      );
    });

    test('an unknown scene', () {
      rejects(chapter(level: levelWith({'scene': 'attic'})), 'unknown scene');
    });

    test('a spot named on both the wall and the ceiling', () {
      rejects(chapter(wall: {'lamp_spot': 1}), 'names spots twice');
    });

    test('an unknown fitting kind', () {
      rejects(
        chapter(
          level: levelWith({
            'fittings': [
              {'id': 'db', 'kind': 'toaster', 'name': 'DB'},
            ],
          }),
        ),
        'Recipe x',
      );
    });
  });
}
