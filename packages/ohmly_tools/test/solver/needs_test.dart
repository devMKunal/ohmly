import 'package:ohmly_tools/src/solver/needs.dart';
import 'package:test/test.dart';

void main() {
  const groups = [0, 2, 5, 7];

  test('a cross need lists pairs with one end inside', () {
    const need = CrossNeed({0});
    expect(need.pairs(groups), [(0, 2), (0, 5), (0, 7)]);
    expect(need.size(groups.length), 3);
    expect(need.has(2, 5), isFalse);
  });

  test('a join that crosses it meets it; one inside keeps it, renamed', () {
    const need = CrossNeed({0, 5});
    expect(need.afterJoin(0, 2), isNull);
    expect((need.afterJoin(2, 7)! as CrossNeed).inside, {0, 5});
    expect((need.afterJoin(0, 5)! as CrossNeed).inside, {0});
  });

  test('a touch need is met by any wire on its groups', () {
    const need = TouchNeed({5});
    expect(need.pairs(groups), [(0, 5), (2, 5), (5, 7)]);
    expect(need.size(groups.length), 3);
    expect(need.afterJoin(2, 7), same(need));
    expect(need.afterJoin(2, 5), isNull);
  });

  test('an any need is met by any part', () {
    const need = AnyNeed([
      CrossNeed({0}),
      CrossNeed({7}),
    ]);
    expect(need.has(2, 7), isTrue);
    expect(need.has(2, 5), isFalse);
    expect(need.afterJoin(0, 2), isNull);
  });

  test('disjoint sets bound the wires: one wire crosses two at most', () {
    expect(
      Need.wiresFor(const [
        CrossNeed({0}),
        CrossNeed({2}),
        CrossNeed({5}),
        CrossNeed({0, 2}), // overlaps, not counted
        TouchNeed({7}),
      ]),
      2,
    );
  });
}
