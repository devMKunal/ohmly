import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/features/town/domain/usecases/build_town.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

void main() {
  final levels = [
    levelEntry('c01_l01'),
    levelEntry('c01_l02'),
    levelEntry('c06_l04'),
    levelEntry('c07_l01'),
  ];
  const two = Bulbs(solved: true, withinPar: true, noHints: false);

  test('next home: first unsolved, then first missing a bulb', () {
    var area = const BuildTown()(levels, {
      'c01_l01': progressFor('c01_l01', bulbs: two),
    }).area(1);
    expect(area.next!.number, 2);

    area = const BuildTown()(levels, {
      'c01_l01': progressFor('c01_l01', bulbs: two),
      'c01_l02': progressFor('c01_l02'),
    }).area(1);
    expect(area.next!.number, 1);

    area = const BuildTown()(levels, {
      'c01_l01': progressFor('c01_l01'),
      'c01_l02': progressFor('c01_l02'),
    }).area(1);
    expect(area.next, isNull);
  });

  test('current chapter: the first open one with a level to solve', () {
    final fresh = const BuildTown()(levels, {});
    expect(fresh.current.chapter, 1);

    final on = const BuildTown()(levels, {
      'c01_l01': progressFor('c01_l01', bulbs: two),
      'c01_l02': progressFor('c01_l02'),
      'c06_l04': progressFor('c06_l04'),
    });
    // Chapter 1 still misses a bulb, but chapter 7 has a level to solve.
    expect(on.current.chapter, 7);
  });

  test('light share grows with bulbs, out of 24', () {
    final area = const BuildTown()(levels, {
      'c01_l01': progressFor('c01_l01'),
      'c01_l02': progressFor('c01_l02', bulbs: two),
    }).area(1);
    expect(area.bulbs, 5);
    expect(area.lightShare, closeTo(5 / 24, 1e-9));
    expect(area.solved, 2);
    expect(area.playable, 2);
  });

  test('canPlay follows the chapter locks', () {
    final town = const BuildTown()(levels, {});
    expect(town.contains('c06_l04'), isTrue);
    expect(town.contains('demo_one_lamp'), isFalse);
    expect(town.canPlay('c01_l02'), isTrue);
    expect(town.canPlay('c06_l04'), isFalse);
    expect(town.area(6).isOpen, isFalse);
  });
}
