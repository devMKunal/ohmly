/// Something every passing wiring that adds wires to a grouping must do,
/// in terms of that grouping's groups (named by [ScrewGrouping]): end up
/// joining at least one of [pairs]. Joined means in one group at the end,
/// directly or through other groups.
///
/// Needs stay true for every grouping below the one they were found in, so
/// the solver hands them down: [afterJoin] tells what is left of a need
/// once two groups are joined.
sealed class Need {
  const Need();

  /// How many pairs, at most, with [groups] groups in all.
  int size(int groups);

  /// The pairs, sorted.
  List<(int, int)> pairs(List<int> groups);

  /// Whether joining groups [a] and [b] meets this need.
  bool has(int a, int b);

  /// This need once group [drop] has joined group [keep] (the lower name):
  /// null if that met it.
  Need? afterJoin(int keep, int drop);

  /// A lower bound on the wires [needs] take: a wire crosses at most two of
  /// a family of disjoint [CrossNeed] sets.
  static int wiresFor(Iterable<Need> needs) {
    final sets = [
      for (final n in needs)
        if (n is CrossNeed && n.inside.isNotEmpty) n.inside,
    ]..sort((a, b) => a.length.compareTo(b.length));
    final used = <int>{};
    var disjoint = 0;
    for (final inside in sets) {
      if (inside.any(used.contains)) continue;
      used.addAll(inside);
      disjoint++;
    }
    return (disjoint + 1) ~/ 2;
  }
}

/// Some group in [inside] joins one outside it.
final class CrossNeed extends Need {
  const CrossNeed(this.inside);

  final Set<int> inside;

  @override
  int size(int groups) => inside.length * (groups - inside.length);

  @override
  List<(int, int)> pairs(List<int> groups) => [
    for (final (x, a) in groups.indexed)
      for (final b in groups.skip(x + 1))
        if (has(a, b)) (a, b),
  ];

  @override
  bool has(int a, int b) => inside.contains(a) != inside.contains(b);

  @override
  Need? afterJoin(int keep, int drop) {
    if (has(keep, drop)) return null;
    return inside.contains(drop) ? CrossNeed({...inside}..remove(drop)) : this;
  }
}

/// Some wire lands on a group in [live].
final class TouchNeed extends Need {
  const TouchNeed(this.live);

  final Set<int> live;

  @override
  int size(int groups) {
    final dead = groups - live.length;
    return groups * (groups - 1) ~/ 2 - dead * (dead - 1) ~/ 2;
  }

  @override
  List<(int, int)> pairs(List<int> groups) => [
    for (final (x, a) in groups.indexed)
      for (final b in groups.skip(x + 1))
        if (has(a, b)) (a, b),
  ];

  @override
  bool has(int a, int b) => live.contains(a) || live.contains(b);

  @override
  Need? afterJoin(int keep, int drop) => has(keep, drop) ? null : this;
}

/// One of [needs] happens.
final class AnyNeed extends Need {
  const AnyNeed(this.needs);

  final List<Need> needs;

  @override
  int size(int groups) {
    var sum = 0;
    for (final n in needs) {
      sum += n.size(groups);
    }
    return sum;
  }

  @override
  List<(int, int)> pairs(List<int> groups) => [
    for (final (x, a) in groups.indexed)
      for (final b in groups.skip(x + 1))
        if (has(a, b)) (a, b),
  ];

  @override
  bool has(int a, int b) => needs.any((n) => n.has(a, b));

  @override
  Need? afterJoin(int keep, int drop) {
    if (has(keep, drop)) return null;
    return AnyNeed([for (final n in needs) n.afterJoin(keep, drop)!]);
  }
}
