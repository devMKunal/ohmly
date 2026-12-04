import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';

import '../../helpers/fakes.dart';

void main() {
  test('guard wraps a value in Ok', () async {
    final r = await guard(() => 42, reporter: RecordingErrorReporter());
    expect(r.when(ok: (v) => v, err: (_) => -1), 42);
  });

  test(
    'guard maps known exceptions to their failure without reporting',
    () async {
      final reporter = RecordingErrorReporter();
      Future<Failure> failureOf(Object e) async => (await guard<int>(
        () => throw e,
        reporter: reporter,
      )).when(ok: (_) => fail('expected Err'), err: (f) => f);

      expect(
        await failureOf(const ContentException('ch01')),
        isA<ContentFailure>(),
      );
      expect(
        await failureOf(const StorageException('db')),
        isA<StorageFailure>(),
      );
      expect(
        await failureOf(const OfflineException('ads')),
        isA<OfflineFailure>(),
      );
      expect(reporter.errors, isEmpty);
    },
  );

  test('guard reports anything unexpected', () async {
    final reporter = RecordingErrorReporter();
    final r = await guard<int>(
      () => throw StateError('boom'),
      reporter: reporter,
    );
    expect(r, isA<Err<int>>());
    expect((r as Err<int>).failure, isA<UnexpectedFailure>());
    expect(reporter.errors.single, isA<StateError>());
  });
}
