import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/features/progress/data/repositories/draft_repository_impl.dart';
import 'package:ohmly/features/progress/domain/entities/wiring_draft.dart';
import 'package:ohmly/features/progress/domain/usecases/clear_draft.dart';
import 'package:ohmly/features/progress/domain/usecases/load_draft.dart';
import 'package:ohmly/features/progress/domain/usecases/save_draft.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

class _BrokenDrafts extends InMemoryDraftSource {
  @override
  Future<WiringDraft> read(String levelId) async =>
      throw const StorageException('locked');
}

void main() {
  final clock = FixedClock(DateTime.utc(2026, 12, 5));
  final wire = Wire.parse('db.P', 's1.C');

  test('save, load and clear a draft through the use cases', () async {
    final source = InMemoryDraftSource();
    final repo = DraftRepositoryImpl(source, RecordingErrorReporter());

    await SaveDraft(repo, clock)('l1', Wiring(placed: [wire]));
    expect(okValue(await LoadDraft(repo)('l1')), WiringDraft(placed: [wire]));

    await ClearDraft(repo, clock)('l1');
    expect(okValue(await LoadDraft(repo)('l1')), WiringDraft.empty);
  });

  test('hint wires are saved as locked', () async {
    final source = InMemoryDraftSource();
    final repo = DraftRepositoryImpl(source, RecordingErrorReporter());
    final hint = Wire.parse('db.N', 'lamp1.N');
    await SaveDraft(repo, clock)('l1', Wiring(placed: [wire]).lock(hint));
    expect(
      okValue(await LoadDraft(repo)('l1')),
      WiringDraft(placed: [wire, hint], locked: [hint]),
    );
  });

  test('given wires are never part of a draft', () async {
    final source = InMemoryDraftSource();
    final repo = DraftRepositoryImpl(source, RecordingErrorReporter());
    await SaveDraft(repo, clock)('l1', Wiring(given: [wire]));
    expect(source.drafts, isEmpty);
  });

  test('a storage error becomes a StorageFailure', () async {
    final repo = DraftRepositoryImpl(_BrokenDrafts(), RecordingErrorReporter());
    (await repo.load('l1')).when(
      ok: (_) => fail('expected Err'),
      err: (f) => expect(f, isA<StorageFailure>()),
    );
  });
}
