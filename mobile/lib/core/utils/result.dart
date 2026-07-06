import 'package:freezed_annotation/freezed_annotation.dart';

part 'result.freezed.dart';

/// A lightweight `Either`-style result type. Repositories return
/// `Result<T>` instead of throwing, so callers (Riverpod controllers) are
/// forced to handle failure explicitly rather than relying on try/catch
/// scattered through the presentation layer. Deliberately hand-rolled
/// instead of pulling in `fpdart`/`dartz` — this is the entire surface area
/// we need, and it keeps the dependency graph small.
@freezed
sealed class Result<T> with _$Result<T> {
  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(Failure failure) = ResultFailure<T>;
}

/// A typed failure — every repository maps thrown exceptions (DioException,
/// FormatException, etc.) into one of these so the UI layer can render a
/// specific message/state instead of a generic "something went wrong".
@freezed
sealed class Failure with _$Failure {
  const factory Failure.network(String message) = NetworkFailure;
  const factory Failure.unauthorized(String message) = UnauthorizedFailure;
  const factory Failure.notFound(String message) = NotFoundFailure;
  const factory Failure.validation(String message) = ValidationFailure;
  const factory Failure.server(String message) = ServerFailure;
  const factory Failure.unknown(String message) = UnknownFailure;
}

/// Convenience accessors on top of freezed's generated `when`/`map` methods
/// (which already give exhaustive pattern matching — see AuthController for
/// an example using `result.when(success: ..., failure: ...)` directly).
extension ResultX<T> on Result<T> {
  bool get isSuccess => this is Success<T>;

  T? get dataOrNull => switch (this) {
        Success<T>(:final data) => data,
        ResultFailure<T>() => null,
      };

  Failure? get failureOrNull => switch (this) {
        Success<T>() => null,
        ResultFailure<T>(:final failure) => failure,
      };
}
