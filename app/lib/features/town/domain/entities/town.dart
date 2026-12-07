import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import 'level_entry.dart';

/// Whether a chapter's area can be entered.
enum AreaState {
  /// The previous chapter needs more levels solved.
  locked,

  /// Playable: its street opens.
  open,

  /// No level files for this chapter yet; shown dark, never blocks.
  comingSoon,
}

/// One home on a chapter street: a level and the 3 lights its bulbs
/// switch on (porch = solved, ground floor = within par, first floor = no
/// hints).
final class StreetHome extends Equatable {
  const StreetHome({required this.number, this.level, this.bulbs = Bulbs.none});

  /// House number on the street, from 1.
  final int number;

  /// The level behind this door, or null while it is not built yet.
  final LevelEntry? level;

  /// Bulbs saved for the level; each one lights one part of the home.
  final Bulbs bulbs;

  bool get playable => level != null;
  bool get solved => bulbs.solved;

  @override
  List<Object?> get props => [number, level, bulbs];
}

/// A chapter's area of the town and its street of homes.
final class ChapterArea extends Equatable {
  const ChapterArea({
    required this.chapter,
    required this.state,
    required this.homes,
    this.toUnlock = 0,
  });

  final int chapter;
  final AreaState state;

  /// Always [GameRules.levelsPerChapter] homes, in level order.
  final List<StreetHome> homes;

  /// For a locked area whose previous chapter is open: how many more of
  /// that chapter's levels to solve. Zero otherwise (an earlier chapter
  /// comes first).
  final int toUnlock;

  bool get isOpen => state == AreaState.open;

  int get bulbs => homes.fold(0, (sum, h) => sum + h.bulbs.count);
  int get solved => homes.where((h) => h.solved).length;
  int get playable => homes.where((h) => h.playable).length;

  /// Most bulbs the area can hold.
  static const maxBulbs = GameRules.levelsPerChapter * GameRules.bulbsPerLevel;

  /// Share of the area's lights that are on, 0 to 1.
  double get lightShare => bulbs / maxBulbs;

  /// The home to play next: the first playable one not solved yet, else
  /// the first still missing a bulb, else none.
  StreetHome? get next =>
      homes.where((h) => h.playable && !h.solved).firstOrNull ??
      homes
          .where((h) => h.playable && h.bulbs.count < GameRules.bulbsPerLevel)
          .firstOrNull;

  @override
  List<Object?> get props => [chapter, state, homes, toUnlock];
}

/// The whole town: one area per chapter, in chapter order.
final class Town extends Equatable {
  const Town(this.areas);

  final List<ChapterArea> areas;

  int get bulbs => areas.fold(0, (sum, a) => sum + a.bulbs);

  ChapterArea area(int chapter) => areas[chapter - 1];

  /// The chapter the player is on: the first open one with a level not
  /// solved yet, else the first open one still missing a bulb, else the
  /// last open one.
  ChapterArea get current =>
      areas.where((a) => a.isOpen && a.solved < a.playable).firstOrNull ??
      areas.where((a) => a.isOpen && a.next != null).firstOrNull ??
      areas.lastWhere((a) => a.isOpen);

  /// Whether [levelId] is one of the town's levels.
  bool contains(String levelId) =>
      areas.any((a) => a.homes.any((h) => h.level?.id == levelId));

  /// Whether [levelId] may be played now (its chapter is open).
  bool canPlay(String levelId) =>
      areas.any((a) => a.isOpen && a.homes.any((h) => h.level?.id == levelId));

  @override
  List<Object?> get props => [areas];
}
