import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/features/level_editor/data/models/level_file_model.dart';

String asset(String name) => File('assets/levels/$name').readAsStringSync();

void main() {
  test('writes the staircase level exactly as its hand-written file', () {
    final text = asset('c06_l04.json');
    final model = LevelFileModel.fromJson(
      jsonDecode(text) as Map<String, Object?>,
    );
    expect(model.encode(), text);
    expect(model.fileName, 'c06_l04.json');
  });

  test('every bundled level reads back to the same level', () {
    for (final f in Directory('assets/levels').listSync().whereType<File>()) {
      if (f.path.endsWith('index.json')) continue;
      final model = LevelFileModel.fromJson(
        jsonDecode(f.readAsStringSync()) as Map<String, Object?>,
      );
      final again = LevelFileModel.fromJson(
        jsonDecode(model.encode()) as Map<String, Object?>,
      );
      expect(again.encode(), model.encode(), reason: f.path);
    }
  });

  test('whole numbers have no .0, other numbers keep their digits', () {
    final model = LevelFileModel.fromJson(
      jsonDecode(asset('c06_l04.json')) as Map<String, Object?>,
    );
    final text = model.encode();
    expect(text, contains('["s1", "j1", 4, 0, -1]'));
    expect(text, contains('"size": [3.58, 4.7]'));
    expect(text, isNot(contains('.0,')));
  });

  test('a malformed level is a ContentException', () {
    expect(
      () => LevelFileModel.fromJson(const {'id': 'x'}),
      throwsA(isA<ContentException>()),
    );
  });
}
