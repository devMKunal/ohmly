import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/theme/app_theme.dart';
import 'back_box_layout.dart';

/// One wire landed in this box: which screw (by index) and its role.
typedef LandedWire = ({int screw, WireRole role});

/// The open back box: box, cable entry, the switch mechanism, every wire
/// landed on a screw, and a loose wire brought in from another box.
/// Screws and labels are widgets on top, so they can be tapped.
class BackBoxPainter extends CustomPainter {
  const BackBoxPainter({
    required this.screwCount,
    required this.wires,
    required this.isSwitch,
    required this.carrying,
  });

  final int screwCount;
  final List<LandedWire> wires;
  final bool isSwitch;

  /// A wire end is held from another fitting and comes into this box.
  final bool carrying;

  @override
  void paint(Canvas canvas, Size size) {
    const l = BackBoxLayout.size;
    canvas
      ..save()
      ..scale(size.width / l.width, size.height / l.height);

    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(Offset.zero & l, BackBoxLayout.outer),
        Paint()..color = CloseUpColors.boxOuter,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(BackBoxLayout.innerRect, BackBoxLayout.inner),
        Paint()..color = CloseUpColors.boxInner,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(BackBoxLayout.innerRect, BackBoxLayout.inner),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = CloseUpColors.boxEdge,
      )
      ..drawOval(
        Rect.fromCenter(center: BackBoxLayout.entry, width: 68, height: 24),
        Paint()..color = CloseUpColors.entryOuter,
      )
      ..drawOval(
        Rect.fromCenter(
          center: BackBoxLayout.entry - const Offset(0, 2),
          width: 52,
          height: 16,
        ),
        Paint()..color = CloseUpColors.entryInner,
      );

    if (isSwitch) _mechanism(canvas);

    final screws = BackBoxLayout.screws(screwCount);
    for (var i = 0; i < wires.length; i++) {
      final from =
          BackBoxLayout.entry +
          Offset((i - (wires.length - 1) / 2) * BackBoxLayout.entrySpread, 2);
      _wire(canvas, from, screws[wires[i].screw], wires[i].role);
    }
    if (carrying) _loose(canvas);
    canvas.restore();
  }

  void _mechanism(Canvas canvas) {
    final r = RRect.fromRectAndRadius(
      BackBoxLayout.mechanism,
      const Radius.circular(10),
    );
    canvas
      ..drawRRect(r, Paint()..color = CloseUpColors.mechanism)
      ..drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = CloseUpColors.mechanismEdge,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          BackBoxLayout.mechanismInner,
          const Radius.circular(6),
        ),
        Paint()..color = CloseUpColors.mechanismInner,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(BackBoxLayout.rocker, const Radius.circular(3)),
        Paint()..color = CloseUpColors.rocker,
      );
  }

  static Path wirePath(Offset from, Offset screw) {
    final land = Offset(screw.dx, BackBoxLayout.wireLand);
    return Path()
      ..moveTo(from.dx, from.dy)
      ..cubicTo(from.dx, from.dy + 60, land.dx, from.dy + 90, land.dx, land.dy);
  }

  void _wire(Canvas canvas, Offset from, Offset screw, WireRole role) {
    final path = wirePath(from, screw);
    final (edge, fill) = switch (role) {
      WireRole.phase => (CloseUpColors.phaseEdge, WallColors.phase),
      WireRole.neutral => (CloseUpColors.neutralEdge, WallColors.neutral),
    };
    canvas
      ..drawPath(path, _stroke(edge, BackBoxLayout.wireEdge))
      ..drawPath(path, _stroke(fill, BackBoxLayout.wireWidth))
      ..drawLine(
        Offset(screw.dx, BackBoxLayout.wireLand),
        screw,
        _stroke(CloseUpColors.copper, BackBoxLayout.copperWidth),
      );
  }

  void _loose(Canvas canvas) {
    final path = wirePath(
      BackBoxLayout.entry + const Offset(14, 2),
      BackBoxLayout.looseEnd,
    );
    canvas
      ..drawPath(path, _stroke(CloseUpColors.phaseEdge, BackBoxLayout.wireEdge))
      ..drawPath(path, _stroke(WallColors.phase, BackBoxLayout.wireWidth))
      ..drawCircle(
        BackBoxLayout.looseEnd,
        BackBoxLayout.fingerRadius * 1.8,
        Paint()..color = CloseUpColors.finger.withValues(alpha: 0.35),
      )
      ..drawCircle(
        BackBoxLayout.looseEnd,
        BackBoxLayout.fingerRadius,
        Paint()..color = CloseUpColors.finger,
      )
      ..drawCircle(
        BackBoxLayout.looseEnd,
        BackBoxLayout.fingerRadius,
        _stroke(OhmlyColors.dusk, 2),
      );
  }

  static Paint _stroke(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..color = c;

  @override
  bool shouldRepaint(BackBoxPainter old) =>
      old.screwCount != screwCount ||
      old.isSwitch != isSwitch ||
      old.carrying != carrying ||
      !_sameWires(old.wires, wires);

  static bool _sameWires(List<LandedWire> a, List<LandedWire> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
