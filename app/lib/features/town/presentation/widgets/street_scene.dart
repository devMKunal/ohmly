import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/town.dart';
import '../art/town_layout.dart';
import 'bulb_arrival.dart';
import 'street_home_art.dart';
import 'street_road_painter.dart';
import 'svg_art.dart';

/// A chapter's street (design canvas "Street") at its design size: the
/// road, 8 homes lit by their saved bulbs, a numbered marker per home, the
/// header and the next-home card. When [arriving] names a level, its
/// bulbs fly into its home first.
class StreetScene extends StatelessWidget {
  const StreetScene({
    super.key,
    required this.area,
    required this.onPlay,
    required this.onBack,
    required this.onArrived,
    this.arriving,
    this.height = StreetLayout.height,
    this.insets = EdgeInsets.zero,
  });

  final ChapterArea area;

  /// The scene's height in design units: at least [StreetLayout.height].
  /// A taller screen gets more sky above the street, so the scene fills it.
  final double height;

  /// The system bars, in design units: the header and the card stay clear
  /// of them while the art runs underneath.
  final EdgeInsets insets;
  final String? arriving;
  final ValueChanged<String> onPlay;
  final VoidCallback onBack;
  final VoidCallback onArrived;

  @override
  Widget build(BuildContext context) {
    final k = area.homes.indexWhere((h) => h.level?.id == arriving);
    final scene = k < 0
        ? _street(context, null, 0)
        : BulbArrival(
            key: ValueKey('arrival-$arriving'),
            targets: _targets(k, area.homes[k]),
            onDone: onArrived,
            builder: (context, landed) => _street(context, k, landed),
          );
    return SizedBox(
      width: StreetLayout.width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(child: ColoredBox(color: StreetColors.skyTop)),
          Positioned(
            left: 0,
            right: 0,
            // Lifted clear of the navigation bar when there is room.
            bottom: math.min(insets.bottom, height - StreetLayout.height),
            height: StreetLayout.height,
            child: scene,
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Padding(
              padding: EdgeInsets.only(top: insets.top),
              child: _StreetHeader(area: area, onBack: onBack),
            ),
          ),
          Positioned(
            left: TownLook.cardInset,
            right: TownLook.cardInset,
            bottom: TownLook.cardBottom + insets.bottom,
            child: _NextHomeCard(area: area, onPlay: onPlay, onBack: onBack),
          ),
        ],
      ),
    );
  }

  /// Where each earned bulb of home [k] lands, porch first.
  static List<ArtPoint> _targets(int k, StreetHome home) => [
    if (home.bulbs.solved) StreetLayout.inHome(k, StreetLayout.porchLight),
    if (home.bulbs.withinPar) StreetLayout.inHome(k, StreetLayout.groundLight),
    if (home.bulbs.noHints) StreetLayout.inHome(k, StreetLayout.firstLight),
  ];

  /// The lights of home [k]; the arriving home shows only bulbs landed.
  static HomeLights _lights(
    StreetHome home, {
    required bool arriving,
    int landed = 0,
  }) {
    final b = home.bulbs;
    if (!arriving) {
      return (porch: b.solved, ground: b.withinPar, first: b.noHints);
    }
    var left = landed;
    bool take(bool lit) => lit && left-- > 0;
    return (
      porch: take(b.solved),
      ground: take(b.withinPar),
      first: take(b.noHints),
    );
  }

  Widget _street(BuildContext context, int? arrivingAt, int landed) {
    final homes = area.homes;
    final next = area.next;
    final nextIndex = next == null ? homes.length : homes.indexOf(next);
    final lights = [
      for (var k = 0; k < homes.length; k++)
        _lights(homes[k], arriving: k == arrivingAt, landed: landed),
    ];
    // The road is lit up to the next home, or just past the furthest
    // solved one if that is further up.
    final lastSolved = homes.lastIndexWhere((h) => h.solved);
    final litTo = nextIndex > lastSolved ? nextIndex : lastSolved + 1;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(child: SvgArt(AssetPaths.streetBackdrop)),
        Positioned.fill(
          child: CustomPaint(
            painter: StreetRoadPainter(
              litTo: litTo,
              warmPaths: {
                for (var k = 0; k < homes.length; k++)
                  if (lights[k].porch || k == nextIndex) k,
              },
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
        for (var k = 0; k < homes.length; k++) ...[
          _at(
            StreetLayout.homeOrigin(k),
            Opacity(
              opacity: homes[k].playable ? 1 : TownLook.soonOpacity,
              child: StreetHomeArt(
                key: ValueKey('home-${k + 1}'),
                lights: lights[k],
                // Outlines show where the lights go, on a home still dark.
                isNext: k == nextIndex && lights[k] == noLights,
              ),
            ),
          ),
          _at(
            StreetLayout.plaque(k),
            _Plaque(
              label: '${area.chapter}-${k + 1}',
              next: k == nextIndex,
              lit: lights[k].porch,
            ),
          ),
        ],
        for (var k = 0; k < homes.length; k++)
          _centred(
            StreetLayout.node(k),
            _HomeMarker(
              key: ValueKey('street-node-${k + 1}'),
              home: homes[k],
              chapter: area.chapter,
              isNext: k == nextIndex,
              isLast: k == homes.length - 1,
              onPlay: onPlay,
            ),
          ),
        _centred(StreetLayout.concept, const _ConceptMarker()),
        Positioned(
          left: StreetLayout.concept.x - TownLook.conceptLabelWidth / 2,
          bottom:
              StreetLayout.height -
              StreetLayout.concept.y +
              StreetLayout.conceptRadius +
              TownLook.conceptLabelGap,
          width: TownLook.conceptLabelWidth,
          child: Text(
            AppStrings.conceptAfter(area.chapter),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: TownLook.conceptFont,
              height: 1.2,
              color: StreetColors.muted,
            ),
          ),
        ),
      ],
    );
  }

  static Widget _at(ArtPoint p, Widget child) =>
      Positioned(left: p.x, top: p.y, child: child);

  static Widget _centred(ArtPoint p, Widget child) => Positioned(
    left: p.x,
    top: p.y,
    child: FractionalTranslation(
      translation: const Offset(-0.5, -0.5),
      child: child,
    ),
  );
}

class _Plaque extends StatelessWidget {
  const _Plaque({required this.label, required this.next, required this.lit});

  final String label;
  final bool next;
  final bool lit;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: StreetLayout.plaqueWidth,
      height: StreetLayout.plaqueHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: next
            ? OhmlyColors.lamp
            : (lit ? StreetColors.plaque : StreetColors.plaqueDim),
        borderRadius: BorderRadius.circular(TownLook.plaqueRadius),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: TownLook.plaqueFont,
          fontWeight: FontWeight.w700,
          height: 1,
          color: next
              ? OhmlyColors.dusk
              : (lit ? OhmlyColors.paper : StreetColors.plaqueDimText),
        ),
      ),
    ),
  );
}

/// The numbered marker on the road in front of a home; tap to play it.
class _HomeMarker extends StatelessWidget {
  const _HomeMarker({
    super.key,
    required this.home,
    required this.chapter,
    required this.isNext,
    required this.isLast,
    required this.onPlay,
  });

  final StreetHome home;
  final int chapter;
  final bool isNext;
  final bool isLast;
  final ValueChanged<String> onPlay;

  @override
  Widget build(BuildContext context) {
    final r = isNext
        ? StreetLayout.nodeRadiusNext
        : (isLast ? StreetLayout.nodeRadiusLast : StreetLayout.nodeRadius);
    final solved = home.solved;
    final level = home.level;
    final label = '$chapter-${home.number}';
    return Semantics(
      button: level != null,
      label: level == null
          ? '$label ${AppStrings.homeNotBuilt}'
          : AppStrings.homeLabel(label, level.title, home.bulbs.count),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: level == null ? null : () => onPlay(level.id),
        child: SizedBox.square(
          // Never smaller than a finger.
          dimension: AppSizes.minTapTarget,
          child: Center(
            child: Container(
              width: r * 2,
              height: r * 2,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: solved
                    ? OhmlyColors.lamp
                    : (isNext ? OhmlyColors.white : StreetColors.node),
                border: Border.all(
                  color: isNext
                      ? OhmlyColors.lamp
                      : (solved
                            ? StreetColors.nodeSolvedEdge
                            : StreetColors.nodeEdge),
                  width: isNext ? TownLook.nodeEdgeNext : TownLook.nodeEdge,
                ),
              ),
              child: Text(
                '${home.number}',
                style: TextStyle(
                  fontSize: isNext ? TownLook.nodeFontNext : TownLook.nodeFont,
                  fontWeight: FontWeight.w800,
                  height: 1,
                  color: solved || isNext
                      ? OhmlyColors.dusk
                      : StreetColors.nodeText,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The concept card's place at the top of the road (opens with the
/// chapter's Challenge level, when the Notebook lands).
class _ConceptMarker extends StatelessWidget {
  const _ConceptMarker();

  @override
  Widget build(BuildContext context) => Container(
    width: StreetLayout.conceptRadius * 2,
    height: StreetLayout.conceptRadius * 2,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: StreetColors.book,
      border: Border.all(color: StreetColors.bookEdge, width: 2),
    ),
    child: SvgArt(
      AssetPaths.iconBook,
      width: TownLook.conceptIcon.width,
      height: TownLook.conceptIcon.height,
    ),
  );
}

class _StreetHeader extends StatelessWidget {
  const _StreetHeader({required this.area, required this.onBack});

  final ChapterArea area;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.gutter,
        vertical: TownLook.chipPadH,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [TownLook.headerFade, 1],
          colors: [TownColors.night, TownColors.nightClear],
        ),
      ),
      child: Row(
        spacing: TownLook.chipPadH,
        children: [
          _BackButton(onPressed: onBack),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.chapterCaption(area.chapter).toUpperCase(),
                  style: const TextStyle(
                    fontSize: TownLook.captionFont,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                    color: OhmlyColors.lamp,
                  ),
                ),
                Text(
                  AppStrings.areaNames[area.chapter]!,
                  style: const TextStyle(
                    fontSize: TownLook.titleFont,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                    color: OhmlyColors.paper,
                  ),
                ),
                Text(
                  AppStrings.chapterTitles[area.chapter]!,
                  style: const TextStyle(
                    fontSize: TownLook.captionFont,
                    color: StreetColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Text.rich(
            TextSpan(
              text: '${area.bulbs}/${ChapterArea.maxBulbs}\n',
              style: const TextStyle(
                fontSize: TownLook.titleFont - 1,
                fontWeight: FontWeight.w800,
                color: OhmlyColors.paper,
              ),
              children: const [
                TextSpan(
                  text: AppStrings.bulbsWord,
                  style: TextStyle(
                    fontSize: TownLook.captionFont,
                    fontWeight: FontWeight.w400,
                    color: StreetColors.muted,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.right,
            style: const TextStyle(height: 1.2),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppStrings.backToTown,
    excludeSemantics: true,
    child: Material(
      color: StreetColors.node,
      borderRadius: BorderRadius.circular(TownLook.chipRadius),
      child: InkWell(
        key: const ValueKey('street-back'),
        borderRadius: BorderRadius.circular(TownLook.chipRadius),
        onTap: onPressed,
        child: const SizedBox.square(
          dimension: TownLook.headerButton,
          child: Center(
            child: SvgArt(
              AssetPaths.iconBack,
              width: TownLook.backIcon,
              height: TownLook.backIcon,
            ),
          ),
        ),
      ),
    ),
  );
}

/// The card at the bottom: the next home to light, and Play.
class _NextHomeCard extends StatelessWidget {
  const _NextHomeCard({
    required this.area,
    required this.onPlay,
    required this.onBack,
  });

  final ChapterArea area;
  final ValueChanged<String> onPlay;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final level = area.next?.level;
    return Container(
      padding: const EdgeInsets.all(TownLook.cardInset),
      decoration: BoxDecoration(
        color: OhmlyColors.paper,
        borderRadius: BorderRadius.circular(TownLook.cardRadius),
        boxShadow: const [
          BoxShadow(
            color: StreetColors.shadow,
            blurRadius: TownLook.cardShadow,
            offset: Offset(0, TownLook.cardShadow / 2),
          ),
        ],
      ),
      child: Row(
        spacing: TownLook.cardInset,
        children: [
          Expanded(
            child: level == null
                ? Text(
                    area.playable < area.homes.length
                        ? AppStrings.streetBuiltLit
                        : AppStrings.streetAllLit,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: OhmlyColors.dusk,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        AppStrings.nextHome,
                        style: TextStyle(
                          fontSize: TownLook.captionFont,
                          color: StreetColors.cardCaption,
                        ),
                      ),
                      Text(
                        '${level.place.label} ${level.title}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: TownLook.continueFont,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          color: OhmlyColors.dusk,
                        ),
                      ),
                    ],
                  ),
          ),
          FilledButton(
            key: const ValueKey('street-play'),
            style: FilledButton.styleFrom(
              backgroundColor: OhmlyColors.lamp,
              foregroundColor: OhmlyColors.dusk,
              minimumSize: const Size(0, TownLook.playHeight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(TownLook.buttonRadius - 2),
              ),
              textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: TownLook.continueFont,
                fontWeight: FontWeight.w800,
              ),
            ),
            onPressed: level == null ? onBack : () => onPlay(level.id),
            child: Text(
              level == null ? AppStrings.backToTown : AppStrings.play,
            ),
          ),
        ],
      ),
    );
  }
}
