import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/features/town/data/datasources/level_catalog_data_source.dart';
import 'package:ohmly/features/town/data/models/level_entry_model.dart';
import 'package:ohmly/features/town/data/repositories/level_catalog_repository_impl.dart';

import '../../../../helpers/fakes.dart';

class _Source implements LevelCatalogDataSource {
  _Source(this.read);

  final Future<List<LevelEntryModel>> Function() read;

  @override
  Future<List<LevelEntryModel>> readAll() => read();
}

void main() {
  test('maps the files to level entries', () async {
    final repo = LevelCatalogRepositoryImpl(
      _Source(() async => const [LevelEntryModel(id: 'c01_l01', title: 'One')]),
      RecordingErrorReporter(),
    );
    final levels = (await repo.loadAll()).when(ok: (l) => l, err: (_) => null);
    expect(levels, [levelEntry('c01_l01', title: 'One')]);
  });

  test('a bad level id becomes a ContentFailure, not a crash', () async {
    final reporter = RecordingErrorReporter();
    final repo = LevelCatalogRepositoryImpl(
      _Source(() async => const [LevelEntryModel(id: 'x', title: 'X')]),
      reporter,
    );
    final failure = (await repo.loadAll()).when(ok: (_) => null, err: (f) => f);
    expect(failure, isA<ContentFailure>());
    expect(reporter.errors, isEmpty);
  });

  test('anything unexpected is reported', () async {
    final reporter = RecordingErrorReporter();
    final repo = LevelCatalogRepositoryImpl(
      _Source(() async => throw StateError('boom')),
      reporter,
    );
    final failure = (await repo.loadAll()).when(ok: (_) => null, err: (f) => f);
    expect(failure, isA<UnexpectedFailure>());
    expect(reporter.errors, hasLength(1));
  });

  test('content errors are not reported as crashes', () async {
    final reporter = RecordingErrorReporter();
    final repo = LevelCatalogRepositoryImpl(
      _Source(() async => throw const ContentException('gone')),
      reporter,
    );
    expect(
      (await repo.loadAll()).when(ok: (_) => null, err: (f) => f),
      isA<ContentFailure>(),
    );
    expect(reporter.errors, isEmpty);
  });
}
