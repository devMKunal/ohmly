import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import 'wire_paint.dart';

/// After an MCB trip: the short's wires flash and a spark bursts where the
/// short closed (design doc feel list: "short path flashes"). Under
/// reduced motion the path stays lit and the spark stays still.
class ShortFlash extends StatefulWidget {
  const ShortFlash({
    super.key,
    required this.wires,
    required this.routes,
    required this.short,
    required this.at,
    this.spark,
    required this.sparkRadius,
  });

  final WirePaint wires;
  final List<RoutedWire> routes;
  final List<Wire> short;
  final Offset Function(LanePoint) at;

  /// Where the spark bursts, in logical pixels; null for none.
  final Offset? spark;
  final double sparkRadius;

  @override
  State<ShortFlash> createState() => _ShortFlashState();
}

class _ShortFlashState extends State<ShortFlash>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppDurations.shortFlash,
  );

  bool get _animate =>
      widget.short.isNotEmpty && !MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(ShortFlash old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (_animate) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.short.isEmpty) return const SizedBox.shrink();
    final onShort = widget.short.toSet();
    return IgnorePointer(
      child: CustomPaint(
        painter: ShortFlashPainter(
          wires: widget.wires,
          routes: [
            for (final r in widget.routes)
              if (onShort.contains(r.wire)) r,
          ],
          at: widget.at,
          spark: widget.spark,
          sparkRadius: widget.sparkRadius,
          flash: _animate ? _controller : null,
        ),
      ),
    );
  }
}

class ShortFlashPainter extends CustomPainter {
  ShortFlashPainter({
    required this.wires,
    required this.routes,
    required this.at,
    required this.spark,
    required this.sparkRadius,
    this.flash,
  }) : super(repaint: flash);

  final WirePaint wires;
  final List<RoutedWire> routes;
  final Offset Function(LanePoint) at;
  final Offset? spark;
  final double sparkRadius;
  final Animation<double>? flash;

  @override
  void paint(Canvas canvas, Size size) {
    final t = flash?.value ?? 0;
    // On for the first half of each cycle.
    final on = t < 0.5;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = wires.width * (on ? 2.4 : 1.6)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = SceneColors.shortFlash.withValues(alpha: on ? 0.95 : 0.45);
    for (final r in routes) {
      canvas.drawPath(
        Path()..addPolygon(wires.geometry.polyline(r).map(at).toList(), false),
        paint,
      );
    }
    if (spark case final c?) _spark(canvas, c, t);
  }

  void _spark(Canvas canvas, Offset c, double t) {
    final r = sparkRadius * (0.8 + 0.3 * math.sin(t * 2 * math.pi));
    final ray = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = r * 0.14
      ..color = SceneColors.sparkRay;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + t * math.pi / 4;
      final len = i.isEven ? r : r * 0.6;
      canvas.drawLine(
        c + Offset.fromDirection(a, r * 0.25),
        c + Offset.fromDirection(a, len),
        ray,
      );
    }
    canvas.drawCircle(c, r * 0.22, Paint()..color = SceneColors.sparkCore);
  }

  @override
  bool shouldRepaint(ShortFlashPainter old) =>
      old.routes != routes ||
      old.spark != spark ||
      old.sparkRadius != sparkRadius ||
      old.flash != flash;
}

/// The MCB lever in the DB's slot (design canvas WireA2): up while on, and
/// snapped down to OFF after a trip. A tripped MCB's handle rests in the
/// off position (IS/IEC 60898-1 trip-free mechanism); see
/// docs/wiring-standards.md.
class McbLever extends StatelessWidget {
  const McbLever({super.key, required this.tripped, required this.perUnit});

  final bool tripped;
  final double perUnit;

  /// Lever up and down, in DB design units from the box's top left.
  static const up = Rect.fromLTWH(14, 7, 6, 6);
  static const down = Rect.fromLTWH(14, 13, 6, 6);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: tripped ? 1 : 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppDurations.snap,
      curve: Curves.easeIn,
      builder: (context, k, _) =>
          CustomPaint(painter: _LeverPainter(Rect.lerp(up, down, k)!, perUnit)),
    );
  }
}

class _LeverPainter extends CustomPainter {
  const _LeverPainter(this.lever, this.perUnit);

  final Rect lever;
  final double perUnit;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(
        lever.left * perUnit,
        lever.top * perUnit,
        lever.width * perUnit,
        lever.height * perUnit,
      ),
      Paint()..color = SceneColors.mcbLever,
    );
  }

  @override
  bool shouldRepaint(_LeverPainter old) =>
      old.lever != lever || old.perUnit != perUnit;
}
