import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_theme.dart';
import 'walk_timeline.dart';

/// The walker from the design canvas (WireA2): dark hair, orange kurta,
/// grey trousers. Drawn in design units with the feet at the origin,
/// facing right, y up negative; the canvas is scaled and mirrored to the
/// scene. Legs swing with [stride], one arm reaches for a switch, and
/// both rise in a shrug at a failing step.
class WalkerPainter extends CustomPainter {
  const WalkerPainter({
    required this.pose,
    required this.poseProgress,
    required this.stride,
    required this.facing,
    required this.perUnit,
    this.target,
  });

  final WalkerPose pose;
  final double poseProgress;

  /// Metres walked; one leg cycle every [AppSizes.walkStride].
  final double stride;

  /// 1 right, -1 left.
  final int facing;

  /// Logical pixels per design unit.
  final double perUnit;

  /// The switch reached for, in design units from the feet (x forward).
  final Offset? target;

  // Body parts in design units, from the canvas figure with its feet
  // centred on the origin.
  static const _hip = Offset(0, -67);
  static const _thigh = 37.7;
  static const _shin = 29.8;
  static const _swing = 0.48;
  static const _shoulderFront = Offset(5, -100.5);
  static const _shoulderBack = Offset(-4, -100.5);
  static const _restElbowFront = Offset(14, -80);
  static const _restHandFront = Offset(20, -83);
  static const _restElbowBack = Offset(-10, -73);
  static const _restHandBack = Offset(-6, -57);
  static const _shrugElbowFront = Offset(17, -83);
  static const _shrugHandFront = Offset(27, -99);
  static const _shrugElbowBack = Offset(-15, -83);
  static const _shrugHandBack = Offset(-25, -99);
  static const _head = Offset(1, -122.6);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(perUnit * facing, perUnit);

    final walking = pose == WalkerPose.walk;
    final phase = walking ? 2 * math.pi * stride / AppSizes.walkStride : 0.0;
    final bob = walking ? -1.5 * math.sin(phase * 2).abs() : 0.0;
    final shrugK = pose == WalkerPose.shrug ? _ease(poseProgress * 3) : 0.0;
    canvas.translate(0, bob);

    _leg(canvas, -phase, const Offset(-3, 0), WalkerColors.trousersBack);
    _arm(
      canvas,
      _shoulderBack,
      Offset.lerp(_restElbowBack, _shrugElbowBack, shrugK)!,
      Offset.lerp(_restHandBack, _shrugHandBack, shrugK)!,
      WalkerColors.sleeveBack,
      walking ? -0.25 * math.sin(phase) : 0,
    );
    _leg(canvas, phase, const Offset(3, 0), WalkerColors.trousersFront);
    _body(canvas, shrugK);

    final reach = pose == WalkerPose.reach && target != null
        ? math.sin(math.pi * poseProgress)
        : 0.0;
    final (elbow, hand) = _frontArm(shrugK, reach);
    _arm(
      canvas,
      _shoulderFront,
      elbow,
      hand,
      WalkerColors.kurta,
      walking ? 0.25 * math.sin(phase) : 0,
    );
    canvas.restore();
  }

  (Offset, Offset) _frontArm(double shrugK, double reach) {
    var elbow = Offset.lerp(_restElbowFront, _shrugElbowFront, shrugK)!;
    var hand = Offset.lerp(_restHandFront, _shrugHandFront, shrugK)!;
    if (reach > 0) {
      final toward = target! - _shoulderFront;
      final d = math.min(toward.distance, AppSizes.walkerReach);
      final tip = _shoulderFront + Offset.fromDirection(toward.direction, d);
      elbow = Offset.lerp(
        elbow,
        Offset.lerp(_shoulderFront, tip, 0.5)!,
        reach,
      )!;
      hand = Offset.lerp(hand, tip, reach)!;
    }
    return (elbow, hand);
  }

  /// One leg: thigh swings by [phase], the shin trails a little; the
  /// shoe sits flat at the ankle.
  void _leg(Canvas canvas, double phase, Offset hipShift, Color colour) {
    final hip = _hip + hipShift;
    final a = _swing * math.sin(phase);
    final knee = hip + Offset(_thigh * math.sin(a), _thigh * math.cos(a));
    final s = a * 0.3 - 0.15 * (1 - math.cos(phase)) / 2;
    final ankle = knee + Offset(_shin * math.sin(s), _shin * math.cos(s));
    canvas.drawPath(
      Path()
        ..moveTo(hip.dx, hip.dy)
        ..lineTo(knee.dx, knee.dy)
        ..lineTo(ankle.dx, ankle.dy),
      _stroke(colour, 12),
    );
    canvas.drawPath(
      Path()
        ..moveTo(ankle.dx - 6, ankle.dy + 4)
        ..relativeLineTo(16, 0)
        ..relativeLineTo(0, -4)
        ..relativeLineTo(-13, 0)
        ..close(),
      Paint()..color = WalkerColors.shoe,
    );
  }

  void _arm(
    Canvas canvas,
    Offset shoulder,
    Offset elbow,
    Offset hand,
    Color sleeve,
    double swing,
  ) {
    Offset turn(Offset p) {
      final v = p - shoulder;
      return shoulder +
          Offset(
            v.dx * math.cos(swing) - v.dy * math.sin(swing),
            v.dx * math.sin(swing) + v.dy * math.cos(swing),
          );
    }

    final e = turn(elbow), h = turn(hand);
    canvas
      ..drawPath(
        Path()
          ..moveTo(shoulder.dx, shoulder.dy)
          ..lineTo(e.dx, e.dy),
        _stroke(sleeve, 9),
      )
      ..drawPath(
        Path()
          ..moveTo(e.dx, e.dy)
          ..lineTo(h.dx, h.dy),
        _stroke(WalkerColors.skin, 6.5),
      );
  }

  void _body(Canvas canvas, double shrugK) {
    final lift = -3 * shrugK;
    canvas
      ..drawPath(
        Path()
          ..moveTo(-13, -106.5 + lift)
          ..quadraticBezierTo(0, -112.5 + lift, 12, -106.5 + lift)
          ..lineTo(15, -47)
          ..quadraticBezierTo(0, -43, -15, -47)
          ..close(),
        Paint()..color = WalkerColors.kurta,
      )
      ..drawLine(
        Offset(2, -106.5 + lift),
        Offset(2, -86.5 + lift),
        _stroke(WalkerColors.sleeveBack, 1.5),
      )
      ..drawRect(
        const Rect.fromLTWH(-3.5, -115.6, 8, 9),
        Paint()..color = WalkerColors.skin,
      );

    // The head drops a little in the shrug.
    canvas
      ..save()
      ..translate(_head.dx, _head.dy + 2 * shrugK)
      ..rotate(0.15 * shrugK)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: 16.4, height: 19.2),
        Paint()..color = WalkerColors.skin,
      )
      ..drawPath(
        Path()
          ..moveTo(-9, -1)
          ..quadraticBezierTo(-9, -12, 1, -11)
          ..quadraticBezierTo(9, -10, 8, -4)
          ..quadraticBezierTo(1, -7, -4, -3)
          ..quadraticBezierTo(-5, 5, -8, 5)
          ..close(),
        Paint()..color = WalkerColors.hair,
      )
      ..drawCircle(const Offset(4.5, -1), 1, Paint()..color = WalkerColors.hair)
      ..drawPath(
        Path()
          ..moveTo(8, 1)
          ..relativeLineTo(1.8, 2)
          ..relativeLineTo(-2, 0.6),
        Paint()..color = WalkerColors.skin,
      )
      ..restore();
  }

  static Paint _stroke(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = c;

  /// Eases 0..1 in and holds at 1.
  static double _ease(double k) {
    final c = k.clamp(0.0, 1.0);
    return c * c * (3 - 2 * c);
  }

  @override
  bool shouldRepaint(WalkerPainter old) =>
      old.pose != pose ||
      old.poseProgress != poseProgress ||
      old.stride != stride ||
      old.facing != facing ||
      old.perUnit != perUnit ||
      old.target != target;
}
