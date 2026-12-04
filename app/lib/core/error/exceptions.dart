/// Exceptions thrown inside the data layer only. [guard] maps each one to
/// its [Failure]; nothing above the data layer catches these.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class ContentException extends AppException {
  const ContentException(super.message);
}

final class StorageException extends AppException {
  const StorageException(super.message);
}

final class OfflineException extends AppException {
  const OfflineException(super.message);
}
