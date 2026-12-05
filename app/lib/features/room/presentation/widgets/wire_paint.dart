import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/theme/app_theme.dart';

/// Draws laid wires in the house colours: phase red solid, neutral black
/// dashed. Shared by the plain wall view and the painted scene.
class WirePaint {
  const WirePaint({
    required this.geometry,
    required this.width,
    required this.dash,
    required this.gap,
  });

  final LaneGeometry geometry;

  /// Stroke width, dash and gap in logical pixels.
  final double width;
  final double dash;
  final double gap;

  /// [roles] says which wires are neutral (from `wireRoles`); a wire
  /// missing from it is drawn as phase.
  void paint(
    Canvas canvas,
    List<RoutedWire> routes,
    Map<Wire, WireRole> roles,
    Offset Function(LanePoint) at,
  ) {
    for (final r in routes) {
      final points = geometry.polyline(r).map(at).toList();
      final neutral = roles[r.wire] == WireRole.neutral;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = neutral ? WallColors.neutral : WallColors.phase;
      final path = Path()..addPolygon(points, false);
      canvas.drawPath(neutral ? dashed(path) : path, paint);
    }
  }

  Path dashed(Path source) {
    final out = Path();
    for (final metric in source.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        out.addPath(metric.extractPath(d, d + dash), Offset.zero);
        d += dash + gap;
      }
    }
    return out;
  }
}
