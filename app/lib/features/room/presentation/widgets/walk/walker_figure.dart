import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/app_constants.dart';
import 'walk_timeline.dart';
import 'walker_painter.dart';

/// The walker placed on the scene: [frame]'s feet land on their scene
/// point, scaled with the art (1 design unit = 1 cm).
class WalkerFigure extends StatelessWidget {
  const WalkerFigure({
    super.key,
    required this.frame,
    required this.at,
    required this.perMetre,
  });

  final WalkFrame frame;
  final Offset Function(LanePoint) at;
  final double perMetre;

  @override
  Widget build(BuildContext context) {
    final feet = at(frame.feet);
    final target = switch (frame.target) {
      null => null,
      final t => Offset(
        (t.x - frame.feet.x) * AppSizes.sceneUnitsPerMetre * frame.facing,
        -(t.y - frame.feet.y) * AppSizes.sceneUnitsPerMetre,
      ),
    };
    return Stack(
      children: [
        Positioned(
          key: const ValueKey('walker'),
          left: feet.dx,
          top: feet.dy,
          child: CustomPaint(
            painter: WalkerPainter(
              pose: frame.pose,
              poseProgress: frame.poseProgress,
              stride: frame.stride,
              facing: frame.facing,
              perUnit: perMetre / AppSizes.sceneUnitsPerMetre,
              target: target,
            ),
          ),
        ),
      ],
    );
  }
}
