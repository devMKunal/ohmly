import 'package:ohmly_tools/src/solver/darkening.dart';
import 'package:test/test.dart';

void main() {
  // Nodes 0 = P, 1 = N.
  final darkening = Darkening();

  test('a lamp straight across P and N never goes dark', () {
    expect(
      darkening.of(nodeCount: 2, loads: [(0, 1, 1)], target: 0),
      DarkWay.never,
    );
  });

  test('two lamps in series: each only goes dark if shorted', () {
    expect(
      darkening.of(nodeCount: 3, loads: [(0, 2, 1), (2, 1, 1)], target: 0),
      DarkWay.onlyByShort,
    );
  });

  test('a bridge that a join can balance may go dark unshorted', () {
    // P-2, 2-N, P-3, 3-4, 4-N, and the target across 2 and 3. Joining 4
    // to N balances the bridge: 2 and 3 both sit at half the supply.
    expect(
      darkening.of(
        nodeCount: 5,
        loads: [
          (0, 2, 1),
          (2, 1, 1),
          (0, 3, 1),
          (3, 4, 1),
          (4, 1, 1),
          (2, 3, 1),
        ],
        target: 5,
      ),
      DarkWay.maybe,
    );
  });

  test('too big to check: maybe, which is always safe', () {
    expect(
      Darkening(maxNodes: 2)
          .of(nodeCount: 3, loads: [(0, 2, 1), (2, 1, 1)], target: 0),
      DarkWay.maybe,
    );
  });
}
