import 'package:ohmly_domain/ohmly_domain.dart';

/// Which screws a level's wires have joined so far: a partition of the
/// level's screws (sorted, so indices are stable), each group named by its
/// lowest screw index.
///
/// Wires are ideal, so the grouping is all that matters to the tests.
/// Immutable: [join] returns a new grouping with one more wire.
final class ScrewGrouping {
  ScrewGrouping._(this.screws, this._label, this.placed);

  /// One group per screw, joined along [given].
  factory ScrewGrouping.start(List<Fitting> fittings, Wiring given) {
    final screws = [for (final f in fittings) ...f.terminalRefs]..sort();
    final index = {for (var i = 0; i < screws.length; i++) screws[i]: i};
    final uf = UnionFind(screws.length);
    for (final w in given.all) {
      uf.union(index[w.a]!, index[w.b]!);
    }
    final lowest = <int, int>{};
    final label = [
      for (var i = 0; i < screws.length; i++)
        lowest.putIfAbsent(uf.find(i), () => i),
    ];
    return ScrewGrouping._(List.unmodifiable(screws), label, const []);
  }

  /// Every screw in the room, sorted.
  final List<TerminalRef> screws;

  /// Screw index to group name (the group's lowest screw index).
  final List<int> _label;

  /// The wires added since the start, in order.
  final List<Wire> placed;

  /// Equal for equal groupings, whatever wires made them.
  late final String key = String.fromCharCodes(_label);

  /// Screw index to group name, as a copy.
  List<int> get labels => [..._label];

  late final List<int> _size = () {
    final size = List<int>.filled(_label.length, 0);
    for (final l in _label) {
      size[l]++;
    }
    return size;
  }();

  /// Group names, ascending.
  List<int> get groups => [
    for (var i = 0; i < _label.length; i++)
      if (_label[i] == i) i,
  ];

  int groupOf(int screw) => _label[screw];

  int indexOf(TerminalRef screw) => screws.indexOf(screw);

  bool isSingleton(int group) => _size[group] == 1;

  /// Joins groups [a] and [b] with one wire between their lowest screws.
  ScrewGrouping join(int a, int b) {
    assert(a != b && _label[a] == a && _label[b] == b, 'join two groups');
    final keep = a < b ? a : b;
    final drop = a < b ? b : a;
    return ScrewGrouping._(
      screws,
      [for (final l in _label) l == drop ? keep : l],
      [...placed, Wire(screws[a], screws[b])],
    );
  }

  /// The given wires plus the ones placed so far.
  Wiring wiring(Wiring given) => Wiring(given: given.given, placed: placed);
}
