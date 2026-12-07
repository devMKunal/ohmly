import 'package:ohmly_domain/ohmly_domain.dart';

import 'screw_grouping.dart';

/// Swaps of two screws on one fitting that no Walk · Test case can tell
/// apart: a lamp's L and N (a load is the same resistor either way round),
/// or a 2-way switch's L1 and L2 in a level with only toggles (the swap
/// flips which position is which, and a toggle does not care).
///
/// Two groupings that are swaps of each other pass or fail together after
/// any further wires, so the solver only needs to search one of them.
/// [keyOf] maps a grouping to the smallest key it reaches by swaps.
final class ScrewSymmetry {
  ScrewSymmetry._(this._swaps);

  factory ScrewSymmetry.of(Level level, List<TerminalRef> screws) {
    final index = {for (final (i, s) in screws.indexed) s: i};
    final swaps = <(int, int)>[];
    for (final f in level.fittings) {
      if (f.kind.isSupply) continue;
      final names = f.kind.terminals;
      for (var i = 0; i < names.length; i++) {
        for (var j = i + 1; j < names.length; j++) {
          if (_harmless(level, f, names[i], names[j])) {
            swaps.add((
              index[f.terminal(names[i])]!,
              index[f.terminal(names[j])]!,
            ));
          }
        }
      }
    }
    return ScrewSymmetry._(List.unmodifiable(swaps));
  }

  /// Screw index pairs.
  final List<(int, int)> _swaps;

  /// The grouping's key after every swap that makes it smaller.
  String keyOf(ScrewGrouping grouping) {
    if (_swaps.isEmpty) return grouping.key;
    var best = grouping.labels;
    var next = List<int>.filled(best.length, 0);
    final name = List<int>.filled(best.length, -1);
    var better = true;
    while (better) {
      better = false;
      for (final (u, v) in _swaps) {
        if (best[u] == best[v] ||
            (grouping.isSingleton(grouping.groupOf(u)) &&
                grouping.isSingleton(grouping.groupOf(v)))) {
          continue; // Swapping a screw with itself, or two lone screws.
        }
        _swap(best, u, v, next, name);
        if (_less(next, best)) {
          (best, next) = (next, best);
          better = true;
        }
      }
    }
    return String.fromCharCodes(best);
  }

  /// Writes [labels] with screws [u] and [v] trading groups into [out],
  /// renamed so each group is named by its lowest screw.
  static void _swap(
    List<int> labels,
    int u,
    int v,
    List<int> out,
    List<int> name,
  ) {
    name.fillRange(0, name.length, -1);
    for (var i = 0; i < labels.length; i++) {
      final l = i == u ? labels[v] : (i == v ? labels[u] : labels[i]);
      if (name[l] == -1) name[l] = i;
      out[i] = name[l];
    }
  }

  static bool _less(List<int> a, List<int> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return a[i] < b[i];
    }
    return false;
  }

  /// Swapping [u] and [v] maps every state's links onto a state's links,
  /// keeps the load the same resistor, and if it trades states, the level
  /// only has toggles and every toggle flips this switch.
  static bool _harmless(Level level, Fitting f, String u, String v) {
    String swap(String t) => t == u ? v : (t == v ? u : t);
    String linkKey(List<InternalLink> links) =>
        (links.map((l) => ({l.$1, l.$2}.toList()..sort()).join('-')).toList()
              ..sort())
            .join(',');
    final load = f.kind.load;
    if (load != null && {load.a, load.b}.intersection({u, v}).length == 1) {
      return false;
    }
    final states = [for (final s in f.kind.states) linkKey(s)];
    final mapped = [
      for (final s in f.kind.states)
        linkKey([for (final (x, y) in s) (swap(x), swap(y))]),
    ];
    if (!mapped.every(states.contains)) return false;
    if (mapped.indexed.every((e) => e.$2 == states[e.$1])) return true;
    return level.scenarios.isEmpty &&
        level.toggles.isNotEmpty &&
        level.toggles.every((t) => t.switches.contains(f.id));
  }
}
