import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/progress/domain/repositories/progress_repository.dart';
import 'package:ohmly/features/town/domain/entities/town.dart';
import 'package:ohmly/features/town/domain/usecases/build_town.dart';
import 'package:ohmly/features/town/domain/usecases/load_town.dart';

import '../../../../helpers/fakes.dart';

class _MockProgress extends Mock implements ProgressRepository {}

void main() {
  late _MockProgress progress;
  late FakeLevelCatalog catalog;

  setUp(() {
    progress = _MockProgress();
    catalog = FakeLevelCatalog([levelEntry('c01_l01')]);
    when(() => progress.loadAll())
        .thenAnswer((_) async => Ok({'c01_l01': progressFor('c01_l01')}));
  });

  LoadTown build() => LoadTown(catalog, progress, const BuildTown());

  test('builds the town from the levels and saved progress', () async {
    final town = (await build()()).when(ok: (t) => t, err: (_) => null)!;
    expect(town.area(1).state, AreaState.open);
    expect(town.bulbs, 3);
  });

  test('unreadable progress shows the town unlit', () async {
    when(() => progress.loadAll())
        .thenAnswer((_) async => const Err(StorageFailure()));
    final town = (await build()()).when(ok: (t) => t, err: (_) => null)!;
    expect(town.bulbs, 0);
  });

  test('unreadable levels fail', () async {
    catalog.failure = const ContentFailure();
    final result = await build()();
    expect(result.when(ok: (_) => null, err: (f) => f), const ContentFailure());
  });
}
