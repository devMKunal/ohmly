import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/town_art.dart';

/// The town and street art is generated from the same layout the widgets
/// use. If this fails, run `dart run tool/town_art.dart` in app/ and
/// commit the new files.
void main() {
  test('the committed town and street art is up to date', () {
    for (final MapEntry(:key, :value) in townArt().entries) {
      final file = File(key);
      expect(file.existsSync(), isTrue, reason: '$key is missing');
      expect(file.readAsStringSync(), value, reason: '$key is out of date');
    }
  });

  test('every generated file is listed in the pubspec assets', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final dir in {for (final k in townArt().keys) File(k).parent.path}) {
      expect(pubspec, contains('path: $dir/'));
    }
  });
}
