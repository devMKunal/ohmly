import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Pass and fail marks from the design canvas ("Test results with walk"):
/// a blue disc with a tick, an orange rounded square with a cross. They
/// differ in shape as well as colour. A case not tested yet is an empty
/// ring.
class ResultBadge extends StatelessWidget {
  const ResultBadge({super.key, required this.passed, this.size = 26});

  /// Null: not tested yet.
  final bool? passed;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: ResultBadgePainter(passed: passed)),
  );
}

class ResultBadgePainter extends CustomPainter {
  const ResultBadgePainter({required this.passed});

  final bool? passed;

  @override
  void paint(Canvas canvas, Size size) {
    // Design box is 26 x 26.
    final k = size.width / 26;
    final mark = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8 * k
      ..strokeCap = StrokeCap.round
      ..color = OhmlyColors.white;
    if (passed == null) {
      canvas.drawCircle(
        Offset(13 * k, 13 * k),
        11 * k,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * k
          ..color = OhmlyColors.lamp,
      );
    } else if (passed!) {
      canvas
        ..drawCircle(
          Offset(13 * k, 13 * k),
          12 * k,
          Paint()..color = OhmlyColors.pass,
        )
        ..drawPath(
          Path()
            ..moveTo(7 * k, 13.5 * k)
            ..lineTo(11 * k, 17.5 * k)
            ..lineTo(19 * k, 9 * k),
          mark,
        );
    } else {
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(k, k, 24 * k, 24 * k),
            Radius.circular(6 * k),
          ),
          Paint()..color = OhmlyColors.fail,
        )
        ..drawLine(Offset(8 * k, 8 * k), Offset(18 * k, 18 * k), mark)
        ..drawLine(Offset(18 * k, 8 * k), Offset(8 * k, 18 * k), mark);
    }
  }

  @override
  bool shouldRepaint(ResultBadgePainter old) => old.passed != passed;
}
