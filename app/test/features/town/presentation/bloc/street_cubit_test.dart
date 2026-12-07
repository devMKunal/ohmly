import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/town/domain/usecases/build_town.dart';
import 'package:ohmly/features/town/domain/usecases/load_town.dart';
import 'package:ohmly/features/town/presentation/bloc/street_cubit.dart';
import 'package:ohmly/features/town/presentation/bloc/street_state.dart';

import '../../../../helpers/fakes.dart';

class _MockLoadTown extends Mock implements LoadTown {}

void main() {
  late _MockLoadTown loadTown;
  final town = const BuildTown()(
    [levelEntry('c01_l01'), levelEntry('c01_l02')],
    {'c01_l01': progressFor('c01_l01')},
  );

  setUp(() {
    loadTown = _MockLoadTown();
    when(() => loadTown()).thenAnswer((_) async => Ok(town));
  });

  blocTest<StreetCubit, StreetState>(
    "emits the chapter's street",
    build: () => StreetCubit(loadTown),
    act: (c) => c.load(1),
    expect: () => [StreetReady(town.area(1))],
  );

  blocTest<StreetCubit, StreetState>(
    'an arrival flies once, then clears',
    build: () => StreetCubit(loadTown),
    act: (c) async {
      await c.load(1, arriving: 'c01_l01');
      c
        ..arrivalShown()
        ..arrivalShown();
    },
    expect: () => [
      StreetReady(town.area(1), arriving: 'c01_l01'),
      StreetReady(town.area(1)),
    ],
  );

  blocTest<StreetCubit, StreetState>(
    'emits the failure',
    setUp: () =>
        when(() => loadTown())
            .thenAnswer((_) async => const Err(ContentFailure())),
    build: () => StreetCubit(loadTown),
    act: (c) => c.load(1),
    expect: () => [const StreetFailed(ContentFailure())],
  );
}
