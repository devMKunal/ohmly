import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/app_theme.dart';
import '../art/town_layout.dart';
import 'svg_art.dart';

/// Which of a home's 3 lights are on: porch (solved), ground floor
/// (within par), first floor (no hints).
typedef HomeLights = ({bool porch, bool ground, bool first});

const HomeLights noLights = (porch: false, ground: false, first: false);

/// A two-storey home (design canvas "Street", "HouseLights"): the dark
/// home with one art layer per light faded in over it, and the next
/// level's dashed outlines.
class StreetHomeArt extends StatelessWidget {
  const StreetHomeArt({super.key, required this.lights, this.isNext = false});

  final HomeLights lights;
  final bool isNext;

  static const width = StreetLayout.homeArtWidth * StreetLayout.homeScale;
  static const height = StreetLayout.homeArtHeight * StreetLayout.homeScale;

  @override
  Widget build(BuildContext context) {
    Widget layer(String asset, bool on) => AnimatedOpacity(
      opacity: on ? 1 : 0,
      duration: AppDurations.bulbClickOn,
      child: SvgArt(asset, width: width, height: height),
    );
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          const SvgArt(AssetPaths.homeDark, width: width, height: height),
          layer(AssetPaths.homePorch, lights.porch),
          layer(AssetPaths.homeGround, lights.ground),
          layer(AssetPaths.homeFirst, lights.first),
          if (isNext)
            const SvgArt(AssetPaths.homeNext, width: width, height: height),
        ],
      ),
    );
  }
}

/// Warm light spilling round the lit parts of each home, behind the homes.
class HomeGlowPainter extends CustomPainter {
  const HomeGlowPainter(this.homes);

  /// Each home's index on the street and its lights.
  final List<(int, HomeLights)> homes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(
      size.width / StreetLayout.width,
      size.height / StreetLayout.height,
    );
    for (final (k, lights) in homes) {
      if (lights.first) _oval(canvas, k, StreetLayout.firstLight);
      if (lights.ground) _oval(canvas, k, StreetLayout.groundLight);
      if (lights.porch) {
        final p = StreetLayout.inHome(k, StreetLayout.porchLight);
        _glow(
          canvas,
          Rect.fromCircle(
            center: Offset(p.x, p.y),
            radius: TownLook.porchGlowRadius,
          ),
        );
      }
    }
  }

  void _oval(Canvas canvas, int k, ArtPoint at) {
    final p = StreetLayout.inHome(k, at);
    _glow(
      canvas,
      Rect.fromCenter(
        center: Offset(p.x, p.y),
        width: TownLook.homeGlowWidth * 2 * StreetLayout.homeScale,
        height: TownLook.homeGlowHeight * 2 * StreetLayout.homeScale,
      ),
    );
  }

  void _glow(Canvas canvas, Rect r) => canvas.drawOval(
    r,
    Paint()
      ..shader = RadialGradient(
        colors: [
          StreetColors.glow.withValues(alpha: TownLook.glowAlpha),
          StreetColors.glow.withValues(alpha: 0),
        ],
      ).createShader(r),
  );

  @override
  bool shouldRepaint(HomeGlowPainter old) => !_same(old.homes, homes);

  static bool _same(List<(int, HomeLights)> a, List<(int, HomeLights)> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
