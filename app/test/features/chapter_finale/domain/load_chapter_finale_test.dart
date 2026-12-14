import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/chapter_finale/domain/usecases/load_chapter_finale.dart';
import 'package:ohmly/features/progress/domain/entities/level_progress.dart';
import 'package:ohmly/features/town/domain/usecases/build_town.dart';
import 'package:ohmly/features/town/domain/usecases/load_town.dart';

import '../../../helpers/fakes.dart';

class _MockLoadTown extends Mock implements LoadTown {}

void main() {
  late _MockLoadTown loadTown;
  late LoadChapterFinale load;
  final ch1 = [for (var n = 1; n <= 8; n++) 'c01_l0$n'];
  final all = {for (final id in ch1) id: progressFor(id)};

  void town(List<String> ids, Map<String, LevelProgress> progress) =>
      when(() => loadTown()).thenAnswer(
        (_) async =>
            Ok(const BuildTown()(ids.map(levelEntry).toList(), progress)),
      );

  setUp(() {
    loadTown = _MockLoadTown();
    load = LoadChapterFinale(loadTown);
  });

  test('the area and the next built chapter, skipping empty ones', () async {
    town([...ch1, 'c03_l01'], all);
    final finale = okValue(await load(1));
    expect(finale.area.chapter, 1);
    expect(finale.area.solved, 8);
    expect(finale.nextArea?.chapter, 3);
  });

  test('no next area when none is built yet', () async {
    town(ch1, all);
    expect(okValue(await load(1)).nextArea, isNull);
  });

  test('a failed town is a failure', () async {
    when(() => loadTown())
        .thenAnswer((_) async => const Err(StorageFailure('x')));
    expect(await load(1), isA<Err<Object>>());
  });
}
