import 'package:ohmly_domain/ohmly_domain.dart';

/// Earlier versions of the level, newest last, for Undo. Keeps at most
/// [depth] versions; the oldest drop off.
final class EditHistory {
  const EditHistory({this.depth = 100, this.levels = const []});

  final int depth;
  final List<Level> levels;

  bool get canUndo => levels.isNotEmpty;

  /// Remembers [level] as the version before an edit.
  EditHistory push(Level level) {
    final kept = [...levels, level];
    return EditHistory(
      depth: depth,
      levels: List.unmodifiable(
        kept.length > depth ? kept.sublist(kept.length - depth) : kept,
      ),
    );
  }

  /// The version to go back to, and the history without it. Null when
  /// there is nothing to undo.
  (Level, EditHistory)? pop() => levels.isEmpty
      ? null
      : (
          levels.last,
          EditHistory(
            depth: depth,
            levels: List.unmodifiable(levels.sublist(0, levels.length - 1)),
          ),
        );
}
