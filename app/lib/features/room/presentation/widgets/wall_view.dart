import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import 'current_pulse.dart';
import 'wire_paint.dart';

/// The room wall with its lanes, fittings and every laid wire. Stands in
/// for the painted room scene until the art lands.
class WallView extends StatelessWidget {
  const WallView({
    super.key,
    required this.lanes,
    required this.fittings,
    required this.routes,
    this.roles = const {},
    this.live = const {},
  });

  final LaneMap lanes;
  final List<Fitting> fittings;
  final List<RoutedWire> routes;

  /// Which wires are neutral; others are drawn as phase.
  final Map<Wire, WireRole> roles;

  /// Wires carrying current, each with the end the current enters from.
  final Map<Wire, TerminalRef> live;

  @override
  Widget build(BuildContext context) {
    final bounds = _bounds(lanes);
    return AspectRatio(
      aspectRatio: bounds.width / bounds.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.radius * 2),
        child: CurrentPulse(
          running: live.isNotEmpty,
          builder: (context, pulse) => CustomPaint(
            painter: WallPainter(
              lanes: lanes,
              fittings: fittings,
              routes: routes,
              roles: roles,
              live: live,
              pulse: pulse,
              bounds: bounds,
              labelStyle: Theme.of(context).textTheme.labelSmall!.copyWith(
                color: WallColors.label,
                fontWeight: FontWeight.w700,
              ),
            ),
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
    this.roles = const {},
    this.live = const {},
    this.pulse,
    required this.bounds,
    required this.labelStyle,
  }) : super(repaint: pulse);

  final LaneMap lanes;
  final List<Fitting> fittings;
  final List<RoutedWire> routes;
  final Map<Wire, WireRole> roles;
  final Map<Wire, TerminalRef> live;
  final Animation<double>? pulse;

  /// Scene area in metres (y up).
  final Rect bounds;
  final TextStyle labelStyle;

  late final _wires = WirePaint(
    geometry: LaneGeometry(lanes, spacing: AppSizes.laneSpacing),
    width: AppSizes.wireWidth,
    dash: AppSizes.neutralDash,
    gap: AppSizes.neutralDash,
    pulseSpacing: AppSizes.currentPulseSpacing,
    pulseLength: AppSizes.currentPulseLength,
  );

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

    _wires.paint(canvas, routes, roles, at, live: live, pulse: pulse?.value);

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
        text: TextSpan(text: f.label, style: labelStyle),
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

  @override
  bool shouldRepaint(WallPainter old) =>
      old.routes != routes ||
      old.roles != roles ||
      old.live != live ||
      old.pulse != pulse ||
      old.lanes != lanes ||
      old.fittings != fittings;
}
