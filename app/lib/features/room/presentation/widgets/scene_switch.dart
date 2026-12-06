import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';

/// The rocker on a scene switch plate (design canvas WireA2), drawn in the
/// plate's 36 x 36 design box. The pressed half is shaded: the top while
/// [on] is false (as in the design), the bottom once flipped.
class RockerPainter extends CustomPainter {
  const RockerPainter({required this.on});

  final bool on;

  /// Rocker, and its pressed half, in plate design units.
  static const rocker = Rect.fromLTWH(12, 6, 12, 16);
  static const pressedTop = Rect.fromLTWH(13, 7, 10, 7);
  static const pressedBottom = Rect.fromLTWH(13, 14, 10, 7);

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / AppSizes.sceneSwitchSize.width;
    Rect s(Rect r) =>
        Rect.fromLTWH(r.left * k, r.top * k, r.width * k, r.height * k);
    final body = RRect.fromRectAndRadius(s(rocker), Radius.circular(2 * k));
    canvas
      ..drawRRect(body, Paint()..color = SceneColors.rocker)
      ..drawRRect(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = k
          ..color = SceneColors.rockerLine,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          s(on ? pressedBottom : pressedTop),
          Radius.circular(k),
        ),
        Paint()..color = SceneColors.rockerPressed,
      );
  }

  @override
  bool shouldRepaint(RockerPainter old) => old.on != on;
}

/// A small dusk button beside a scene switch that flips it, so a tap on
/// the plate itself still opens the box. Its tap area is at least
/// [AppSizes.minTapTarget] whatever the scene's scale.
class SceneFlipButton extends StatelessWidget {
  const SceneFlipButton({
    super.key,
    required this.switchId,
    required this.on,
    required this.diameter,
    this.centre,
    required this.onFlip,
  });

  final String switchId;
  final bool on;

  /// Drawn size in logical pixels.
  final double diameter;

  /// Where the disc sits in the tap area; null centres it. The tap area is
  /// split with neighbours, so the disc need not be in its middle.
  final Offset? centre;
  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: on,
      label: '${AppStrings.flip} ${switchId.toUpperCase()}',
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('scene-flip-$switchId'),
        behavior: HitTestBehavior.opaque,
        onTap: onFlip,
        child: CustomSingleChildLayout(
          delegate: _DiscLayout(centre: centre, diameter: diameter),
          child: CustomPaint(painter: FlipButtonPainter(on: on)),
        ),
      ),
    );
  }
}

/// Puts the disc's centre on [centre] (the middle when null).
class _DiscLayout extends SingleChildLayoutDelegate {
  const _DiscLayout({required this.centre, required this.diameter});

  final Offset? centre;
  final double diameter;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tight(Size.square(diameter));

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      (centre ?? size.center(Offset.zero)) - childSize.center(Offset.zero);

  @override
  bool shouldRelayout(_DiscLayout old) =>
      old.centre != centre || old.diameter != diameter;
}

/// A dusk disc with a tiny rocker: amber on the pressed half once on.
class FlipButtonPainter extends CustomPainter {
  const FlipButtonPainter({required this.on});

  final bool on;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, r, Paint()..color = SceneColors.flipButton);
    final body = Rect.fromCenter(center: c, width: r * 0.7, height: r * 1.1);
    final half = on
        ? Rect.fromLTRB(body.left, body.center.dy, body.right, body.bottom)
        : Rect.fromLTRB(body.left, body.top, body.right, body.center.dy);
    final radius = Radius.circular(r * 0.12);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(half, radius),
        Paint()..color = on ? OhmlyColors.lamp : SceneColors.flipIdle,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(body, radius),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.12
          ..color = OhmlyColors.paper,
      );
  }

  @override
  bool shouldRepaint(FlipButtonPainter old) => old.on != on;
}
