import 'dart:math' as math;

/// Where everything sits in the town art (design canvas "Town"): an
/// isometric island of 3 × 3 plots, one per chapter, with the village at
/// the front, the market town in the middle and the city at the back.
///
/// Pure Dart (no Flutter), because two sides share it: `tool/town_art.dart`
/// writes the static SVG art from it, and the town widgets place chips,
/// glows, fog and tap areas on top of that art from the same numbers.
/// All values are design units of a [width] × [height] canvas.
abstract final class TownLayout {
  static const width = 390.0;
  static const height = 450.0;

  /// Half a tile's width and height on screen (2:1 isometric).
  static const halfTileW = 14.0;
  static const halfTileH = 7.0;

  /// Screen point of tile corner (0, 0) at ground level.
  static const originX = 195.0;
  static const originY = 200.0;

  /// Each plot is this many tiles square, with a road between plots and a
  /// verge round the island.
  static const plotTiles = 4.0;
  static const roadTiles = 1.0;
  static const verge = 0.8;
  static const islandTiles = verge * 2 + plotTiles * 3 + roadTiles * 2;

  /// Height of the island's cut edge.
  static const islandDepth = 14.0;

  /// Screen point of tile position ([i], [j]) raised [z] units.
  static ArtPoint iso(double i, double j, [double z = 0]) => ArtPoint(
    originX + (i - j) * halfTileW,
    originY + (i + j) * halfTileH - z,
  );

  /// The plot (column a, row b) of each chapter: chapter 1 at the front,
  /// chapter 9 at the back.
  static const _plots = {
    1: (2, 2),
    2: (2, 1),
    3: (1, 2),
    4: (2, 0),
    5: (1, 1),
    6: (0, 2),
    7: (1, 0),
    8: (0, 1),
    9: (0, 0),
  };

  static const chapters = [1, 2, 3, 4, 5, 6, 7, 8, 9];

  /// Chapters back to front: the order to paint their plots in.
  static final paintOrder = [...chapters]
    ..sort((x, y) => _depth(x).compareTo(_depth(y)));

  static int _depth(int chapter) {
    final (a, b) = _plots[chapter]!;
    return a + b;
  }

  /// First tile of plot column or row [k].
  static double plotStart(int k) => verge + k * (plotTiles + roadTiles);

  /// Tile corner (i, j) where [chapter]'s plot starts.
  static (double, double) plotOrigin(int chapter) {
    final (a, b) = _plots[chapter]!;
    return (plotStart(a), plotStart(b));
  }

  /// Buildings on [chapter]'s plot, in plot tiles, back to front.
  static List<TownBuilding> buildings(int chapter) =>
      [..._buildings[chapter]!]
        ..sort((x, y) => x.depthKey.compareTo(y.depthKey));

  /// Trees on [chapter]'s plot, in plot tiles.
  static List<(double, double)> trees(int chapter) => _trees[chapter] ?? [];

  /// Tallest building on the plot.
  static double peak(int chapter) =>
      _buildings[chapter]!.map((b) => b.topHeight).reduce(math.max);

  /// Where the chapter's chip sits: above the middle of its plot, clear of
  /// its tallest roof.
  static ArtPoint labelAnchor(int chapter) {
    final (i, j) = plotOrigin(chapter);
    const half = plotTiles / 2;
    return iso(i + half, j + half, peak(chapter) + labelGap);
  }

  static const labelGap = 8.0;

  /// Middle of the plot at ground level (fog sits here).
  static ArtPoint plotCentre(int chapter) {
    final (i, j) = plotOrigin(chapter);
    return iso(i + plotTiles / 2, j + plotTiles / 2);
  }

  /// Tap area of a plot: its ground diamond swept up to its tallest roof
  /// (what a finger aims at; [chapterAt] decides overlaps).
  static List<ArtPoint> hitArea(int chapter) {
    final (i0, j0) = plotOrigin(chapter);
    return _hull(i0, j0, plotTiles, plotTiles, peak(chapter));
  }

  /// The chapter whose art is under [p], or null. Buildings in front hide
  /// what is behind them; then the ground of each plot counts.
  static int? chapterAt(ArtPoint p) {
    final frontToBack = paintOrder.reversed;
    for (final chapter in frontToBack) {
      final (i, j) = plotOrigin(chapter);
      for (final b in buildings(chapter).reversed) {
        if (_contains(_hull(i + b.u, j + b.v, b.w, b.d, b.topHeight), p)) {
          return chapter;
        }
      }
    }
    for (final chapter in frontToBack) {
      final (i, j) = plotOrigin(chapter);
      if (_contains(_hull(i, j, plotTiles, plotTiles, 0), p)) return chapter;
    }
    return null;
  }

  /// Screen outline of a w × d footprint at tile (i, j) swept up [h].
  static List<ArtPoint> _hull(
    double i,
    double j,
    double w,
    double d,
    double h,
  ) => [
    iso(i, j + d),
    iso(i + w, j + d),
    iso(i + w, j),
    iso(i + w, j, h),
    iso(i, j, h),
    iso(i, j + d, h),
  ];

  /// Warm glow points over a lit plot: the top of each building.
  static List<ArtPoint> glowPoints(int chapter) {
    final (i, j) = plotOrigin(chapter);
    return [
      for (final b in buildings(chapter))
        iso(i + b.u + b.w / 2, j + b.v + b.d / 2, b.height * glowHeight),
    ];
  }

  /// Glows sit this far up a building.
  static const glowHeight = 0.6;

  /// Power poles: where roads cross and where they leave the island.
  static final List<ArtPoint> poleFeet = [
    for (final (i, j) in _poleTiles) iso(i, j),
  ];

  /// Pole height, in design units.
  static const poleHeight = 30.0;

  /// The overhead line, pole to pole along each road, with the chapters
  /// whose plots it passes (it carries current when one of them is open).
  static final List<PowerSpan> spans = [
    for (var k = 0; k + 1 < _poleTiles.length; k++)
      if (_alongRoad(_poleTiles[k], _poleTiles[k + 1]))
        PowerSpan(
          from: iso(_poleTiles[k].$1, _poleTiles[k].$2, poleHeight),
          to: iso(_poleTiles[k + 1].$1, _poleTiles[k + 1].$2, poleHeight),
          chapters: _beside(_poleTiles[k], _poleTiles[k + 1]),
        ),
  ];

  static double get _road1 => plotStart(1) - roadTiles / 2;
  static double get _road2 => plotStart(2) - roadTiles / 2;

  /// Poles along the two roads running one way, then the two the other
  /// way; consecutive entries on one road are joined by a span.
  static List<(double, double)> get _poleTiles {
    const ends = [1.4, islandTiles - 1.4];
    final stops = [ends.first, _road1, _road2, ends.last];
    return [
      for (final r in [_road1, _road2]) ...[for (final s in stops) (r, s)],
      for (final r in [_road1, _road2]) ...[for (final s in stops) (s, r)],
    ];
  }

  static bool _alongRoad((double, double) a, (double, double) b) =>
      a.$1 == b.$1 || a.$2 == b.$2;

  static Set<int> _beside((double, double) a, (double, double) b) {
    final mi = (a.$1 + b.$1) / 2, mj = (a.$2 + b.$2) / 2;
    const reach = roadTiles;
    return {
      for (final chapter in chapters)
        if (_nearPlot(chapter, mi, mj, reach)) chapter,
    };
  }

  static bool _nearPlot(int chapter, double i, double j, double reach) {
    final (i0, j0) = plotOrigin(chapter);
    return i >= i0 - reach &&
        i <= i0 + plotTiles + reach &&
        j >= j0 - reach &&
        j <= j0 + plotTiles + reach;
  }

  static bool _contains(List<ArtPoint> polygon, ArtPoint p) {
    var inside = false;
    for (var a = 0, b = polygon.length - 1; a < polygon.length; b = a++) {
      final pa = polygon[a], pb = polygon[b];
      if ((pa.y > p.y) != (pb.y > p.y) &&
          p.x < (pb.x - pa.x) * (p.y - pa.y) / (pb.y - pa.y) + pa.x) {
        inside = !inside;
      }
    }
    return inside;
  }

  // The plots' buildings (design canvas "Town" and the chapter areas on
  // its progression board): home, neighbour, chai shop row, market street,
  // power house, two-storey homes, school, godown lane, town hall.
  static const _g = RoofKind.gable, _f = RoofKind.flat;
  static const _buildings = {
    1: [
      TownBuilding(0.6, 0.7, 1.9, 1.7, 16, _g),
      TownBuilding(2.9, 1.1, 0.8, 0.8, 8, _f),
    ],
    2: [
      TownBuilding(0.4, 0.4, 1.5, 1.4, 18, _g),
      TownBuilding(2.2, 0.6, 1.4, 1.4, 16, _g),
      TownBuilding(0.6, 2.3, 1.4, 1.2, 14, _g),
    ],
    3: [
      TownBuilding(0.4, 0.5, 1.0, 1.4, 14, _f),
      TownBuilding(1.5, 0.5, 1.0, 1.4, 17, _f),
      TownBuilding(2.6, 0.5, 1.0, 1.4, 14, _f),
    ],
    4: [
      TownBuilding(0.4, 0.4, 1.4, 1.4, 30, _f),
      TownBuilding(2.1, 0.4, 1.4, 1.4, 26, _f),
      TownBuilding(0.4, 2.2, 1.4, 1.4, 24, _f),
      TownBuilding(2.1, 2.2, 1.4, 1.4, 34, _f),
    ],
    5: [
      TownBuilding(0.4, 0.6, 2.5, 1.8, 24, _g),
      TownBuilding(3.1, 0.6, 0.5, 0.5, 58, _f),
      TownBuilding(0.8, 2.9, 0.8, 0.7, 10, _f),
    ],
    6: [
      TownBuilding(0.4, 0.4, 1.4, 1.4, 28, _g),
      TownBuilding(2.2, 0.4, 1.4, 1.4, 28, _g),
      TownBuilding(0.4, 2.2, 1.4, 1.4, 28, _g),
      TownBuilding(2.2, 2.2, 1.4, 1.4, 28, _g),
    ],
    7: [
      TownBuilding(0.3, 0.4, 3.4, 1.3, 32, _f),
      TownBuilding(0.3, 1.8, 1.2, 1.8, 32, _f),
    ],
    8: [
      TownBuilding(0.3, 0.4, 3.3, 1.3, 22, _g),
      TownBuilding(0.3, 2.2, 3.3, 1.3, 22, _g),
    ],
    9: [
      TownBuilding(0.4, 0.4, 3.2, 1.8, 34, _f),
      TownBuilding(1.5, 2.4, 1.0, 1.0, 66, _g),
    ],
  };

  static const _trees = {
    1: [(3.3, 3.1), (0.7, 3.3)],
    2: [(2.9, 3.0)],
    3: [(1.0, 3.0), (3.0, 3.1)],
    5: [(2.6, 3.2)],
    7: [(2.8, 3.0)],
    9: [(0.6, 3.3), (3.4, 3.3)],
  };
}

/// Where the chapter street's art sits (design canvas "Street"): a road
/// winding up past 8 two-storey homes, one per level, homes on alternate
/// sides. Design units of a [width] × [height] canvas.
abstract final class StreetLayout {
  static const width = 390.0;
  static const height = 844.0;

  /// How the street meets a screen [screenW] × [screenH]: scaled to its width, the
  /// scene grows taller (more sky on top) to fill it. A screen wider than
  /// the street's shape (a tablet) scales to its height instead.
  static ({double scale, double height}) fit(double screenW, double screenH) {
    final byWidth = screenW / width;
    final tall = screenH / byWidth;
    if (tall >= height) return (scale: byWidth, height: tall);
    return (scale: screenH / height, height: height);
  }

  /// The road's centre line: x for a given y.
  static double roadX(double y) =>
      roadCentre + roadSwing * math.sin((y - roadPhase) / roadPeriod);

  static const roadCentre = 195.0;
  static const roadSwing = 70.0;
  static const roadPhase = 40.0;
  static const roadPeriod = 95.0;
  static const roadWidth = 40.0;

  /// Where the road enters at the bottom and ends at the top.
  static const roadBottom = 870.0;
  static const roadTop = 168.0;

  /// The road marker of home [k] (0 = the chapter's first level).
  static ArtPoint node(int k) {
    final y = firstNodeY - k * nodeStep;
    return ArtPoint(roadX(y), y);
  }

  static const firstNodeY = 724.0;
  static const nodeStep = 70.0;
  static const nodeRadius = 15.0;
  static const nodeRadiusNext = 22.0;
  static const nodeRadiusLast = 18.0;

  /// Top left of home [k]'s art: even homes left of the road, odd right.
  static ArtPoint homeOrigin(int k) {
    final n = node(k);
    return ArtPoint(
      k.isEven ? n.x - homeLeftOffset : n.x + homeRightOffset,
      n.y - homeRise,
    );
  }

  static const homeLeftOffset = 124.0;
  static const homeRightOffset = 60.0;
  static const homeRise = 64.0;

  /// The home art is drawn [homeArtWidth] × [homeArtHeight] units and shown
  /// at [homeScale].
  static const homeArtWidth = 160.0;
  static const homeArtHeight = 195.0;
  static const homeScale = 0.4;

  /// Points inside the home art (art units) where each of its 3 lights
  /// sits: the porch lamp, the middle of the ground floor, the middle of
  /// the first floor.
  static const porchLight = ArtPoint(108, 118);
  static const groundLight = ArtPoint(80, 140);
  static const firstLight = ArtPoint(80, 66);

  /// The front door step, where the footpath from the road arrives.
  static const doorStep = ArtPoint(80, 187);

  /// [p] in the home art of home [k], in street units.
  static ArtPoint inHome(int k, ArtPoint p) {
    final o = homeOrigin(k);
    return ArtPoint(o.x + p.x * homeScale, o.y + p.y * homeScale);
  }

  /// House number plaque above home [k]'s roof.
  static ArtPoint plaque(int k) {
    final o = homeOrigin(k);
    return ArtPoint(o.x + plaqueInset, o.y - plaqueRise);
  }

  static const plaqueInset = 16.0;
  static const plaqueRise = 12.0;
  static const plaqueWidth = 32.0;
  static const plaqueHeight = 15.0;

  /// The concept card waits at the top of the road.
  static ArtPoint get concept => ArtPoint(roadX(roadTop), roadTop);
  static const conceptRadius = 26.0;
}

/// A point in design units.
final class ArtPoint {
  const ArtPoint(this.x, this.y);

  final double x;
  final double y;

  @override
  bool operator ==(Object other) =>
      other is ArtPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'ArtPoint($x, $y)';
}

enum RoofKind { flat, gable }

/// A box building on a plot: footprint from plot tile (u, v), w × d tiles,
/// walls [height] units tall, with a [roof].
final class TownBuilding {
  const TownBuilding(this.u, this.v, this.w, this.d, this.height, this.roof);

  final double u;
  final double v;
  final double w;
  final double d;
  final double height;
  final RoofKind roof;

  /// A gable rises this share of the wall height (plus [gableBase]).
  static const gableShare = 0.55;
  static const gableBase = 6.0;

  double get roofHeight =>
      roof == RoofKind.gable ? height * gableShare + gableBase : 0;

  double get topHeight => height + roofHeight;

  /// Paint order: buildings nearer the viewer have a larger key.
  double get depthKey => u + w / 2 + v + d / 2;
}

/// One overhead line between two poles.
final class PowerSpan {
  const PowerSpan({
    required this.from,
    required this.to,
    required this.chapters,
  });

  final ArtPoint from;
  final ArtPoint to;

  /// Chapters whose plots this line passes.
  final Set<int> chapters;
}
