import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/features/room/presentation/widgets/scene_tap_areas.dart';

void main() {
  test('a small drawing grows to the minimum tap size round its centre', () {
    final hit = SceneTapAreas.resolve({
      'a': const Rect.fromLTWH(100, 100, 20, 20),
    }, minSize: 48);
    expect(
      hit['a'],
      Rect.fromCenter(center: const Offset(110, 110), width: 48, height: 48),
    );
  });

  test('a big drawing keeps its own size', () {
    const big = Rect.fromLTWH(0, 0, 80, 60);
    expect(SceneTapAreas.resolve({'a': big}, minSize: 48)['a'], big);
  });

  test('neighbours side by side split the gap half way', () {
    const a = Rect.fromLTWH(100, 100, 20, 20);
    const b = Rect.fromLTWH(140, 100, 20, 20);
    final hit = SceneTapAreas.resolve({'a': a, 'b': b}, minSize: 48);
    expect(hit['a']!.right, 130);
    expect(hit['b']!.left, 130);
    expect(hit['a']!.overlaps(hit['b']!), isFalse);
    expect(hit['a']!.contains(a.center), isTrue);
    expect(hit['b']!.contains(b.center), isTrue);
    expect(hit['a']!.height, 48);
  });

  test('neighbours one above the other split the gap half way', () {
    const top = Rect.fromLTWH(100, 100, 20, 20);
    const under = Rect.fromLTWH(100, 130, 20, 20);
    final hit = SceneTapAreas.resolve({'u': under, 't': top}, minSize: 48);
    expect(hit['t']!.bottom, 125);
    expect(hit['u']!.top, 125);
  });

  test('an area never shrinks inside its own drawing', () {
    const a = Rect.fromLTWH(100, 100, 20, 20);
    const touching = Rect.fromLTWH(118, 100, 20, 20);
    final hit = SceneTapAreas.resolve({'a': a, 'b': touching}, minSize: 48);
    expect(hit['a']!.right, greaterThanOrEqualTo(a.right));
    expect(hit['b']!.left, lessThanOrEqualTo(touching.left));
  });

  test('far apart things keep their full areas', () {
    final hit = SceneTapAreas.resolve({
      'a': const Rect.fromLTWH(0, 0, 10, 10),
      'b': const Rect.fromLTWH(200, 0, 10, 10),
    }, minSize: 48);
    expect(hit['a']!.width, 48);
    expect(hit['b']!.width, 48);
  });
}
