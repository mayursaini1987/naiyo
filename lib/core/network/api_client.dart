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
    Map<String, String>? queryParameters,
  });

  Future<Result<Map<String, dynamic>>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  });
}

/// Extracts a `Map<String, dynamic>` payload from an API envelope (`data` field).
Map<String, dynamic> extractApiMap(Map<String, dynamic> envelope) {
  final data = envelope['data'];
  if (data is Map<String, dynamic>) {
    return data;
  }
  if (data is Map) {
    return Map<String, dynamic>.from(data);
  }
  return const <String, dynamic>{};
}

/// Extracts a `List<Map<String, dynamic>>` payload from an API envelope (`data` field).
List<Map<String, dynamic>> extractApiMapList(Map<String, dynamic> envelope) {
  final data = envelope['data'];
  if (data is! List) return const <Map<String, dynamic>>[];
  return data
      .whereType<Map<dynamic, dynamic>>()
      .map(Map<String, dynamic>.from)
      .toList();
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
    Map<String, String>? queryParameters,
  }) async {
    return ResultError(
      ServerFailure('Live API endpoint not configured for POST $path.'),
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    return ResultError(
      ServerFailure('Live API endpoint not configured for PUT $path.'),
    );
  }
}
