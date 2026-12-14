import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

/// How far the player is through a level's chapter, for the pass screen's
/// street of homes (Dev, Dec 8, option A): each home's saved bulbs, and
/// which home this level is.
final class ChapterProgress extends Equatable {
  const ChapterProgress({
    required this.chapter,
    required this.homes,
    required this.current,
    this.justCompleted = false,
  });

  final int chapter;

  /// Saved bulbs of each home on the street, in level order; null for a
  /// home whose level is not built yet.
  final List<Bulbs?> homes;

  /// This level's home number on the street, from 1.
  final int current;

  /// This pass solved the chapter's last unsolved home: the pass screen
  /// offers Finish chapter instead of Next level.
  final bool justCompleted;

  /// Homes with at least their porch lit (level solved).
  int get lit => homes.where((b) => b?.solved ?? false).length;

  /// Every home is built and solved.
  bool get complete => homes.every((b) => b?.solved ?? false);

  /// This progress, marked [justCompleted] when it is complete now and
  /// [before] (read before the pass was saved) was not. Unknown [before]
  /// never counts as just completed, so the finale is not shown twice.
  ChapterProgress since(ChapterProgress? before) => ChapterProgress(
    chapter: chapter,
    homes: homes,
    current: current,
    justCompleted: complete && before != null && !before.complete,
  );

  @override
  List<Object?> get props => [chapter, homes, current, justCompleted];
}
