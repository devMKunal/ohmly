import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../town/presentation/widgets/street_home_art.dart';
import '../../../domain/entities/chapter_progress.dart';

/// The chapter's street of homes on the pass screen (Dev, Dec 8, option A
/// of "Chapter progress + chapter finale"): the 8 homes in a row, each lit
/// by its saved bulbs like on the street, this level's home a size bigger
/// with a warm glow. Homes not built yet stay faint.
class ChapterStrip extends StatelessWidget {
  const ChapterStrip({super.key, required this.progress});

  final ChapterProgress progress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final area = AppStrings.areaNames[progress.chapter] ?? '';
    final lit = AppStrings.homesLitOf(progress.lit, progress.homes.length);
    return Semantics(
      label: '$area, $lit',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: PassColors.strip,
          border: Border.all(color: PassColors.stripEdge),
          borderRadius: BorderRadius.circular(AppSizes.passStripRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.gutter * 0.75,
            AppSizes.gutter / 2,
            AppSizes.gutter * 0.75,
            AppSizes.gutter / 2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSizes.gutter / 2,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.chapterStrip(area, progress.chapter),
                      overflow: TextOverflow.ellipsis,
                      style: text.labelMedium?.copyWith(
                        color: PassColors.muted,
                      ),
                    ),
                  ),
                  Text(
                    lit,
                    style: text.labelMedium?.copyWith(
                      color: PassColors.caption,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height:
                    AppSizes.passStripHomeHeight *
                    AppSizes.passStripCurrentScale,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var k = 0; k < progress.homes.length; k++)
                      Flexible(
                        child: _Home(
                          key: ValueKey('strip-home-${k + 1}'),
                          bulbs: progress.homes[k],
                          current: k + 1 == progress.current,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home({super.key, required this.bulbs, required this.current});

  /// Null while the home's level is not built.
  final Bulbs? bulbs;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final b = bulbs;
    final art = FittedBox(
      child: StreetHomeArt(
        lights: b == null
            ? noLights
            : (porch: b.solved, ground: b.withinPar, first: b.noHints),
      ),
    );
    final home = SizedBox(
      height: AppSizes.passStripHomeHeight,
      width:
          AppSizes.passStripHomeHeight *
          StreetHomeArt.width /
          StreetHomeArt.height,
      child: b == null
          ? Opacity(opacity: TownLook.soonOpacity, child: art)
          : art,
    );
    if (!current) return home;
    // This level's home pops up a size as the screen opens.
    final instant = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: AppSizes.passStripCurrentScale),
      duration: instant ? Duration.zero : AppDurations.bulbClickOn,
      curve: Curves.easeOutBack,
      builder: (context, scale, child) => Transform.scale(
        scale: scale,
        alignment: Alignment.bottomCenter,
        child: child,
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: PassColors.currentGlow,
              blurRadius: AppSizes.gutter,
              spreadRadius: -AppSizes.gutter / 4,
            ),
          ],
        ),
        child: home,
      ),
    );
  }
}
