import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_theme.dart';

/// The blue tick on a landed screw and a done checklist row (design canvas
/// "WireA2Zoom"): a blue disc, white rim, white tick.
class TickBadge extends StatelessWidget {
  const TickBadge({super.key, this.rim = true});

  final bool rim;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _TickPainter(rim: rim));
}

class _TickPainter extends CustomPainter {
  const _TickPainter({required this.rim});

  final bool rim;

  /// Drawn in a 22 × 22 box, as in the design.
  static const _box = 22.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.shortestSide / _box);
    const c = Offset(11, 11);
    canvas.drawCircle(c, 11, Paint()..color = CloseUpColors.tick);
    if (rim) {
      canvas.drawCircle(
        c,
        10,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = OhmlyColors.paper,
      );
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(6, 11)
          ..lineTo(10, 15)
          ..lineTo(17, 7),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = OhmlyColors.paper,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.rim != rim;
}
