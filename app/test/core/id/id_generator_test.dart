import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/id/id_generator.dart';

void main() {
  final v4 = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  test('makes well-formed version 4 UUIDs', () {
    final ids = UuidV4Generator(Random(7));
    for (var i = 0; i < 50; i++) {
      expect(ids.newId(), matches(v4));
    }
  });

  test('ids differ', () {
    final ids = UuidV4Generator();
    expect(ids.newId(), isNot(ids.newId()));
  });
}
