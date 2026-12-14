import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/chapter_finale/domain/entities/chapter_finale.dart';
import 'package:ohmly/features/chapter_finale/domain/usecases/load_chapter_finale.dart';
import 'package:ohmly/features/chapter_finale/presentation/bloc/chapter_finale_cubit.dart';
import 'package:ohmly/features/chapter_finale/presentation/bloc/chapter_finale_state.dart';
import 'package:ohmly/features/town/domain/usecases/build_town.dart';

import '../../../../helpers/fakes.dart';

class _MockLoad extends Mock implements LoadChapterFinale {}

void main() {
  late _MockLoad load;
  final finale = ChapterFinale(
    area: const BuildTown()([levelEntry('c01_l01')], const {}).area(1),
  );

  setUp(() => load = _MockLoad());

  blocTest<ChapterFinaleCubit, ChapterFinaleState>(
    'loads the chapter\'s finale',
    setUp: () => when(() => load(1)).thenAnswer((_) async => Ok(finale)),
    build: () => ChapterFinaleCubit(load),
    act: (c) => c.load(1),
    expect: () => [ChapterFinaleReady(finale)],
  );

  blocTest<ChapterFinaleCubit, ChapterFinaleState>(
    'a failure shows as failed',
    setUp: () =>
        when(() => load(1))
            .thenAnswer((_) async => const Err(StorageFailure())),
    build: () => ChapterFinaleCubit(load),
    act: (c) => c.load(1),
    expect: () => [const ChapterFinaleFailed(StorageFailure())],
  );
}
