import '../graph/union_find.dart';
import '../model/fitting.dart';
import '../model/fitting_kind.dart';
import '../model/terminal.dart';
import '../model/wiring.dart';
import 'schematic.dart';

/// Draws a room's wiring as a clean circuit diagram (design doc, pass
/// screen: "the wall plus a clean IS diagram").
///
/// Wires and junction boxes are merged into nets; the fittings between
/// nets become blocks: a lamp, a one-way switch, a two-way switch, or a
/// whole two-way pair with its travellers (and any intermediate switches
/// between them). Starting at the supply's P, the blocks are laid out as a
/// tree from left to right, a new row for each branch, and every path that
/// reaches N joins one bus on the right that runs back under the diagram
/// to N. Rows never share a line, so nothing crosses.
///
/// Returns null when the wiring is not a tree from P (a loop, two blocks
/// side by side between the same nets, a switch entered from a way rather
/// than its common) or uses a fitting without a symbol yet (fan, socket,
/// fuse): the pass screen then shows the wall alone rather than a muddled
/// drawing. Fittings and wires the path from P never reaches are left out.
final class SchematicBuilder {
  const SchematicBuilder();

  /// Kinds with a diagram symbol.
  static final _drawn = {
    FittingKinds.db.id,
    FittingKinds.lamp.id,
    FittingKinds.junction.id,
    FittingKinds.switch1.id,
    FittingKinds.switch2.id,
    FittingKinds.intermediate.id,
  };

  Schematic? build({required List<Fitting> fittings, required Wiring wiring}) {
    final wired = {
      for (final w in wiring.all) ...[w.a.fittingId, w.b.fittingId],
    };
    final used = [
      for (final f in fittings)
        if (wired.contains(f.id)) f,
    ];
    if (used.any((f) => !_drawn.contains(f.kind.id))) return null;
    final supplies = used.where((f) => f.kind.isSupply).toList();
    if (supplies.length != 1) return null;
    final db = supplies.single;

    final nets = _Nets.of(fittings, wiring);
    final p = nets.of(db.terminal('P'));
    final n = nets.of(db.terminal('N'));
    if (p == n) return null;

    final blocks = _Blocks.find(used, nets);
    if (blocks == null) return null;
    final tree = _TreeBuilder(blocks, n).grow(p);
    if (tree == null || tree.edges.isEmpty) return null;
    return _Layout(n).draw(tree);
  }
}

/// Terminals joined by wires and by junction boxes.
final class _Nets {
  _Nets(this._index, this._uf);

  factory _Nets.of(List<Fitting> fittings, Wiring wiring) {
    final index = <TerminalRef, int>{};
    for (final f in fittings) {
      for (final t in f.terminalRefs) {
        index[t] = index.length;
      }
    }
    final uf = UnionFind(index.length);
    for (final f in fittings) {
      if (f.kind == FittingKinds.junction) {
        for (final (a, b) in f.kind.linksFor(0)) {
          uf.union(index[f.terminal(a)]!, index[f.terminal(b)]!);
        }
      }
    }
    for (final w in wiring.all) {
      final a = index[w.a], b = index[w.b];
      if (a != null && b != null) uf.union(a, b);
    }
    return _Nets(index, uf);
  }

  final Map<TerminalRef, int> _index;
  final UnionFind _uf;

  int of(TerminalRef t) => _uf.find(_index[t]!);

  /// Terminals on net [net], other than those of [except] and of junctions.
  List<TerminalRef> members(int net, Set<String> except, Set<String> skip) => [
    for (final t in _index.keys)
      if (!except.contains(t.fittingId) &&
          !skip.contains(t.fittingId) &&
          of(t) == net)
        t,
  ];
}

/// A fitting, or a two-way pair, between nets.
sealed class _Block {
  const _Block();

  /// Every net the block touches, by end.
  List<int> get ends;
}

final class _Lamp extends _Block {
  const _Lamp(this.id, this.a, this.b);

  final String id;
  final int a;
  final int b;

  @override
  List<int> get ends => [a, b];
}

final class _OneWay extends _Block {
  const _OneWay(this.id, this.a, this.b);

  final String id;
  final int a;
  final int b;

  @override
  List<int> get ends => [a, b];
}

/// A two-way switch whose ways lead to different places (godown wiring):
/// entered at C, it branches to L1 and L2.
final class _Branch extends _Block {
  const _Branch(this.id, this.c, this.l1, this.l2);

  final String id;
  final int c;
  final int l1;
  final int l2;

  @override
  List<int> get ends => [c, l1, l2];
}

/// One step along a traveller pair: the fitting and which of its screws
/// sit on the upper and lower traveller, coming in and going out.
typedef _Stage = ({String id, String inTop, String inBottom, String? outTop});

/// Two two-way switches joined by a pair of travellers, with any
/// intermediate switches between them: one block from C to C.
final class _Pair extends _Block {
  const _Pair(this.first, this.middles, this.last, this.c1, this.c2);

  /// The first switch: [_Stage.inTop] and [_Stage.inBottom] are its ways
  /// on the upper and lower traveller.
  final _Stage first;
  final List<_Stage> middles;

  /// The last switch, ways as on [first].
  final _Stage last;
  final int c1;
  final int c2;

  /// The same pair walked from the other end.
  _Pair reversed() => _Pair(
    last,
    [
      for (final m in middles.reversed)
        (
          id: m.id,
          inTop: m.outTop!,
          inBottom: _partner(m.inBottom),
          outTop: m.inTop,
        ),
    ],
    first,
    c2,
    c1,
  );

  @override
  List<int> get ends => [c1, c2];
}

/// The screw an intermediate's straight (rest) link joins [t] to.
String _partner(String t) => switch (t) {
  'A1' => 'B1',
  'B1' => 'A1',
  'A2' => 'B2',
  _ => 'A2',
};

abstract final class _Blocks {
  /// The blocks of [used], or null if an intermediate is not between two
  /// two-way switches.
  static List<_Block>? find(List<Fitting> used, _Nets nets) {
    final junctions = {
      for (final f in used)
        if (f.kind == FittingKinds.junction) f.id,
    };
    final kinds = {for (final f in used) f.id: f.kind};
    final inPair = <String>{};
    final blocks = <_Block>[];
    int net(String id, String t) => nets.of(TerminalRef(id, t));

    for (final f in used) {
      if (f.kind != FittingKinds.switch2 || inPair.contains(f.id)) continue;
      final pair = _pairFrom(f.id, kinds, nets, junctions, net);
      if (pair == null) continue;
      blocks.add(pair);
      inPair
        ..add(pair.first.id)
        ..add(pair.last.id)
        ..addAll(pair.middles.map((m) => m.id));
    }
    for (final f in used) {
      if (inPair.contains(f.id)) continue;
      final kind = f.kind;
      if (kind == FittingKinds.lamp) {
        blocks.add(_Lamp(f.id, net(f.id, 'L'), net(f.id, 'N')));
      } else if (kind == FittingKinds.switch1) {
        blocks.add(_OneWay(f.id, net(f.id, 'A'), net(f.id, 'B')));
      } else if (kind == FittingKinds.switch2) {
        blocks.add(
          _Branch(f.id, net(f.id, 'C'), net(f.id, 'L1'), net(f.id, 'L2')),
        );
      } else if (kind == FittingKinds.intermediate) {
        return null;
      }
    }
    return blocks;
  }

  /// Follows the travellers from two-way switch [start] to the two-way at
  /// the other end, or returns null if its ways do not run as a pair.
  static _Pair? _pairFrom(
    String start,
    Map<String, FittingKind> kinds,
    _Nets nets,
    Set<String> junctions,
    int Function(String id, String t) net,
  ) {
    var current = start;
    var top = net(start, 'L1');
    var bottom = net(start, 'L2');
    final middles = <_Stage>[];
    final seen = {start};
    while (true) {
      if (top == bottom) return null;
      final upper = nets.members(top, {current}, junctions);
      final lower = nets.members(bottom, {current}, junctions);
      if (upper.length != 1 || lower.length != 1) return null;
      final (u, l) = (upper.single, lower.single);
      final next = u.fittingId;
      if (l.fittingId != next || !seen.add(next)) return null;
      final kind = kinds[next];
      if (kind == FittingKinds.switch2) {
        final ways = {u.terminal, l.terminal};
        if (!ways.containsAll(const ['L1', 'L2'])) return null;
        return _Pair(
          (id: start, inTop: 'L1', inBottom: 'L2', outTop: null),
          middles,
          (id: next, inTop: u.terminal, inBottom: l.terminal, outTop: null),
          net(start, 'C'),
          net(next, 'C'),
        );
      }
      if (kind != FittingKinds.intermediate) return null;
      // Both travellers must come in on one side (A1/A2 or B1/B2).
      if (u.terminal[0] != l.terminal[0] || u.terminal == l.terminal) {
        return null;
      }
      final outTop = _partner(u.terminal);
      middles.add((
        id: next,
        inTop: u.terminal,
        inBottom: l.terminal,
        outTop: outTop,
      ));
      top = net(next, outTop);
      bottom = net(next, _partner(l.terminal));
      current = next;
    }
  }
}

/// Where a line from a block goes next.
sealed class _End {
  const _End();
}

/// It reaches the supply's N.
final class _ToNeutral extends _End {
  const _ToNeutral();
}

/// Nothing more is wired there.
final class _Open extends _End {
  const _Open();
}

final class _Next extends _End {
  const _Next(this.node);

  final _Node node;
}

/// A net and the blocks that lead on from it.
final class _Node {
  _Node(this.net);

  final int net;
  final List<_Edge> edges = [];
}

sealed class _Edge {
  const _Edge();
}

/// A two-ended block, entered at one end.
final class _Through extends _Edge {
  const _Through(this.block, this.end);

  final _Block block;
  final _End end;
}

/// A two-way switch entered at C, branching to its ways.
final class _Fork extends _Edge {
  const _Fork(this.block, this.l1, this.l2);

  final _Branch block;
  final _End l1;
  final _End l2;
}

/// Grows the tree of blocks from P, refusing loops.
final class _TreeBuilder {
  _TreeBuilder(this._blocks, this._neutral);

  final List<_Block> _blocks;
  final int _neutral;
  final _taken = <_Block>{};
  final _visited = <int>{};

  _Node? grow(int net) {
    _visited.add(net);
    final node = _Node(net);
    final here = [
      for (final b in _blocks)
        if (!_taken.contains(b) && b.ends.contains(net)) b,
    ];
    _taken.addAll(here);
    for (final b in here) {
      if (b.ends.where((e) => e == net).length != 1) return null;
      final edge = switch (b) {
        _Branch(:final c, :final l1, :final l2) =>
          c == net ? _forkFrom(b, l1, l2) : null,
        _Pair(:final c1) => _through(c1 == net ? b : b.reversed(), net),
        _ => _through(b, net),
      };
      if (edge == null) return null;
      node.edges.add(edge);
    }
    return node;
  }

  _Edge? _through(_Block b, int from) {
    final far = b.ends.firstWhere((e) => e != from);
    final end = _follow(far);
    return end == null ? null : _Through(b, end);
  }

  _Edge? _forkFrom(_Branch b, int l1, int l2) {
    if (l1 == l2) return null;
    final one = _follow(l1);
    if (one == null) return null;
    final two = _follow(l2);
    return two == null ? null : _Fork(b, one, two);
  }

  /// What lies beyond [net], or null for a loop.
  _End? _follow(int net) {
    if (net == _neutral) return const _ToNeutral();
    if (_visited.contains(net)) return null;
    final onward = _blocks.any(
      (b) => !_taken.contains(b) && b.ends.contains(net),
    );
    if (!onward) {
      _visited.add(net);
      return const _Open();
    }
    final node = grow(net);
    return node == null ? null : _Next(node);
  }
}

/// Grid sizes of the drawing.
abstract final class _Grid {
  /// Rows apart; leaves room for a name above and a tag below.
  static const row = 1.6;

  /// Line from a branch point to the symbol.
  static const lead = 0.5;

  /// Left margin for the P and N labels.
  static const supply = 0.7;
  static const lamp = 1.2;
  static const oneWay = 1.4;
  static const twoWay = 1.4;
  static const traveller = 1.0;
  static const intermediate = 1.2;

  /// Half the gap between the two travellers (and a two-way's ways).
  static const half = 0.3;

  /// Names sit this far above their row.
  static const label = 0.62;

  /// Traveller tags sit this far outside their line.
  static const tag = 0.32;

  /// The N bus sits this far right of the last symbol.
  static const bus = 0.5;

  /// The N return runs this far under the last row.
  static const returnGap = 0.9;
  static const margin = 0.4;
}

/// Turns the tree into lines and symbols.
final class _Layout {
  _Layout(this._neutral);

  final int _neutral;
  final _parts = <SchematicPart>[];

  /// Line ends that join the N bus: (x, y).
  final _leaves = <GridPoint>[];
  var _right = 0.0;
  var _rows = 0;

  Schematic draw(_Node root) {
    final y0 = _Grid.row / 2 + _Grid.label;
    _parts.add(SchematicSupply('P', GridPoint(0, y0)));
    _wire([GridPoint(0, y0), GridPoint(_Grid.supply, y0)], root.net);
    _node(root, _Grid.supply, 0);

    final busX = _right + _Grid.bus;
    final bottom = _y(_rows - 1) + _Grid.returnGap;
    final leaves = [..._leaves]..sort((a, b) => a.y.compareTo(b.y));
    for (final (i, leaf) in leaves.indexed) {
      _wire([leaf, GridPoint(busX, leaf.y)], _neutral);
      if (i > 0) {
        _parts.add(SchematicDot(GridPoint(busX, leaf.y), neutral: true));
      }
    }
    if (leaves.isNotEmpty) {
      _wire([
        GridPoint(busX, leaves.first.y),
        GridPoint(busX, bottom),
        GridPoint(0, bottom),
      ], _neutral);
      _parts.add(SchematicSupply('N', GridPoint(0, bottom)));
    }
    return Schematic(
      width: busX + _Grid.margin,
      height: bottom + _Grid.margin,
      parts: List.unmodifiable(_parts),
    );
  }

  double _y(int row) => _Grid.label + _Grid.row * (row + 0.5);

  void _wire(List<GridPoint> points, int net) =>
      _parts.add(SchematicWire(points, neutral: net == _neutral));

  /// Lays [node]'s blocks out from column [x], the first on [row]. Returns
  /// the rows used.
  int _node(_Node node, double x, int row) {
    var r = row;
    final rows = <int>[];
    for (final edge in node.edges) {
      rows.add(r);
      r += _edge(edge, x, r, node.net);
    }
    if (rows.length > 1) {
      _wire([
        GridPoint(x, _y(rows.first)),
        GridPoint(x, _y(rows.last)),
      ], node.net);
      for (final at in rows.take(rows.length - 1)) {
        _parts.add(
          SchematicDot(GridPoint(x, _y(at)), neutral: node.net == _neutral),
        );
      }
    }
    final used = r - row;
    _rows = _rows < r ? r : _rows;
    return used < 1 ? 1 : used;
  }

  int _edge(_Edge edge, double x, int row, int net) {
    final y = _y(row);
    final sx = x + _Grid.lead;
    _wire([GridPoint(x, y), GridPoint(sx, y)], net);
    switch (edge) {
      case _Through(:final block, :final end):
        final ex = _symbol(block, sx, y);
        return _end(end, ex, row, _far(block, net));
      case _Fork(:final block, :final l1, :final l2):
        final ex = sx + _Grid.twoWay;
        final c1 = GridPoint(sx + _Grid.twoWay * 0.8, y - _Grid.half);
        final c2 = GridPoint(sx + _Grid.twoWay * 0.8, y + _Grid.half);
        _parts.add(
          SchematicChangeover(
            block.id,
            GridPoint(sx + _Grid.twoWay / 2, y - _Grid.label),
            common: GridPoint(sx, y),
            pivot: GridPoint(sx + _Grid.twoWay * 0.25, y),
            l1: c1,
            l2: c2,
          ),
        );
        // A way with nothing on it ends at its contact; if L1 is unused,
        // L2 takes this row.
        final turn = ex - _Grid.lead / 2;
        var used = 0;
        if (l1 is! _Open) {
          _wire([
            c1,
            GridPoint(turn, c1.y),
            GridPoint(turn, y),
            GridPoint(ex, y),
          ], block.l1);
          used = _end(l1, ex, row, block.l1);
        }
        if (l2 is! _Open) {
          final y2 = _y(row + used);
          _wire([
            c2,
            GridPoint(turn, c2.y),
            GridPoint(turn, y2),
            GridPoint(ex, y2),
          ], block.l2);
          used += _end(l2, ex, row + used, block.l2);
        }
        _right = ex > _right ? ex : _right;
        return used < 1 ? 1 : used;
    }
  }

  int _far(_Block block, int from) =>
      block.ends.firstWhere((e) => e != from, orElse: () => from);

  int _end(_End end, double x, int row, int net) {
    _right = x > _right ? x : _right;
    _rows = _rows < row + 1 ? row + 1 : _rows;
    return switch (end) {
      _ToNeutral() => () {
        _leaves.add(GridPoint(x, _y(row)));
        return 1;
      }(),
      _Open() => 1,
      _Next(:final node) => _node(node, x, row),
    };
  }

  /// Draws a two-ended block from [sx] on line [y]; returns where it ends.
  double _symbol(_Block block, double sx, double y) {
    GridPoint at(double x) => GridPoint(x, y);
    GridPoint label(double x) => GridPoint(x, y - _Grid.label);
    switch (block) {
      case _Lamp(:final id):
        final ex = sx + _Grid.lamp;
        _parts.add(SchematicLamp(id, label((sx + ex) / 2), at(sx), at(ex)));
        return ex;
      case _OneWay(:final id):
        final ex = sx + _Grid.oneWay;
        _parts.add(SchematicSwitch(id, label((sx + ex) / 2), at(sx), at(ex)));
        return ex;
      case _Branch():
        // Only reached through a fork.
        return sx;
      case _Pair(:final first, :final middles, :final last):
        return _pair(first, middles, last, sx, y);
    }
  }

  double _pair(
    _Stage first,
    List<_Stage> middles,
    _Stage last,
    double sx,
    double y,
  ) {
    final top = y - _Grid.half;
    final bottom = y + _Grid.half;
    // First switch: common on the left, ways on the right.
    var x = sx + _Grid.twoWay;
    final w1 = GridPoint(sx + _Grid.twoWay * 0.8, top);
    final w2 = GridPoint(sx + _Grid.twoWay * 0.8, bottom);
    _parts.add(
      SchematicChangeover(
        first.id,
        GridPoint(sx + _Grid.twoWay / 2, y - _Grid.label),
        common: GridPoint(sx, y),
        pivot: GridPoint(sx + _Grid.twoWay * 0.25, y),
        l1: first.inTop == 'L1' ? w1 : w2,
        l2: first.inTop == 'L1' ? w2 : w1,
      ),
    );
    _parts
      ..add(SchematicTag(first.inTop, GridPoint(w1.x + 0.5, top - _Grid.tag)))
      ..add(
        SchematicTag(first.inBottom, GridPoint(w2.x + 0.5, bottom + _Grid.tag)),
      );
    var from = (w1, w2);
    for (final m in middles) {
      final a = x + _Grid.traveller;
      _travellers(from, a, top, bottom);
      final b = a + _Grid.intermediate;
      final l = a + _Grid.intermediate * 0.15;
      final r = b - _Grid.intermediate * 0.15;
      _parts.add(
        SchematicIntermediate(
          m.id,
          GridPoint((a + b) / 2, y - _Grid.label),
          top: (GridPoint(l, top), GridPoint(r, top)),
          bottom: (GridPoint(l, bottom), GridPoint(r, bottom)),
        ),
      );
      _wireRaw([GridPoint(a, top), GridPoint(l, top)]);
      _wireRaw([GridPoint(a, bottom), GridPoint(l, bottom)]);
      from = (GridPoint(r, top), GridPoint(r, bottom));
      x = b;
    }
    // Last switch: ways on the left, common on the right.
    final a = x + _Grid.traveller;
    final ex = a + _Grid.twoWay;
    final v1 = GridPoint(a + _Grid.twoWay * 0.2, top);
    final v2 = GridPoint(a + _Grid.twoWay * 0.2, bottom);
    _travellers(from, a, top, bottom);
    _wireRaw([GridPoint(a, top), v1]);
    _wireRaw([GridPoint(a, bottom), v2]);
    _parts.add(
      SchematicChangeover(
        last.id,
        GridPoint((a + ex) / 2, y - _Grid.label),
        common: GridPoint(ex, y),
        pivot: GridPoint(a + _Grid.twoWay * 0.75, y),
        l1: last.inTop == 'L1' ? v1 : v2,
        l2: last.inTop == 'L1' ? v2 : v1,
      ),
    );
    return ex;
  }

  void _travellers(
    (GridPoint, GridPoint) from,
    double to,
    double top,
    double bottom,
  ) {
    _wireRaw([from.$1, GridPoint(to, top)]);
    _wireRaw([from.$2, GridPoint(to, bottom)]);
  }

  /// Travellers are never the supply's N: always phase.
  void _wireRaw(List<GridPoint> points) =>
      _parts.add(SchematicWire(points, neutral: false));
}
