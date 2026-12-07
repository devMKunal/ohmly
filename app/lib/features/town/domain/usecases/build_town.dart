import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../progress/domain/entities/level_progress.dart';
import '../entities/level_entry.dart';
import '../entities/town.dart';

/// Lays the levels out as the town's chapters and streets, and decides
/// which chapters are open.
///
/// Design doc, "Chapters unlock in order. A chapter opens when the
/// previous one has 6 of 8 levels solved, so a stuck student is never
/// blocked." While a chapter ships fewer than 8 levels, it asks for 6 or
/// all it has, whichever is fewer; a chapter with no levels yet never
/// blocks the ones after it. With all 72 levels this is exactly the rule.
class BuildTown {
  const BuildTown();

  Town call(List<LevelEntry> levels, Map<String, LevelProgress> progress) {
    final areas = <ChapterArea>[];
    var previousOpen = true;
    var previousNeeds = 0;
    var previousSolved = 0;
    for (var chapter = 1; chapter <= GameRules.chapters; chapter++) {
      final homes = [
        for (var n = 1; n <= GameRules.levelsPerChapter; n++)
          _home(chapter, n, levels, progress),
      ];
      final playable = homes.where((h) => h.playable).length;
      final unlocked = previousOpen && previousSolved >= previousNeeds;
      final area = ChapterArea(
        chapter: chapter,
        state: playable == 0
            ? AreaState.comingSoon
            : (unlocked ? AreaState.open : AreaState.locked),
        homes: homes,
        toUnlock: previousOpen && !unlocked
            ? previousNeeds - previousSolved
            : 0,
      );
      areas.add(area);
      // An empty chapter passes on whether the one before it was open.
      previousOpen = unlocked;
      previousNeeds = playable < GameRules.levelsToUnlockNextChapter
          ? playable
          : GameRules.levelsToUnlockNextChapter;
      previousSolved = area.solved;
    }
    return Town(areas);
  }

  StreetHome _home(
    int chapter,
    int number,
    List<LevelEntry> levels,
    Map<String, LevelProgress> progress,
  ) {
    final level = levels
        .where((l) => l.place.chapter == chapter && l.place.number == number)
        .firstOrNull;
    return StreetHome(
      number: number,
      level: level,
      bulbs: level == null
          ? Bulbs.none
          : (progress[level.id]?.bulbs ?? Bulbs.none),
    );
  }
}
