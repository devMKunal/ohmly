import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';

/// The room wall with its lanes, fittings and every laid wire. Stands in
/// for the painted room scene until the art lands.
class WallView extends StatelessWidget {
  const WallView({
    super.key,
    required this.lanes,
    required this.fittings,
    required this.routes,
  });

  final LaneMap lanes;
  final List<Fitting> fittings;
  final List<RoutedWire> routes;

  @override
  Widget build(BuildContext context) {
    final bounds = _bounds(lanes);
    return AspectRatio(
      aspectRatio: bounds.width / bounds.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.radius * 2),
        child: CustomPaint(
          painter: WallPainter(
            lanes: lanes,
            fittings: fittings,
            routes: routes,
            bounds: bounds,
            labelStyle: Theme.of(context).textTheme.labelSmall!
                .copyWith(color: WallColors.label, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  /// The scene area: every lane node plus a margin of half a metre.
  static Rect _bounds(LaneMap lanes) {
    const margin = 0.5;
    final xs = lanes.nodes.values.map((p) => p.x);
    final ys = lanes.nodes.values.map((p) => p.y);
    double min(Iterable<double> v) => v.reduce((a, b) => a < b ? a : b);
    double max(Iterable<double> v) => v.reduce((a, b) => a > b ? a : b);
    return Rect.fromLTRB(
      min(xs) - margin,
      min(ys) - margin,
      max(xs) + margin,
      max(ys) + margin,
    );
  }
}

/// Paints lanes, wires (phase red solid, neutral black dashed) and a box
/// with its id for each fitting.
class WallPainter extends CustomPainter {
  WallPainter({
    required this.lanes,
    required this.fittings,
    required this.routes,
    required this.bounds,
    required this.labelStyle,
  });

  final LaneMap lanes;
  final List<Fitting> fittings;
  final List<RoutedWire> routes;

  /// Scene area in metres (y up).
  final Rect bounds;
  final TextStyle labelStyle;

  late final _geometry = LaneGeometry(lanes, spacing: AppSizes.laneSpacing);

  /// A wire on any N screw is drawn as neutral.
  static bool isNeutral(Wire w) => w.a.terminal == 'N' || w.b.terminal == 'N';

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / bounds.width;
    Offset at(LanePoint p) =>
        Offset((p.x - bounds.left) * scale, (bounds.bottom - p.y) * scale);

    canvas.drawRect(Offset.zero & size, Paint()..color = WallColors.wall);

    final lanePaint = Paint()
      ..color = WallColors.lane
      ..strokeWidth = AppSizes.laneWidth
      ..strokeCap = StrokeCap.round;
    for (final e in lanes.edges) {
      canvas.drawLine(at(lanes.nodes[e.a]!), at(lanes.nodes[e.b]!), lanePaint);
    }

    for (final r in routes) {
      final points = _geometry.polyline(r).map(at).toList();
      final neutral = isNeutral(r.wire);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSizes.wireWidth
        ..strokeJoin = StrokeJoin.round
        ..color = neutral ? WallColors.neutral : WallColors.phase;
      final path = Path()..addPolygon(points, false);
      canvas.drawPath(neutral ? _dashed(path) : path, paint);
    }

    for (final f in fittings) {
      final node = lanes.ports[f.anchor];
      if (node == null) continue;
      final c = at(lanes.nodes[node]!);
      final box = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: c,
          width: AppSizes.fittingBox,
          height: AppSizes.fittingBox,
        ),
        const Radius.circular(AppSizes.radius / 2),
      );
      canvas
        ..drawRRect(box, Paint()..color = WallColors.box)
        ..drawRRect(
          box,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = WallColors.boxEdge,
        );
      final label = TextPainter(
        text: TextSpan(text: f.id, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      // Right of the box, or left of it near the right edge.
      final gap = AppSizes.fittingBox * 0.7;
      final right = c.dx + gap + label.width <= size.width;
      label.paint(
        canvas,
        Offset(
          right ? c.dx + gap : c.dx - gap - label.width,
          c.dy - label.height / 2,
        ),
      );
    }
  }

  static Path _dashed(Path source) {
    final out = Path();
    for (final metric in source.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        out.addPath(
          metric.extractPath(d, d + AppSizes.neutralDash),
          Offset.zero,
        );
        d += AppSizes.neutralDash * 2;
      }
    }
    return out;
  }

  @override
  bool shouldRepaint(WallPainter old) =>
      old.routes != routes || old.lanes != lanes || old.fittings != fittings;
}
