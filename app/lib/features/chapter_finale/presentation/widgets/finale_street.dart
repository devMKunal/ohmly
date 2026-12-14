import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../town/domain/entities/town.dart';
import '../../../town/presentation/art/town_layout.dart';
import '../../../town/presentation/widgets/street_home_art.dart';
import '../../../town/presentation/widgets/street_road_painter.dart';
import '../../../town/presentation/widgets/svg_art.dart';

/// The finished chapter's street at its design size, every home lit by its
/// saved bulbs and the whole road lit, with no markers or cards: the
/// picture the finale celebrates.
class FinaleStreet extends StatelessWidget {
  const FinaleStreet({super.key, required this.area});

  final ChapterArea area;

  @override
  Widget build(BuildContext context) {
    final homes = area.homes;
    final lights = [
      for (final h in homes)
        (
          porch: h.bulbs.solved,
          ground: h.bulbs.withinPar,
          first: h.bulbs.noHints,
        ),
    ];
    return SizedBox(
      width: StreetLayout.width,
      height: StreetLayout.height,
      child: Stack(
        children: [
          const Positioned.fill(child: SvgArt(AssetPaths.streetBackdrop)),
          Positioned.fill(
            child: CustomPaint(
              painter: StreetRoadPainter(
                litTo: homes.length,
                warmPaths: {for (var k = 0; k < homes.length; k++) k},
              ),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: HomeGlowPainter([
                for (var k = 0; k < homes.length; k++) (k, lights[k]),
              ]),
            ),
          ),
          for (var k = 0; k < homes.length; k++)
            Positioned(
              left: StreetLayout.homeOrigin(k).x,
              top: StreetLayout.homeOrigin(k).y,
              child: StreetHomeArt(lights: lights[k]),
            ),
        ],
      ),
    );
  }
}
