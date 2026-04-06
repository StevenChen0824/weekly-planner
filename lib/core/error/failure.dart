// Run: dart run build_runner build --delete-conflicting-outputs
import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

/// Immutable failure type used as the error channel in repository/service results.
/// Prefer returning Failure over throwing exceptions in the application layer.
@freezed
class Failure with _$Failure {
  const factory Failure.network({
    required String message,
    String? code,
  }) = NetworkFailure;

  const factory Failure.database({
    required String message,
    String? code,
  }) = DatabaseFailure;

  const factory Failure.auth({
    required String message,
    String? code,
  }) = AuthFailure;

  const factory Failure.validation({
    required String message,
    String? code,
  }) = ValidationFailure;

  const factory Failure.notFound({
    required String message,
    String? code,
  }) = NotFoundFailure;

  const factory Failure.unknown({
    required String message,
    String? code,
  }) = UnknownFailure;
}
