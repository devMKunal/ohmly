import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

void main() {
  test('one resistor across the supply', () {
    final v = NodalSolver.solve(
      nodeCount: 2,
      high: 0,
      low: 1,
      resistors: [(a: 0, b: 1, resistance: 1)],
    );
    expect(v, [1.0, 0.0]);
  });

  test('divider: two equal resistors meet at 0.5', () {
    final v = NodalSolver.solve(
      nodeCount: 3,
      high: 0,
      low: 1,
      resistors: [(a: 0, b: 2, resistance: 1), (a: 2, b: 1, resistance: 1)],
    );
    expect(v[2], closeTo(0.5, 1e-9));
  });

  test('unequal divider: 1 and 3 ohm meet at 0.75', () {
    final v = NodalSolver.solve(
      nodeCount: 3,
      high: 0,
      low: 1,
      resistors: [(a: 0, b: 2, resistance: 1), (a: 2, b: 1, resistance: 3)],
    );
    expect(v[2], closeTo(0.75, 1e-9));
  });

  test('a node hanging off phase only sits at phase voltage', () {
    final v = NodalSolver.solve(
      nodeCount: 3,
      high: 0,
      low: 1,
      resistors: [(a: 0, b: 2, resistance: 1)],
    );
    expect(v[2], closeTo(1, 1e-9));
  });

  test('unconnected nodes float at 0 V', () {
    final v = NodalSolver.solve(
      nodeCount: 5,
      high: 0,
      low: 1,
      resistors: [(a: 3, b: 4, resistance: 1)],
    );
    expect(v, [1.0, 0.0, 0.0, 0.0, 0.0]);
  });

  test('bad input throws', () {
    expect(
      () => NodalSolver.solve(nodeCount: 2, high: 0, low: 0, resistors: []),
      throwsArgumentError,
    );
    expect(
      () => NodalSolver.solve(
        nodeCount: 2,
        high: 0,
        low: 1,
        resistors: [(a: 0, b: 1, resistance: 0)],
      ),
      throwsArgumentError,
    );
  });
}
