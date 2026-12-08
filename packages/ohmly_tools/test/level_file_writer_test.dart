import 'dart:io';

import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:test/test.dart';

import 'helpers/levels.dart';

void main() {
  const writer = LevelFileWriter();

  test('writes the hand-written files back byte for byte', () {
    for (final name in ['c01_l05.json', 'c06_l04.json', 'c08_l01.json']) {
      final text = File('${levelsDir.path}/$name').readAsStringSync();
      expect(writer.write(readLevel(name)), text, reason: name);
    }
  });

  test('whole numbers lose their .0, short lists stay on one line', () {
    final text = writer.write(readLevel('c01_l05.json'));
    expect(text, contains('"dbTop": [0.4, 3]'));
    expect(text, contains('["db.P", "lamp1.L"]'));
    expect(text, endsWith('}\n'));
  });
}
