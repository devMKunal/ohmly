import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/features/town/presentation/art/town_layout.dart';

void main() {
  test('chapters paint back to front: 9 first, 1 last', () {
    expect(TownLayout.paintOrder.first, 9);
    expect(TownLayout.paintOrder.last, 1);
    expect(TownLayout.paintOrder.toSet(), TownLayout.chapters.toSet());
  });

  test('a tap on a plot finds its chapter', () {
    for (final c in TownLayout.chapters) {
      expect(TownLayout.chapterAt(TownLayout.plotCentre(c)), c);
    }
    expect(TownLayout.chapterAt(const ArtPoint(5, 5)), isNull);
  });

  test('a tap on a tall roof finds the plot it stands on', () {
    // The town hall tower rises well above its plot's ground diamond, in
    // front of the sky over chapter 9's neighbours.
    final (i, j) = TownLayout.plotOrigin(9);
    final tower = TownLayout.buildings(9).last;
    final top = TownLayout.iso(
      i + tower.u + tower.w / 2,
      j + tower.v + tower.d / 2,
      tower.height,
    );
    expect(TownLayout.chapterAt(top), 9);
  });

  test('the island fits the art, and so does every label', () {
    for (final c in TownLayout.chapters) {
      final p = TownLayout.labelAnchor(c);
      expect(p.x, inInclusiveRange(0, TownLayout.width), reason: 'ch $c');
      expect(p.y, inInclusiveRange(0, TownLayout.height), reason: 'ch $c');
    }
    const t = TownLayout.islandTiles;
    final bottom = TownLayout.iso(t, t).y + TownLayout.islandDepth;
    expect(bottom, lessThanOrEqualTo(TownLayout.height));
  });

  test('every overhead span runs along a road past some plots', () {
    expect(TownLayout.spans, isNotEmpty);
    for (final s in TownLayout.spans) {
      expect(s.chapters, isNotEmpty);
    }
  });

  test('street homes sit on alternate sides of the road', () {
    for (var k = 0; k < 8; k++) {
      final home = StreetLayout.homeOrigin(k);
      final node = StreetLayout.node(k);
      expect(home.x < node.x, k.isEven, reason: 'home $k');
      expect(home.x, greaterThanOrEqualTo(0));
      expect(
        home.x + StreetLayout.homeArtWidth * StreetLayout.homeScale,
        lessThanOrEqualTo(StreetLayout.width),
      );
    }
  });

  test('a tall phone scales the street to its width and adds sky', () {
    final fit = StreetLayout.fit(448, 998);
    expect(fit.scale, closeTo(448 / StreetLayout.width, 1e-9));
    expect(fit.height * fit.scale, closeTo(998, 1e-9));
    expect(fit.height, greaterThan(StreetLayout.height));
  });

  test('a wide screen scales the street to its height', () {
    final fit = StreetLayout.fit(800, 1000);
    expect(fit.height, StreetLayout.height);
    expect(fit.scale, closeTo(1000 / StreetLayout.height, 1e-9));
  });
}
