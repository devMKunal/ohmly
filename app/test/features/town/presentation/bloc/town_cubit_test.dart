import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/town/domain/usecases/build_town.dart';
import 'package:ohmly/features/town/domain/usecases/load_town.dart';
import 'package:ohmly/features/town/presentation/bloc/town_cubit.dart';
import 'package:ohmly/features/town/presentation/bloc/town_state.dart';

import '../../../../helpers/fakes.dart';

class _MockLoadTown extends Mock implements LoadTown {}

void main() {
  late _MockLoadTown loadTown;
  final town = const BuildTown()([levelEntry('c01_l01')], {});

  setUp(() => loadTown = _MockLoadTown());

  blocTest<TownCubit, TownState>(
    'emits the town',
    setUp: () => when(() => loadTown()).thenAnswer((_) async => Ok(town)),
    build: () => TownCubit(loadTown),
    act: (c) => c.load(),
    expect: () => [TownReady(town)],
  );

  blocTest<TownCubit, TownState>(
    'emits the failure',
    setUp: () =>
        when(() => loadTown())
            .thenAnswer((_) async => const Err(ContentFailure())),
    build: () => TownCubit(loadTown),
    act: (c) => c.load(),
    expect: () => [const TownFailed(ContentFailure())],
  );

  test('a load that ends after the page closed emits nothing', () async {
    when(() => loadTown()).thenAnswer((_) async => Ok(town));
    final cubit = TownCubit(loadTown);
    final loading = cubit.load();
    await cubit.close();
    await expectLater(loading, completes);
    expect(cubit.state, const TownLoading());
  });
}
