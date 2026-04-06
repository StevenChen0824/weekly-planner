/// Base sealed class for all application-level exceptions.
/// Catch subtypes via pattern matching:
///   switch (e) {
///     case NetworkException() => ...,
///     case AuthException()    => ...,
///   }
sealed class AppException implements Exception {
  const AppException({required this.message, this.code});

  final String message;

  /// Optional error code (e.g. HTTP status, Supabase error code).
  final String? code;

  @override
  String toString() => '$runtimeType(message: $message, code: $code)';
}

final class NetworkException extends AppException {
  const NetworkException({required super.message, super.code});
}

final class DatabaseException extends AppException {
  const DatabaseException({required super.message, super.code});
}

final class AuthException extends AppException {
  const AuthException({required super.message, super.code});
}

final class ValidationException extends AppException {
  const ValidationException({required super.message, super.code});
}

final class NotFoundException extends AppException {
  const NotFoundException({required super.message, super.code});
}
