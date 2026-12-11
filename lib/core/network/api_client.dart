import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/utils/result.dart';

/// Contract for backend HTTP/API transport in NAIYO.
abstract interface class ApiClient {
  Future<Result<Map<String, dynamic>>> get(
    String path, {
    Map<String, String>? queryParameters,
  });

  Future<Result<Map<String, dynamic>>> post(
    String path, {
    Map<String, dynamic>? body,
  });
}

/// Default offline-safe API client placeholder ready to be backed by Dio/http.
final class StubApiClient implements ApiClient {
  const StubApiClient();

  @override
  Future<Result<Map<String, dynamic>>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    return ResultError(
      ServerFailure('Live API endpoint not configured for GET $path.'),
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    return ResultError(
      ServerFailure('Live API endpoint not configured for POST $path.'),
    );
  }
}
