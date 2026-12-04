import 'package:equatable/equatable.dart';

/// Every expected problem the app can show, as a value. The data layer turns
/// exceptions into these in one place ([guard]); blocs and screens only ever
/// see a [Failure], never an exception.
///
/// [messageKey] is the l10n key the screen shows (ARB files arrive in
/// week 6); [detail] is for logs only, never shown to students.
sealed class Failure extends Equatable {
  const Failure(this.messageKey, [this.detail]);

  final String messageKey;
  final String? detail;

  @override
  List<Object?> get props => [runtimeType, messageKey, detail];
}

/// A bundled level, scene or learning file is missing or malformed.
final class ContentFailure extends Failure {
  const ContentFailure([String? detail]) : super('errorContent', detail);
}

/// The on-device database could not read or write.
final class StorageFailure extends Failure {
  const StorageFailure([String? detail]) : super('errorStorage', detail);
}

/// An online-only service (ads, Pro, updates) is unreachable. Callers fall
/// back quietly; this is never a blocking error.
final class OfflineFailure extends Failure {
  const OfflineFailure([String? detail]) : super('errorOffline', detail);
}

/// Anything we did not expect. Reported to Crashlytics.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([String? detail]) : super('errorUnexpected', detail);
}
