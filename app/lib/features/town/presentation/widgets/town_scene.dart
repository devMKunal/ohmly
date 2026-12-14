import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../domain/entities/town.dart';
import '../art/town_layout.dart';
import 'area_badge.dart';
import 'area_reveal.dart';
import 'svg_art.dart';
import 'town_light.dart';
import 'town_lights.dart';

/// The isometric town (design canvas "Town"), drawn at its design size:
/// the ground, then each chapter's plot back to front with its lit art
/// faded in by the bulbs earned there, the moving lights, and a badge per
/// chapter. Tapping an open plot or its badge enters its street.
class TownScene extends StatelessWidget {
  const TownScene({
    super.key,
    required this.town,
    required this.onEnter,
    this.revealing,
  });

  final Town town;

  /// A chapter just opened by a finale: a glow pulses on its plot.
  final int? revealing;
  final ValueChanged<int> onEnter;

  @override
  Widget build(BuildContext context) {
    final current = town.current.chapter;
    return SizedBox(
      width: TownLayout.width,
      height: TownLayout.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(child: SvgArt(AssetPaths.townGround)),
          for (final chapter in TownLayout.paintOrder) ...[
            Positioned.fill(
              child: SvgArt(AssetPaths.townArea(chapter, lit: false)),
            ),
            if (areaLight(town.area(chapter)) case final light when light > 0)
              Positioned.fill(
                key: ValueKey('town-lit-$chapter'),
                child: Opacity(
                  opacity: light,
                  child: SvgArt(AssetPaths.townArea(chapter, lit: true)),
                ),
              ),
          ],
          Positioned.fill(child: TownLights(town: town)),
          if (revealing case final chapter?)
            Positioned(
              left: TownLayout.plotCentre(chapter).x,
              top: TownLayout.plotCentre(chapter).y,
              child: const FractionalTranslation(
                translation: Offset(-0.5, -0.5),
                child: AreaRevealGlow(key: ValueKey('town-reveal-glow')),
              ),
            ),
          Positioned.fill(
            child: GestureDetector(
              key: const ValueKey('town-ground'),
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (d) {
                final chapter = TownLayout.chapterAt(
                  ArtPoint(d.localPosition.dx, d.localPosition.dy),
                );
                if (chapter != null && town.area(chapter).isOpen) {
                  onEnter(chapter);
                }
              },
            ),
          ),
          for (final chapter in TownLayout.paintOrder)
            if (chapter != current)
              _Anchored(
                chapter: chapter,
                child: AreaBadge(
                  key: ValueKey('town-area-$chapter'),
                  area: town.area(chapter),
                  onEnter: () => onEnter(chapter),
                ),
              ),
          // Last, so it sits over any badge it overlaps.
          _Anchored(
            chapter: current,
            child: CurrentAreaChip(
              key: ValueKey('town-area-$current'),
              area: town.area(current),
              onEnter: () => onEnter(current),
            ),
          ),
        ],
      ),
    );
  }
}

/// Centres [child] over its chapter's label point, sitting on top of it.
class _Anchored extends StatelessWidget {
  const _Anchored({required this.chapter, required this.child});

  final int chapter;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = TownLayout.labelAnchor(chapter);
    return Positioned(
      left: p.x,
      top: p.y,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -1),
        child: child,
      ),
    );
  }
}
