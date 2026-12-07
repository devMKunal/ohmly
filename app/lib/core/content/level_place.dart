/// Where a level sits in the game, read from its id: `c06_l04` is chapter
/// 6, level 4 (design doc, level format). Ids that do not follow the
/// pattern (the dev showcase rooms) have no place.
final class LevelPlace {
  const LevelPlace(this.chapter, this.number);

  final int chapter;

  /// The level's number inside its chapter, from 1.
  final int number;

  static final _pattern = RegExp(r'^c(\d{2})_l(\d{2})$');

  /// The place of [levelId], or null if the id has none.
  static LevelPlace? of(String levelId) {
    final m = _pattern.firstMatch(levelId);
    if (m == null) return null;
    return LevelPlace(int.parse(m.group(1)!), int.parse(m.group(2)!));
  }

  /// Short label shown on homes and buttons, like `6-4`.
  String get label => '$chapter-$number';

  @override
  bool operator ==(Object other) =>
      other is LevelPlace && other.chapter == chapter && other.number == number;

  @override
  int get hashCode => Object.hash(chapter, number);
}
