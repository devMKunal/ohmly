import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/progress/domain/entities/level_progress.dart';
import 'package:ohmly/features/room/domain/usecases/load_chapter_progress.dart';
import 'package:ohmly/features/town/domain/usecases/build_town.dart';
import 'package:ohmly/features/town/domain/usecases/load_town.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../helpers/fakes.dart';

class _MockLoadTown extends Mock implements LoadTown {}

void main() {
  late _MockLoadTown loadTown;
  late LoadChapterProgress load;
  final shipped = ['c01_l01', 'c01_l02', 'c01_l08'].map(levelEntry).toList();

  void town(Map<String, LevelProgress> progress) =>
      when(() => loadTown())
          .thenAnswer((_) async => Ok(const BuildTown()(shipped, progress)));

  setUp(() {
    loadTown = _MockLoadTown();
    load = LoadChapterProgress(loadTown);
  });

  test(
    'each home\'s saved bulbs, null where not built, and this home',
    () async {
      const two = Bulbs(solved: true, withinPar: true, noHints: false);
      town({'c01_l02': progressFor('c01_l02', bulbs: two)});
      final p = (await load('c01_l02'))!;
      expect(p.chapter, 1);
      expect(p.current, 2);
      expect(p.homes, hasLength(8));
      expect(p.homes[0], Bulbs.none);
      expect(p.homes[1], two);
      expect(p.homes[2], isNull);
      expect(p.homes[7], Bulbs.none);
      expect(p.lit, 1);
      expect(p.justCompleted, isFalse);
    },
  );

  test('null for showcase rooms, unknown levels or without a town', () async {
    town({});
    expect(await load('demo_one_lamp'), isNull);
    expect(await load('c01_l05'), isNull);
    when(() => loadTown())
        .thenAnswer((_) async => const Err(StorageFailure('x')));
    expect(await load('c01_l01'), isNull);
  });
}
