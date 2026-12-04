/// A resistor between two nodes, as used by [NodalSolver].
typedef Resistor = ({int a, int b, double resistance});

/// Node voltages for a resistor network with two fixed nodes.
///
/// Rooms have fewer than 30 nodes, so plain Gaussian elimination with
/// partial pivoting is fast and exact enough.
abstract final class NodalSolver {
  /// Solves Kirchhoff's current law with [high] held at 1 V and [low] at 0 V.
  ///
  /// Nodes not reachable from [high] or [low] through any resistor float
  /// and get 0 V. Resistances must be positive.
  static List<double> solve({
    required int nodeCount,
    required int high,
    required int low,
    required List<Resistor> resistors,
  }) {
    RangeError.checkValidIndex(high, null, 'high', nodeCount);
    RangeError.checkValidIndex(low, null, 'low', nodeCount);
    if (high == low) throw ArgumentError('high and low must differ');
    for (final r in resistors) {
      if (!(r.resistance > 0)) {
        throw ArgumentError.value(r.resistance, 'resistance', 'must be > 0');
      }
    }

    final adjacent = List.generate(nodeCount, (_) => <Resistor>[]);
    for (final r in resistors) {
      if (r.a == r.b) continue; // A load shorted on itself carries nothing.
      adjacent[r.a].add(r);
      adjacent[r.b].add(r);
    }

    // Only nodes tied to a fixed node take part; the rest float at 0 V.
    final reachable = <int>{high, low};
    final queue = [high, low];
    while (queue.isNotEmpty) {
      final n = queue.removeLast();
      for (final r in adjacent[n]) {
        final other = r.a == n ? r.b : r.a;
        if (reachable.add(other)) queue.add(other);
      }
    }

    final voltages = List<double>.filled(nodeCount, 0);
    voltages[high] = 1;
    final unknowns = [
      for (var i = 0; i < nodeCount; i++)
        if (reachable.contains(i) && i != high && i != low) i,
    ];
    if (unknowns.isEmpty) return voltages;

    final column = {for (var i = 0; i < unknowns.length; i++) unknowns[i]: i};
    final size = unknowns.length;
    final m = List.generate(size, (_) => List<double>.filled(size + 1, 0));

    for (var row = 0; row < size; row++) {
      final node = unknowns[row];
      for (final r in adjacent[node]) {
        final g = 1 / r.resistance;
        final other = r.a == node ? r.b : r.a;
        m[row][row] += g;
        if (other == high) {
          m[row][size] += g; // g * 1 V moves to the right-hand side.
        } else if (other != low) {
          m[row][column[other]!] -= g;
        }
      }
    }

    _eliminate(m);
    for (var row = 0; row < size; row++) {
      voltages[unknowns[row]] = m[row][size];
    }
    return voltages;
  }

  /// Gauss-Jordan elimination in place on an augmented matrix.
  static void _eliminate(List<List<double>> m) {
    final n = m.length;
    for (var col = 0; col < n; col++) {
      var pivot = col;
      for (var r = col + 1; r < n; r++) {
        if (m[r][col].abs() > m[pivot][col].abs()) pivot = r;
      }
      if (m[pivot][col].abs() < 1e-12) {
        throw StateError('Singular network: a node has no path to supply');
      }
      if (pivot != col) {
        final t = m[col];
        m[col] = m[pivot];
        m[pivot] = t;
      }
      final p = m[col][col];
      for (var c = col; c <= n; c++) {
        m[col][c] /= p;
      }
      for (var r = 0; r < n; r++) {
        if (r == col || m[r][col] == 0) continue;
        final f = m[r][col];
        for (var c = col; c <= n; c++) {
          m[r][c] -= f * m[col][c];
        }
      }
    }
  }
}
