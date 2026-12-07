import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../art/town_layout.dart';

/// The street's road (design canvas "Street"): lit from the bottom up to
/// the next home, dark beyond it, with a dashed centre line, and a dotted
/// footpath from each road marker to its home's door (amber once the home
/// has a light on, or is next).
class StreetRoadPainter extends CustomPainter {
  const StreetRoadPainter({required this.litTo, required this.warmPaths});

  /// The road is lit up to this home's marker (8 = all the way).
  final int litTo;

  /// Homes whose footpath is amber.
  final Set<int> warmPaths;

  static const _step = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(
      size.width / StreetLayout.width,
      size.height / StreetLayout.height,
    );
    final split = litTo >= GameRules.levelsPerChapter
        ? StreetLayout.roadTop
        : StreetLayout.node(litTo).y;
    final lit = _road(StreetLayout.roadBottom, split);
    final dark = _road(split, StreetLayout.roadTop);
    for (final (path, road, dash) in [
      (dark, StreetColors.roadDark, StreetColors.dashDark),
      (lit, StreetColors.roadLit, StreetColors.dashLit),
    ]) {
      canvas
        ..drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = StreetLayout.roadWidth
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = road,
        )
        ..drawPath(
          _dashed(path, TownLook.roadDash, TownLook.roadGap),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = TownLook.roadLine
            ..color = dash,
        );
    }
    for (var k = 0; k < GameRules.levelsPerChapter; k++) {
      final n = StreetLayout.node(k);
      final door = StreetLayout.inHome(k, StreetLayout.doorStep);
      final path = Path()
        ..moveTo(n.x, n.y)
        ..quadraticBezierTo((n.x + door.x) / 2, n.y + 4, door.x, door.y);
      canvas.drawPath(
        _dashed(path, TownLook.pathDash, TownLook.pathGap),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = TownLook.pathWidth
          ..strokeCap = StrokeCap.round
          ..color = warmPaths.contains(k)
              ? StreetColors.pathLit
              : StreetColors.pathDark,
      );
    }
  }

  /// The road's centre line from [y1] up to [y2].
  static Path _road(double y1, double y2) {
    final p = Path()..moveTo(StreetLayout.roadX(y1), y1);
    for (var y = y1 - _step; y > y2; y -= _step) {
      p.lineTo(StreetLayout.roadX(y), y);
    }
    return p..lineTo(StreetLayout.roadX(y2), y2);
  }

  static Path _dashed(Path source, double dash, double gap) {
    final out = Path();
    for (final metric in source.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += dash + gap) {
        out.addPath(metric.extractPath(d, d + dash), Offset.zero);
      }
    }
    return out;
  }

  @override
  bool shouldRepaint(StreetRoadPainter old) =>
      old.litTo != litTo || !setEquals(old.warmPaths, warmPaths);
}
