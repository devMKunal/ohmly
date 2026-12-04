/// Disjoint sets over integer ids 0..n-1, with path halving and union by size.
final class UnionFind {
  UnionFind(int n)
    : _parent = List<int>.generate(n, (i) => i),
      _size = List<int>.filled(n, 1);

  final List<int> _parent;
  final List<int> _size;

  int get length => _parent.length;

  int find(int x) {
    var i = x;
    while (_parent[i] != i) {
      _parent[i] = _parent[_parent[i]];
      i = _parent[i];
    }
    return i;
  }

  /// Joins the sets of [a] and [b]. Returns false if they were already one.
  bool union(int a, int b) {
    var ra = find(a), rb = find(b);
    if (ra == rb) return false;
    if (_size[ra] < _size[rb]) (ra, rb) = (rb, ra);
    _parent[rb] = ra;
    _size[ra] += _size[rb];
    return true;
  }

  bool connected(int a, int b) => find(a) == find(b);
}
