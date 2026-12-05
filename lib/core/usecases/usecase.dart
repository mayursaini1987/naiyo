import 'package:naiyo/core/utils/result.dart';

/// Base contract for Clean Architecture domain use cases.
abstract interface class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

/// Marker parameter for use cases that require no arguments.
final class NoParams {
  const NoParams();
}
