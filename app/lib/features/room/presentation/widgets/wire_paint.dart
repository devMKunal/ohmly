import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/theme/app_theme.dart';

/// Draws laid wires in the house colours: phase red solid, neutral black
/// dashed. Wires carrying current get a warm halo and bright pulses that
/// run from the phase side towards the neutral. Shared by the plain wall
/// view and the painted scene.
class WirePaint {
  const WirePaint({
    required this.geometry,
    required this.width,
    required this.dash,
    required this.gap,
    required this.pulseSpacing,
    required this.pulseLength,
  });

  final LaneGeometry geometry;

  /// Stroke width, dash and gap in logical pixels.
  final double width;
  final double dash;
  final double gap;

  /// Distance between current pulses and the length of each, in logical
  /// pixels.
  final double pulseSpacing;
  final double pulseLength;

  /// [roles] says which wires are neutral (from `wireRoles`); a wire
  /// missing from it is drawn as phase. [live] holds the wires carrying
  /// current, each with the end the current enters from. [pulse] (0 to 1)
  /// moves the pulses one spacing along; null draws them still.
  void paint(
    Canvas canvas,
    List<RoutedWire> routes,
    Map<Wire, WireRole> roles,
    Offset Function(LanePoint) at, {
    Map<Wire, TerminalRef> live = const {},
    double? pulse,
  }) {
    final lines = [
      for (final r in routes)
        (route: r, path: Path()..addPolygon(_points(r, live, at), false)),
    ];

    final halo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * 3
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = WireColors.currentHalo
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, width);
    for (final l in lines) {
      if (live.containsKey(l.route.wire)) canvas.drawPath(l.path, halo);
    }

    for (final l in lines) {
      final neutral = roles[l.route.wire] == WireRole.neutral;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = neutral ? WallColors.neutral : WallColors.phase;
      canvas.drawPath(neutral ? dashed(l.path) : l.path, paint);
    }

    final spark = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * 0.6
      ..strokeCap = StrokeCap.round
      ..color = WireColors.currentPulse;
    for (final l in lines) {
      if (live.containsKey(l.route.wire)) {
        canvas.drawPath(pulses(l.path, pulse ?? 0), spark);
      }
    }
  }

  /// The route's points, turned round when current enters at `wire.b`
  /// (polylines run from `wire.a`), so pulses always flow with the current.
  List<Offset> _points(
    RoutedWire r,
    Map<Wire, TerminalRef> live,
    Offset Function(LanePoint) at,
  ) {
    final points = geometry.polyline(r).map(at).toList();
    return live[r.wire] == r.wire.b ? points.reversed.toList() : points;
  }

  /// Short pulses every [pulseSpacing] along [source], shifted by [phase]
  /// of a spacing.
  Path pulses(Path source, double phase) {
    final out = Path();
    for (final metric in source.computeMetrics()) {
      var d = (phase % 1) * pulseSpacing - pulseLength;
      while (d < metric.length) {
        final start = d < 0 ? 0.0 : d;
        final end = d + pulseLength;
        if (end > start) {
          out.addPath(metric.extractPath(start, end), Offset.zero);
        }
        d += pulseSpacing;
      }
    }
    return out;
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
