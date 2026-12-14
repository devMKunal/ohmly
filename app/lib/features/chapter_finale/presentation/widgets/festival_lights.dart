import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';

/// A string of festival lights (toran) across the sky and sparks falling
/// through it, for the chapter finale. The sparks fall once and settle;
/// with animations turned off they show at rest.
class FestivalLights extends StatefulWidget {
  const FestivalLights({super.key, required this.seed});

  /// Fixes where the sparks fall, so the same chapter looks the same.
  final int seed;

  @override
  State<FestivalLights> createState() => _FestivalLightsState();
}

class _FestivalLightsState extends State<FestivalLights>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.finaleSparks,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: FestivalPainter(seed: widget.seed, t: _controller),
        size: Size.infinite,
      ),
    ),
  );
}

/// Paints the toran and the sparks at progress [t] (0 = start, 1 = rest).
class FestivalPainter extends CustomPainter {
  FestivalPainter({required this.seed, required this.t}) : super(repaint: t);

  final int seed;
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    _toran(canvas, size);
    _sparks(canvas, size);
  }

  void _toran(Canvas canvas, Size size) {
    const n = AppSizes.toranBulbs;
    final top = size.height * AppSizes.toranTop;
    final sag = size.height * AppSizes.toranSag;
    Offset at(int i) {
      final x = size.width * (i + 0.5) / n;
      return Offset(x, top + math.sin(i / (n - 1) * math.pi) * sag);
    }

    final string = Path()..moveTo(0, top);
    for (var i = 0; i < n; i++) {
      string.lineTo(at(i).dx, at(i).dy);
    }
    string.lineTo(size.width, top);
    canvas.drawPath(
      string,
      Paint()
        ..color = FinaleColors.string
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSizes.toranString,
    );
    for (var i = 0; i < n; i++) {
      final colour = FinaleColors.lights[i % FinaleColors.lights.length];
      final c = at(i) + const Offset(0, AppSizes.toranBulb);
      canvas
        ..drawCircle(
          c,
          AppSizes.toranBulb,
          Paint()
            ..color = colour.withValues(alpha: FinaleColors.halo)
            ..maskFilter = const MaskFilter.blur(
              BlurStyle.normal,
              AppSizes.toranGlow,
            ),
        )
        ..drawOval(
          Rect.fromCenter(
            center: c,
            width: AppSizes.toranBulb,
            height: AppSizes.toranBulb * AppSizes.toranBulbAspect,
          ),
          Paint()..color = colour,
        );
    }
  }

  void _sparks(Canvas canvas, Size size) {
    final rng = math.Random(seed);
    final p = Curves.easeOut.transform(t.value);
    for (var i = 0; i < AppSizes.finaleSparkCount; i++) {
      final x = rng.nextDouble() * size.width;
      final restY = rng.nextDouble() * size.height * AppSizes.finaleSparkBand;
      final turn = rng.nextDouble() * math.pi;
      final w = AppSizes.finaleSpark * (0.5 + rng.nextDouble() * 0.5);
      final colour = FinaleColors.sparks[i % FinaleColors.sparks.length];
      // Each spark drops from above the screen to its resting place.
      final drop = size.height * AppSizes.finaleSparkDrop;
      final y = -drop + (restY + drop) * p;
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(turn + p * math.pi)
        ..drawRect(
          Rect.fromCenter(center: Offset.zero, width: w, height: w * 2),
          Paint()..color = colour.withValues(alpha: FinaleColors.spark),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(FestivalPainter old) => old.seed != seed;
}
