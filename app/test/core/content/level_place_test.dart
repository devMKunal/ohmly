import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/content/level_place.dart';

void main() {
  test('reads chapter and level from a level id', () {
    final place = LevelPlace.of('c06_l04')!;
    expect(place.chapter, 6);
    expect(place.number, 4);
    expect(place.label, '6-4');
    expect(place, const LevelPlace(6, 4));
  });

  test('ids off the pattern have no place', () {
    expect(LevelPlace.of('demo_one_lamp'), isNull);
    expect(LevelPlace.of('c6_l4'), isNull);
    expect(LevelPlace.of('c06_l04.json'), isNull);
  });
}
