import 'package:equatable/equatable.dart';

import '../../../town/domain/entities/town.dart';

/// What the chapter finale celebrates: the finished chapter's area, and
/// the next area the player can open from it.
final class ChapterFinale extends Equatable {
  const ChapterFinale({required this.area, this.nextArea});

  final ChapterArea area;

  /// The next chapter with levels, when it is open; null when no later
  /// chapter is built yet (or, rarely, it is still locked).
  final ChapterArea? nextArea;

  @override
  List<Object?> get props => [area, nextArea];
}
