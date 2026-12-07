import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/town.dart';

/// The paper sheet under the town (design canvas "Town"): the current
/// chapter, a rail of all 9, Continue to the next level and a way into the
/// chapter's street.
class ChapterSheet extends StatelessWidget {
  const ChapterSheet({
    super.key,
    required this.town,
    required this.onPlay,
    required this.onEnter,
  });

  final Town town;
  final ValueChanged<String> onPlay;
  final ValueChanged<int> onEnter;

  @override
  Widget build(BuildContext context) {
    final area = town.current;
    final next = area.next;
    return Container(
      padding: const EdgeInsets.all(AppSizes.gutter),
      decoration: const BoxDecoration(
        color: OhmlyColors.paper,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(TownLook.sheetRadius),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.gutter * 0.75,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.chapterCaption(area.chapter).toUpperCase(),
                  style: const TextStyle(
                    fontSize: TownLook.sheetCaptionFont,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                    color: TownColors.sheetCaption,
                  ),
                ),
                Text(
                  AppStrings.chapterTitles[area.chapter]!,
                  style: const TextStyle(
                    fontSize: TownLook.sheetTitleFont,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    color: OhmlyColors.dusk,
                  ),
                ),
              ],
            ),
            ChapterRail(town: town, onEnter: onEnter),
            if (next?.level case final level?)
              _BigButton(
                key: const ValueKey('town-continue'),
                label: AppStrings.continueLevel(level.place.label, level.title),
                onPressed: () => onPlay(level.id),
              ),
            OutlinedButton(
              key: const ValueKey('town-walk-street'),
              style: OutlinedButton.styleFrom(
                foregroundColor: TownColors.sheetInk,
                backgroundColor: OhmlyColors.white,
                side: const BorderSide(color: TownColors.sheetEdge),
                minimumSize: const Size.fromHeight(AppSizes.minTapTarget),
                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: TownLook.sheetButtonFont,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(TownLook.buttonRadius),
                ),
              ),
              onPressed: () => onEnter(area.chapter),
              child: Text(
                '${AppStrings.walkTheStreet} · '
                '${AppStrings.areaNames[area.chapter]}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: OhmlyColors.lamp,
      foregroundColor: OhmlyColors.dusk,
      minimumSize: const Size.fromHeight(TownLook.continueHeight),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TownLook.buttonRadius),
      ),
      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        fontSize: TownLook.continueFont,
        height: 1.15,
        fontWeight: FontWeight.w800,
      ),
    ),
    onPressed: onPressed,
    child: Text(
      label,
      maxLines: 2,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

/// Nine dots, one per chapter: filled once passed, amber for the current
/// chapter, outlined while still ahead. Tapping an open chapter's dot
/// walks into its street. Screen readers skip the rail: the town's area
/// badges already say the same and open the same streets.
class ChapterRail extends StatelessWidget {
  const ChapterRail({super.key, required this.town, required this.onEnter});

  final Town town;
  final ValueChanged<int> onEnter;

  @override
  Widget build(BuildContext context) {
    final current = town.current.chapter;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final area in town.areas)
            // The tap area is the dot plus its gap, a full tap target tall.
            GestureDetector(
              key: ValueKey('rail-${area.chapter}'),
              behavior: HitTestBehavior.opaque,
              onTap: area.isOpen ? () => onEnter(area.chapter) : null,
              child: SizedBox(
                width: TownLook.railDot + TownLook.railGap,
                height: AppSizes.minTapTarget,
                child: Center(
                  child: _RailDot(
                    chapter: area.chapter,
                    kind: area.chapter == current
                        ? _Dot.current
                        : (area.isOpen && area.chapter < current
                              ? _Dot.passed
                              : _Dot.ahead),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

enum _Dot { passed, current, ahead }

class _RailDot extends StatelessWidget {
  const _RailDot({required this.chapter, required this.kind});

  final int chapter;
  final _Dot kind;

  @override
  Widget build(BuildContext context) {
    final (fill, text, edge) = switch (kind) {
      _Dot.passed => (
        TownColors.railOpen,
        OhmlyColors.paper,
        TownColors.railOpen,
      ),
      _Dot.current => (
        OhmlyColors.lamp,
        OhmlyColors.dusk,
        TownColors.railCurrentEdge,
      ),
      _Dot.ahead => (
        OhmlyColors.white,
        TownColors.railLockedText,
        TownColors.railLockedEdge,
      ),
    };
    return Container(
      width: TownLook.railDot,
      height: TownLook.railDot,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(color: edge, width: 1.5),
      ),
      child: Text(
        '$chapter',
        style: TextStyle(
          fontSize: TownLook.railFont,
          fontWeight: FontWeight.w700,
          color: text,
        ),
      ),
    );
  }
}
