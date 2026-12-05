import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';

/// One big brass screw head: a tap target of [AppSizes.screwDiameter].
class BrassScrew extends StatelessWidget {
  const BrassScrew({
    super.key,
    required this.label,
    required this.held,
    required this.onTap,
  });

  final String label;

  /// This screw holds the first end of a wire.
  final bool held;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: held,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox.square(
          dimension: AppSizes.screwDiameter,
          child: CustomPaint(painter: BrassScrewPainter(held: held)),
        ),
      ),
    );
  }
}

/// A brass dome with a slot, as on the design's close-up.
class BrassScrewPainter extends CustomPainter {
  const BrassScrewPainter({required this.held});

  final bool held;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - AppSizes.heldRing;
    if (held) {
      canvas.drawCircle(
        c,
        r + AppSizes.heldRing / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.heldRing
          ..color = ScrewColors.held,
      );
    }
    canvas
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.3, -0.3),
            colors: [BulbColors.brassLight, BulbColors.brassDark],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      )
      ..drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.12
          ..color = ScrewColors.edge,
      );
    // The slot, tilted like the design's screws.
    final slot = Offset(r * 0.55, -r * 0.37);
    canvas.drawLine(
      c - slot,
      c + slot,
      Paint()
        ..strokeWidth = r * 0.14
        ..strokeCap = StrokeCap.round
        ..color = ScrewColors.edge,
    );
  }

  @override
  bool shouldRepaint(BrassScrewPainter oldDelegate) => oldDelegate.held != held;
}
