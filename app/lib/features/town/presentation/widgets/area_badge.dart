import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/town.dart';
import 'svg_art.dart';

/// A chapter's marker on the town: a round badge with its number (a lock
/// while locked). The current chapter gets [CurrentAreaChip] instead.
class AreaBadge extends StatelessWidget {
  const AreaBadge({super.key, required this.area, required this.onEnter});

  final ChapterArea area;
  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    final name = AppStrings.areaNames[area.chapter]!;
    final status = switch (area.state) {
      AreaState.open => AppStrings.homesLit(
        area.solved,
        GameRules.levelsPerChapter,
      ),
      AreaState.locked => AppStrings.opensAfter(area.chapter),
      AreaState.comingSoon => AppStrings.comingSoon,
    };
    final lit = area.isOpen && area.bulbs > 0;
    return Semantics(
      button: area.isOpen,
      label: '${AppStrings.chapterBadge(area.chapter)} $name, $status',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: area.isOpen ? onEnter : null,
        child: Container(
          width: TownLook.badge,
          height: TownLook.badge,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: lit
                ? OhmlyColors.lamp
                : (area.isOpen ? TownColors.chip : TownColors.chipLocked),
            border: Border.all(
              color: area.isOpen ? OhmlyColors.lamp : TownColors.chipEdge,
            ),
          ),
          child: area.state == AreaState.locked
              ? const SvgArt(
                  AssetPaths.iconLock,
                  width: TownLook.lockIcon,
                  height: TownLook.lockIcon,
                )
              : Text(
                  '${area.chapter}',
                  style: TextStyle(
                    fontSize: TownLook.badgeFont,
                    fontWeight: FontWeight.w800,
                    color: lit
                        ? OhmlyColors.dusk
                        : (area.isOpen ? OhmlyColors.paper : TownColors.muted),
                  ),
                ),
        ),
      ),
    );
  }
}

/// The chapter the player is on (design canvas "Town"): a larger amber
/// badge with the area's name in a pill above it. How lit it is shows in
/// the sheet below the town.
class CurrentAreaChip extends StatelessWidget {
  const CurrentAreaChip({super.key, required this.area, required this.onEnter});

  final ChapterArea area;
  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    final name = AppStrings.areaNames[area.chapter]!;
    final lit = AppStrings.homesLit(area.solved, GameRules.levelsPerChapter);
    return Semantics(
      button: true,
      label:
          '${AppStrings.chapterBadge(area.chapter)} $name, $lit, '
          '${AppStrings.tapToEnter}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onEnter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: TownLook.chipGap,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: TownLook.chipPadH,
                vertical: TownLook.chipPadV,
              ),
              decoration: BoxDecoration(
                color: OhmlyColors.lamp,
                borderRadius: BorderRadius.circular(TownLook.chipRadius),
                boxShadow: const [
                  BoxShadow(
                    color: StreetColors.shadow,
                    blurRadius: TownLook.chipShadow,
                    offset: Offset(0, TownLook.chipShadow / 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: TownLook.chipGap,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: TownLook.chipFont,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                      color: OhmlyColors.dusk,
                    ),
                  ),
                  const SvgArt(
                    AssetPaths.iconChevron,
                    width: TownLook.lockIcon,
                    height: TownLook.lockIcon,
                  ),
                ],
              ),
            ),
            Container(
              width: TownLook.badgeCurrent,
              height: TownLook.badgeCurrent,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: OhmlyColors.lamp,
                border: Border.all(
                  color: OhmlyColors.white,
                  width: TownLook.badgeCurrentEdge,
                ),
              ),
              child: Text(
                '${area.chapter}',
                style: const TextStyle(
                  fontSize: TownLook.badgeFontCurrent,
                  fontWeight: FontWeight.w800,
                  color: OhmlyColors.dusk,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
