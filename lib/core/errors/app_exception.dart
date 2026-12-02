/// Base exception type for structured domain, database, and platform errors.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause, this.stackTrace});

  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType: $message';
}

/// Raised when user input or model invariants fail validation.
final class ValidationException extends AppException {
  const ValidationException(super.message, {super.cause, super.stackTrace});
}

/// Raised when local SQLite / Drift operations fail.
final class DatabaseException extends AppException {
  const DatabaseException(super.message, {super.cause, super.stackTrace});
}

/// Raised when native alarm scheduling or permission bridges fail.
final class AlarmPlatformException extends AppException {
  const AlarmPlatformException(
    super.message, {
    this.code,
    super.cause,
    super.stackTrace,
  });

  final String? code;
}
