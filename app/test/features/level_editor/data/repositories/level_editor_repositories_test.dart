import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/level_editor/data/datasources/level_export_data_source.dart';
import 'package:ohmly/features/level_editor/data/datasources/level_file_data_source.dart';
import 'package:ohmly/features/level_editor/data/datasources/level_review_data_source.dart';
import 'package:ohmly/features/level_editor/data/datasources/scene_catalog_data_source.dart';
import 'package:ohmly/features/level_editor/data/repositories/level_export_repository_impl.dart';
import 'package:ohmly/features/level_editor/data/repositories/level_library_repository_impl.dart';
import 'package:ohmly/features/level_editor/data/repositories/level_review_repository_impl.dart';
import 'package:ohmly/features/level_editor/domain/entities/exported_level.dart';
import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import '../../../../helpers/fakes.dart';

class _MockFiles extends Mock implements LevelFileDataSource {}

class _MockReview extends Mock implements LevelReviewDataSource {}

class _MockSink extends Mock implements LevelExportDataSource {}

final _level = Level(
  id: 'tiny',
  title: 'Tiny',
  fittings: const [Fitting(id: 'db', kind: FittingKinds.db, anchor: 'db')],
  given: Wiring.empty,
);

T okValue<T>(Result<T> r) =>
    r.when(ok: (v) => v, err: (f) => fail('expected Ok, got $f'));

Failure errValue<T>(Result<T> r) =>
    r.when(ok: (v) => fail('expected Err, got $v'), err: (f) => f);

void main() {
  setUpAll(() => registerFallbackValue(_level));

  group('LevelLibraryRepositoryImpl', () {
    late _MockFiles files;
    late RecordingErrorReporter reporter;
    late LevelLibraryRepositoryImpl repo;

    setUp(() {
      files = _MockFiles();
      reporter = RecordingErrorReporter();
      repo = LevelLibraryRepositoryImpl(
        files,
        const BundledSceneCatalog(),
        reporter,
      );
    });

    test('start lists level ids and scenes', () async {
      when(() => files.ids()).thenAnswer((_) async => ['a', 'b']);
      final start = okValue(await repo.start());
      expect(start.levelIds, ['a', 'b']);
      expect(start.scenes.map((s) => s.art), [
        'home_verandah',
        'home_hall',
        'home_ground_floor',
        'home_study',
        'home_bedroom',
        'stairwell_a2',
        'corridor_school',
        'godown_tunnel',
      ]);
    });

    test('open parses the file', () async {
      when(() => files.read('tiny')).thenAnswer((_) async => _level.toJson());
      expect(okValue(await repo.open('tiny')).id, 'tiny');
    });

    test('a malformed file is a ContentFailure, not reported', () async {
      when(() => files.read('bad')).thenAnswer((_) async => {'id': 'bad'});
      expect(errValue(await repo.open('bad')), isA<ContentFailure>());
      expect(reporter.errors, isEmpty);
    });

    test('a missing file is a ContentFailure', () async {
      when(() => files.ids())
          .thenThrow(const ContentException('No level index'));
      expect(errValue(await repo.start()), isA<ContentFailure>());
    });
  });

  group('LevelReviewRepositoryImpl', () {
    test('passes the review on; a crash is reported', () async {
      final source = _MockReview();
      final reporter = RecordingErrorReporter();
      final repo = LevelReviewRepositoryImpl(source, reporter);
      when(() => source.review(any()))
          .thenAnswer((_) async => const LevelReview(problems: ['x']));
      expect(okValue(await repo.review(_level)).problems, ['x']);

      when(() => source.review(any())).thenThrow(StateError('boom'));
      expect(errValue(await repo.review(_level)), isA<UnexpectedFailure>());
      expect(reporter.errors, hasLength(1));
    });
  });

  group('LevelExportRepositoryImpl', () {
    test('writes the file text under <id>.json', () async {
      final sink = _MockSink();
      when(() => sink.write(any(), any())).thenAnswer((_) async {});
      final repo = LevelExportRepositoryImpl(sink, RecordingErrorReporter());
      final file = okValue(await repo.export(_level));
      expect(file.fileName, 'tiny.json');
      expect(file.text, startsWith('{\n  "id": "tiny",'));
      verify(() => sink.write('tiny.json', file.text)).called(1);
    });

    test('a failed write is an Err', () async {
      final sink = _MockSink();
      when(() => sink.write(any(), any())).thenThrow(StateError('no'));
      final repo = LevelExportRepositoryImpl(sink, RecordingErrorReporter());
      expect(
        errValue<ExportedLevel>(await repo.export(_level)),
        isA<UnexpectedFailure>(),
      );
    });
  });
}
