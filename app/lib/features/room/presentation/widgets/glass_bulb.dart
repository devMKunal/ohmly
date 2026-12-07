import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// One glass rating bulb, drawn from the design canvas ("Bulb reward").
///
/// Sized by [width]; the height keeps the design's 40:50 shape.
class GlassBulb extends StatelessWidget {
  const GlassBulb({super.key, required this.lit, required this.width});

  final bool lit;
  final double width;

  /// Height over width of the design's 40×50 bulb.
  static const aspect = 50 / 40;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, width * aspect),
      painter: GlassBulbPainter(lit: lit),
    );
  }
}

/// Paints the bulb in the design's 40×50 coordinate box, scaled to fit.
class GlassBulbPainter extends CustomPainter {
  const GlassBulbPainter({required this.lit});

  final bool lit;

  static const _box = Size(40, 50);
  static final _glassBounds = Rect.fromLTRB(6, 2, 34, 33);

  static final Path _glass = Path()
    ..moveTo(20, 2)
    ..cubicTo(11.5, 2, 6, 8.3, 6, 15.6)
    ..cubicTo(6, 20.6, 8.6, 24, 11.4, 26.6)
    ..cubicTo(12.7, 27.8, 13.4, 29.3, 13.4, 31)
    ..lineTo(13.4, 33)
    ..lineTo(26.6, 33)
    ..lineTo(26.6, 31)
    ..cubicTo(26.6, 29.3, 27.3, 27.8, 28.6, 26.6)
    ..cubicTo(31.4, 24, 34, 20.6, 34, 15.6)
    ..cubicTo(34, 8.3, 28.5, 2, 20, 2)
    ..close();

  static final Path _leads = Path()
    ..moveTo(16.5, 30)
    ..lineTo(16.5, 21)
    ..moveTo(23.5, 30)
    ..lineTo(23.5, 21);

  static final Path _filament = Path()
    ..moveTo(16.5, 21)
    ..quadraticBezierTo(18.25, 18, 20, 21)
    ..quadraticBezierTo(21.75, 24, 23.5, 21);

  static final Path _highlight = Path()
    ..moveTo(11, 12)
    ..quadraticBezierTo(12, 7, 17, 5);

  static final _base = RRect.fromRectAndRadius(
    const Rect.fromLTWH(13.2, 33, 13.6, 11),
    const Radius.circular(1.5),
  );

  static final Path _baseRings = Path()
    ..moveTo(13.2, 36.4)
    ..lineTo(26.8, 36.4)
    ..moveTo(13.2, 39.8)
    ..lineTo(26.8, 39.8);

  static final Path _tip = Path()
    ..moveTo(16.5, 44)
    ..lineTo(23.5, 44)
    ..lineTo(22, 47.5)
    ..lineTo(18, 47.5)
    ..close();

  static Paint _stroke(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..color = c
    ..strokeWidth = w;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / _box.width, size.height / _box.height);

    if (lit) {
      canvas.drawCircle(
        const Offset(20, 17),
        20,
        Paint()
          ..shader =
              RadialGradient(
                colors: [
                  BulbColors.halo.withValues(alpha: 0.75),
                  BulbColors.halo.withValues(alpha: 0),
                ],
              ).createShader(
                Rect.fromCircle(center: const Offset(20, 17), radius: 20),
              ),
      );
    }

    canvas
      ..drawPath(
        _glass,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.16, -0.24),
            radius: 0.65,
            colors: lit
                ? const [
                    BulbColors.litCore,
                    BulbColors.litMid,
                    OhmlyColors.lamp,
                  ]
                : const [
                    BulbColors.clearCore,
                    BulbColors.clearMid,
                    BulbColors.clearEdge,
                  ],
            stops: const [0, 0.55, 1],
          ).createShader(_glassBounds),
      )
      ..drawPath(
        _glass,
        _stroke(lit ? BulbColors.litLine : BulbColors.clearLine, 1.2),
      )
      ..drawPath(
        _leads,
        _stroke(lit ? BulbColors.litLeads : BulbColors.clearLine, 1),
      )
      ..drawPath(
        _filament,
        _stroke(
          lit ? BulbColors.litFilament : BulbColors.clearLine,
          lit ? 1.8 : 1.1,
        ),
      )
      ..drawPath(
        _highlight,
        _stroke(BulbColors.highlight, 2)..strokeCap = StrokeCap.round,
      )
      ..drawRRect(
        _base,
        Paint()
          ..shader = const LinearGradient(
            colors: [
              BulbColors.brassDark,
              BulbColors.brassLight,
              BulbColors.brassDark,
            ],
            stops: [0, 0.45, 1],
          ).createShader(_base.outerRect),
      )
      ..drawPath(_baseRings, _stroke(BulbColors.brassRing, 1))
      ..drawPath(_tip, Paint()..color = BulbColors.tip)
      ..restore();
  }

  @override
  bool shouldRepaint(GlassBulbPainter oldDelegate) => oldDelegate.lit != lit;
}
