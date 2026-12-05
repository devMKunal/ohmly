import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// The GLS glass bulb hanging from the ceiling rose (design canvas, "Idea
/// A2"). Painted, not SVG, because it changes with the circuit: clear glass
/// with a grey filament when off, warm amber glass when on.
class SceneBulbPainter extends CustomPainter {
  const SceneBulbPainter({required this.lit});

  final bool lit;

  /// The design draws the bulb in a 34×36 box (x 245..279, y 141..177).
  static const _box = Size(34, 36);

  static final Path _glass = Path()
    ..moveTo(12, 2)
    ..lineTo(11, 8)
    ..cubicTo(2, 13, 2, 34, 17, 36)
    ..cubicTo(32, 34, 32, 13, 23, 8)
    ..lineTo(22, 2)
    ..close();

  static final Path _filament = Path()
    ..moveTo(14, 6)
    ..lineTo(14, 18)
    ..moveTo(20, 6)
    ..lineTo(20, 18)
    ..moveTo(14, 18)
    ..relativeQuadraticBezierTo(1.5, -3, 3, 0)
    ..relativeQuadraticBezierTo(1.5, 3, 3, 0);

  static final Path _shine = Path()
    ..moveTo(9, 16)
    ..relativeQuadraticBezierTo(-1, 8, 3, 13);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / _box.width, size.height / _box.height);
    final glassRect = Rect.fromLTWH(2, 2, 30, 34);
    canvas
      ..drawPath(
        _glass,
        Paint()
          ..shader = lit
              ? const RadialGradient(
                  center: Alignment(0, 0.2),
                  colors: [
                    BulbColors.litCore,
                    BulbColors.litMid,
                    OhmlyColors.lamp,
                  ],
                  stops: [0, 0.6, 1],
                ).createShader(glassRect)
              : null
          ..color = SceneColors.glassOff,
      )
      ..drawPath(
        _glass,
        _stroke(lit ? BulbColors.litLine : SceneColors.glassOffLine, 1.4),
      )
      ..drawPath(
        _filament,
        _stroke(
          lit ? BulbColors.litFilament : SceneColors.filamentOff,
          lit ? 1.6 : 1.1,
        ),
      )
      ..drawPath(_shine, _stroke(SceneColors.shine, 1.6))
      ..restore();
  }

  static Paint _stroke(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..color = c;

  @override
  bool shouldRepaint(SceneBulbPainter old) => old.lit != lit;
}
