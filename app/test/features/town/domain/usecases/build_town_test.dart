import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/constants/app_constants.dart';
import 'package:ohmly/features/progress/domain/entities/level_progress.dart';
import 'package:ohmly/features/town/domain/entities/town.dart';
import 'package:ohmly/features/town/domain/usecases/build_town.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

String id(int c, int l) =>
    'c${c.toString().padLeft(2, '0')}_l${l.toString().padLeft(2, '0')}';

void main() {
  const build = BuildTown();

  group('with all 72 levels', () {
    final all = [
      for (var c = 1; c <= GameRules.chapters; c++)
        for (var l = 1; l <= GameRules.levelsPerChapter; l++)
          levelEntry(id(c, l)),
    ];

    Map<String, LevelProgress> solved(int chapter, int count) => {
      for (var l = 1; l <= count; l++)
        id(chapter, l): progressFor(id(chapter, l)),
    };

    test('a fresh install opens chapter 1 only', () {
      final town = build(all, {});
      expect(town.areas, hasLength(GameRules.chapters));
      expect(town.area(1).state, AreaState.open);
      for (var c = 2; c <= 9; c++) {
        expect(town.area(c).state, AreaState.locked, reason: 'chapter $c');
      }
      expect(town.area(2).toUnlock, 6);
      // Chapter 3 waits on chapter 2 first, so it names no count.
      expect(town.area(3).toUnlock, 0);
    });

    test('5 of 8 solved keeps the next chapter shut', () {
      final town = build(all, solved(1, 5));
      expect(town.area(2).state, AreaState.locked);
      expect(town.area(2).toUnlock, 1);
    });

    test('6 of 8 solved opens the next chapter (design doc)', () {
      final town = build(all, solved(1, 6));
      expect(town.area(2).state, AreaState.open);
      expect(town.area(3).state, AreaState.locked);
    });

    test('only the solved bulb counts towards unlocking', () {
      final progress = {
        for (var l = 1; l <= 6; l++)
          id(1, l): progressFor(
            id(1, l),
            bulbs: l == 6
                ? Bulbs.none
                : const Bulbs(solved: true, withinPar: false, noHints: false),
          ),
      };
      expect(build(all, progress).area(2).state, AreaState.locked);
    });
  });

  group('while chapters are still being written', () {
    // The levels shipped today: chapter 1 has 4, chapters 6, 7 and 8 one.
    final today = [
      for (var l = 1; l <= 4; l++) levelEntry(id(1, l)),
      levelEntry(id(6, 4)),
      levelEntry(id(7, 1)),
      levelEntry(id(8, 1)),
    ];

    test('chapters with no levels are coming soon and never block', () {
      final town = build(today, {
        for (var l = 1; l <= 4; l++) id(1, l): progressFor(id(1, l)),
      });
      for (final c in [2, 3, 4, 5, 9]) {
        expect(town.area(c).state, AreaState.comingSoon, reason: 'ch $c');
      }
      expect(town.area(6).state, AreaState.open);
      // Chapter 6 has one level: solving it opens chapter 7.
      expect(town.area(7).state, AreaState.locked);
      expect(town.area(7).toUnlock, 1);
    });

    test('a short chapter asks for all of its levels', () {
      final town = build(today, {
        for (var l = 1; l <= 3; l++) id(1, l): progressFor(id(1, l)),
      });
      expect(town.area(6).state, AreaState.locked);
    });

    test('homes without a level file are not playable', () {
      final street = build(today, {}).area(6);
      expect(street.homes, hasLength(GameRules.levelsPerChapter));
      expect(
        [for (final h in street.homes) h.playable],
        [false, false, false, true, false, false, false, false],
      );
      expect(street.homes[3].level!.id, 'c06_l04');
    });
  });

  test('saved bulbs light their homes', () {
    final town = build(
      [levelEntry('c01_l01'), levelEntry('c01_l02')],
      {
        'c01_l02': progressFor(
          'c01_l02',
          bulbs: const Bulbs(solved: true, withinPar: false, noHints: true),
        ),
      },
    );
    expect(town.area(1).homes[0].bulbs, Bulbs.none);
    expect(town.area(1).homes[1].bulbs.count, 2);
    expect(town.bulbs, 2);
  });
}
