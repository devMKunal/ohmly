import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/progress/domain/entities/level_progress.dart';
import 'package:ohmly/features/room/domain/usecases/find_next_level.dart';
import 'package:ohmly/features/town/domain/usecases/build_town.dart';
import 'package:ohmly/features/town/domain/usecases/load_town.dart';

import '../../../helpers/fakes.dart';

class _MockLoadTown extends Mock implements LoadTown {}

void main() {
  late _MockLoadTown loadTown;
  late FindNextLevel next;
  final shipped = [
    'c01_l01',
    'c01_l02',
    'c01_l08',
    'c02_l01',
    'c04_l01',
  ].map(levelEntry).toList();

  void town(Map<String, LevelProgress> progress) =>
      when(() => loadTown())
          .thenAnswer((_) async => Ok(const BuildTown()(shipped, progress)));

  setUp(() {
    loadTown = _MockLoadTown();
    next = FindNextLevel(loadTown);
  });

  test('the next built home on the same street', () async {
    town({});
    expect(await next('c01_l01'), 'c01_l02');
    expect(await next('c01_l02'), 'c01_l08');
  });

  test('after the last home: the next chapter, if it is open', () async {
    town({});
    expect(await next('c01_l08'), isNull, reason: 'chapter 2 still locked');
    town({
      for (final id in ['c01_l01', 'c01_l02', 'c01_l08']) id: progressFor(id),
    });
    expect(await next('c01_l08'), 'c02_l01');
  });

  test('chapters with no levels yet are skipped', () async {
    town({
      for (final id in ['c01_l01', 'c01_l02', 'c01_l08', 'c02_l01'])
        id: progressFor(id),
    });
    expect(await next('c02_l01'), 'c04_l01');
  });

  test(
    'none after the last level, for showcase rooms, or without a town',
    () async {
      town({});
      expect(await next('c04_l01'), isNull);
      expect(await next('demo_one_lamp'), isNull);
      when(() => loadTown())
          .thenAnswer((_) async => const Err(ContentFailure('gone')));
      expect(await next('c01_l01'), isNull);
    },
  );
}
