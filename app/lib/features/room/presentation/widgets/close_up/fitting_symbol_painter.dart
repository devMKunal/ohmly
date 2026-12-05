import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/theme/app_theme.dart';

/// The fitting's circuit symbol (IS / IEC 60617 style), in an 84 × 30 box,
/// with its terminal names. Kinds without a symbol yet draw nothing.
class FittingSymbolPainter extends CustomPainter {
  const FittingSymbolPainter({required this.kind, required this.textStyle});

  final FittingKind kind;
  final TextStyle textStyle;

  static const _box = Size(84, 30);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / _box.width, size.height / _box.height);
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = CloseUpColors.symbolInk;
    final dot = Paint()..color = CloseUpColors.symbolInk;

    if (kind == FittingKinds.switch2) {
      // Common C, blade, two ways L1 and L2 (design canvas symbol).
      canvas
        ..drawLine(const Offset(4, 15), const Offset(18, 15), ink)
        ..drawCircle(const Offset(20, 15), 2.5, dot)
        ..drawLine(const Offset(20, 15), const Offset(42, 6), ink)
        ..drawCircle(const Offset(46, 4), 2.5, ink)
        ..drawCircle(const Offset(46, 26), 2.5, ink)
        ..drawLine(const Offset(49, 4), const Offset(66, 4), ink)
        ..drawLine(const Offset(49, 26), const Offset(66, 26), ink);
      _text(canvas, 'C', const Offset(4, 0));
      _text(canvas, 'L1', const Offset(68, -4));
      _text(canvas, 'L2', const Offset(68, 18));
    } else if (kind == FittingKinds.switch1) {
      canvas
        ..drawLine(const Offset(4, 20), const Offset(22, 20), ink)
        ..drawCircle(const Offset(24, 20), 2.5, dot)
        ..drawLine(const Offset(24, 20), const Offset(48, 8), ink)
        ..drawCircle(const Offset(52, 20), 2.5, ink)
        ..drawLine(const Offset(55, 20), const Offset(70, 20), ink);
      _text(canvas, 'A', const Offset(4, 4));
      _text(canvas, 'B', const Offset(62, 4));
    } else if (kind.load != null) {
      // Lamp: a circle with a cross.
      const c = Offset(42, 15);
      canvas
        ..drawLine(const Offset(4, 15), const Offset(31, 15), ink)
        ..drawLine(const Offset(53, 15), const Offset(76, 15), ink)
        ..drawCircle(c, 11, ink)
        ..drawLine(c + const Offset(-8, -8), c + const Offset(8, 8), ink)
        ..drawLine(c + const Offset(8, -8), c + const Offset(-8, 8), ink);
      _text(canvas, 'L', const Offset(4, 0));
      _text(canvas, 'N', const Offset(70, 0));
    } else if (kind.isSupply) {
      canvas.drawRect(const Rect.fromLTWH(24, 4, 36, 22), ink);
      _text(canvas, 'P', const Offset(8, 8));
      _text(canvas, 'N', const Offset(66, 8));
    }
    canvas.restore();
  }

  void _text(Canvas canvas, String s, Offset at) {
    TextPainter(
        text: TextSpan(text: s, style: textStyle),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, at);
  }

  @override
  bool shouldRepaint(FittingSymbolPainter old) =>
      old.kind != kind || old.textStyle != textStyle;
}
