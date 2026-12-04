import 'dart:async';

import 'error_reporter.dart';
import 'exceptions.dart';
import 'failure.dart';

/// Success or a [Failure]. Repositories return this instead of throwing.
sealed class Result<T> {
  const Result();

  /// Handle both cases; the compiler checks you did.
  R when<R>({
    required R Function(T value) ok,
    required R Function(Failure failure) err,
  }) => switch (this) {
    Ok<T>(:final value) => ok(value),
    Err<T>(:final failure) => err(failure),
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

/// The single place exceptions become failures. Wrap every repository call:
///
/// ```dart
/// Future<Result<Room>> load(String id) =>
///     guard(() => _source.read(id), reporter: _reporter);
/// ```
///
/// Known [AppException]s map to their failure. Anything else is reported to
/// [reporter] and becomes an [UnexpectedFailure].
Future<Result<T>> guard<T>(
  FutureOr<T> Function() body, {
  required ErrorReporter reporter,
}) async {
  try {
    return Ok(await body());
  } on ContentException catch (e) {
    return Err(ContentFailure(e.message));
  } on StorageException catch (e) {
    return Err(StorageFailure(e.message));
  } on OfflineException catch (e) {
    return Err(OfflineFailure(e.message));
  } catch (e, st) {
    reporter.report(e, st);
    return Err(UnexpectedFailure('$e'));
  }
}
