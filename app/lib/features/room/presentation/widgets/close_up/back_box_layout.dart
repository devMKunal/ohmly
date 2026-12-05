import 'dart:ui';

/// Where things sit in the open back box, in design units (design canvas
/// "WireA2Zoom", a 358 × 380 box). Widgets and painters scale these.
abstract final class BackBoxLayout {
  static const size = Size(358, 380);
  static const outer = Radius.circular(18);
  static const innerRect = Rect.fromLTWH(10, 10, 338, 360);
  static const inner = Radius.circular(12);

  /// Cable entry at the top of the box, where every wire comes in.
  static const entry = Offset(179, 28);
  static const entrySpread = 14.0;

  /// Screws sit on one row, spread between these x values.
  static const screwY = 236.0;
  static const screwLeft = 74.0;
  static const screwRight = 284.0;
  static const screwRadius = 20.0;
  static const block = Size(68, 48);
  static const blockRadius = Radius.circular(9);
  static const targetRing = 40.0;
  static const heldGlow = 50.0;
  static const heldRing = 42.0;

  /// Terminal name chip under each screw.
  static const labelTop = 276.0;
  static const label = Size(48, 26);

  /// Tick badge for a landed screw, from the screw centre.
  static const tick = Offset(30, -26);
  static const tickRadius = 11.0;

  /// Switch mechanism behind the screws.
  static const mechanism = Rect.fromLTWH(44, 264, 270, 64);
  static const mechanismInner = Rect.fromLTWH(150, 276, 58, 40);
  static const rocker = Rect.fromLTWH(156, 282, 46, 16);

  /// Wires run from the entry to just above the screw, then a bare copper
  /// end into the screw.
  static const wireLand = 206.0;
  static const wireWidth = 10.0;
  static const wireEdge = 13.0;
  static const copperWidth = 5.0;

  /// A loose wire carried in from another box ends here, held by a finger.
  static const looseEnd = Offset(252, 156);
  static const fingerRadius = 12.0;

  /// IS symbol strip along the bottom.
  static const symbolStrip = Rect.fromLTWH(20, 324, 318, 38);
  static const symbolBox = Rect.fromLTWH(30, 328, 84, 30);
  static const symbolTextLeft = 128.0;

  /// Screw centres for [count] screws.
  static List<Offset> screws(int count) {
    if (count <= 1) {
      return const [Offset((screwLeft + screwRight) / 2, screwY)];
    }
    final step = (screwRight - screwLeft) / (count - 1);
    return [
      for (var i = 0; i < count; i++) Offset(screwLeft + step * i, screwY),
    ];
  }

  /// Block width that keeps neighbours apart when there are many screws.
  static double blockWidth(int count) {
    if (count <= 1) return block.width;
    final step = (screwRight - screwLeft) / (count - 1);
    return step - 6 < block.width ? step - 6 : block.width;
  }
}
