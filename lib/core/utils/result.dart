import 'package:naiyo/core/errors/failures.dart';

/// Lightweight Dart 3 result type replacing external Either wrappers.
sealed class Result<T> {
  const Result();

  R fold<R>({
    required R Function(Failure failure) onFailure,
    required R Function(T data) onSuccess,
  }) {
    return switch (this) {
      Success<T>(:final data) => onSuccess(data),
      ResultError<T>(:final failure) => onFailure(failure),
    };
  }

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is ResultError<T>;
}

final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

final class ResultError<T> extends Result<T> {
  const ResultError(this.failure);

  final Failure failure;
}
