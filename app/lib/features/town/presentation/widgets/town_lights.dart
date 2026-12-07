import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/town.dart';
import '../art/town_layout.dart';
import 'town_light.dart';

/// The moving parts over the town art: warm glows over lit areas, fog
/// drifting over locked ones, and the overhead line with current running
/// along the spans that feed an open area. Holds still with reduced
/// motion.
class TownLights extends StatefulWidget {
  const TownLights({super.key, required this.town});

  final Town town;

  @override
  State<TownLights> createState() => _TownLightsState();
}

class _TownLightsState extends State<TownLights>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: AppDurations.currentPulse * _pulseCycles,
  );

  /// Pulses cross a span this many times per loop; the fog drifts once
  /// per loop, so it reads as slow.
  static const _pulseCycles = 8;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: const Size(TownLayout.width, TownLayout.height),
        painter: TownLightsPainter(
          town: widget.town,
          phase: _clock,
          cycles: _pulseCycles,
        ),
      ),
    ),
  );
}

class TownLightsPainter extends CustomPainter {
  TownLightsPainter({required this.town, required this.phase, this.cycles = 1})
    : super(repaint: phase);

  final Town town;
  final Animation<double> phase;
  final int cycles;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(
      size.width / TownLayout.width,
      size.height / TownLayout.height,
    );
    final t = phase.value;
    for (final chapter in TownLayout.paintOrder) {
      final area = town.area(chapter);
      if (area.isOpen) {
        _glows(canvas, chapter, areaLight(area));
      } else {
        _fog(canvas, chapter, t);
      }
    }
    _ring(canvas, town.current.chapter);
    _lines(canvas, t);
  }

  /// Dashed amber ring on the ground round the current chapter's plot.
  void _ring(Canvas canvas, int chapter) {
    final (i, j) = TownLayout.plotOrigin(chapter);
    const s = TownLayout.plotTiles;
    final corners = [
      TownLayout.iso(i, j),
      TownLayout.iso(i + s, j),
      TownLayout.iso(i + s, j + s),
      TownLayout.iso(i, j + s),
    ];
    final ring = Path()
      ..addPolygon([for (final c in corners) Offset(c.x, c.y)], true);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = TownLook.ringWidth
      ..color = OhmlyColors.lamp;
    for (final metric in ring.computeMetrics()) {
      for (
        var d = 0.0;
        d < metric.length;
        d += TownLook.ringDash + TownLook.ringGap
      ) {
        canvas.drawPath(metric.extractPath(d, d + TownLook.ringDash), paint);
      }
    }
  }

  void _glows(Canvas canvas, int chapter, double strength) {
    final buildings = TownLayout.buildings(chapter);
    final points = TownLayout.glowPoints(chapter);
    for (var k = 0; k < points.length; k++) {
      final p = Offset(points[k].x, points[k].y);
      final r =
          TownLook.glowRadius + buildings[k].height * TownLook.glowPerHeight;
      canvas.drawCircle(
        p,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              TownColors.glow.withValues(alpha: TownLook.glowAlpha * strength),
              TownColors.glow.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: p, radius: r)),
      );
    }
  }

  void _fog(Canvas canvas, int chapter, double t) {
    final c = TownLayout.plotCentre(chapter);
    final drift = math.sin(t * 2 * math.pi) * TownLook.fogDrift;
    final paint = Paint()
      ..color = TownColors.fog.withValues(alpha: TownLook.fogAlpha);
    for (final (dx, dy, s) in const [(0.0, -10.0, 1.0), (-14.0, -24.0, 0.7)]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(c.x + dx + drift, c.y + dy),
          width: TownLook.fogWidth * 2 * s,
          height: TownLook.fogHeight * 2 * s,
        ),
        paint,
      );
    }
  }

  void _lines(Canvas canvas, double t) {
    final pole = Paint()
      ..color = TownColors.pole
      ..strokeWidth = TownLook.poleWidth;
    for (final foot in TownLayout.poleFeet) {
      final top = Offset(foot.x, foot.y - TownLayout.poleHeight);
      canvas
        ..drawLine(Offset(foot.x, foot.y), top, pole)
        ..drawLine(
          top.translate(
            -TownLook.poleArm * TownLayout.halfTileW * 2,
            TownLook.poleArm * TownLayout.halfTileH * 2 + TownLook.poleArmDrop,
          ),
          top.translate(
            TownLook.poleArm * TownLayout.halfTileW * 2,
            -TownLook.poleArm * TownLayout.halfTileH * 2 + TownLook.poleArmDrop,
          ),
          pole,
        );
    }
    for (final span in TownLayout.spans) {
      final live = span.chapters.any((c) => town.area(c).isOpen);
      final a = Offset(span.from.x, span.from.y);
      final b = Offset(span.to.x, span.to.y);
      final mid = Offset(
        (a.dx + b.dx) / 2,
        (a.dy + b.dy) / 2 + TownLook.wireSag,
      );
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(mid.dx, mid.dy, b.dx, b.dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = live ? TownColors.wireLive : TownColors.wireDead
          ..strokeWidth = live
              ? TownLook.wireLiveWidth
              : TownLook.wireDeadWidth,
      );
      if (live) {
        final s = (t * cycles) % 1;
        final p = _onCurve(a, mid, b, s);
        canvas.drawCircle(
          p,
          TownLook.pulseRadius,
          Paint()..color = TownColors.pulse,
        );
      }
    }
  }

  static Offset _onCurve(Offset a, Offset c, Offset b, double s) {
    final u = 1 - s;
    return a * (u * u) + c * (2 * u * s) + b * (s * s);
  }

  @override
  bool shouldRepaint(TownLightsPainter old) =>
      old.town != town || old.phase != phase;
}
