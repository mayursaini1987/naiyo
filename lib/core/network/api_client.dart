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

const List<String> _nestedListKeys = <String>[
  'studios',
  'salons',
  'items',
  'results',
  'records',
  'bookings',
  'notifications',
  'staff',
  'services',
  'data',
];

/// Converts a raw decoded JSON value ([List], PHP numeric-keyed [Map], or wrapped [Map])
/// into a `List<Map<String, dynamic>>`.
List<Map<String, dynamic>> coerceApiMapList(Object? raw) {
  if (raw is List) {
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map(Map<String, dynamic>.from)
        .toList();
  }
  if (raw is Map) {
    for (final key in _nestedListKeys) {
      if (!raw.containsKey(key)) continue;
      final nested = raw[key];
      if (nested is List || nested is Map) {
        final extracted = coerceApiMapList(nested);
        if (extracted.isNotEmpty) return extracted;
      }
    }
    if (raw.isNotEmpty && raw.values.every((value) => value is Map)) {
      return raw.values
          .whereType<Map<dynamic, dynamic>>()
          .map(Map<String, dynamic>.from)
          .toList();
    }
  }
  return const <Map<String, dynamic>>[];
}

/// Extracts a `List<Map<String, dynamic>>` payload from an API envelope (`data` field).
List<Map<String, dynamic>> extractApiMapList(Map<String, dynamic> envelope) {
  final fromData = coerceApiMapList(envelope['data']);
  if (fromData.isNotEmpty) return fromData;
  for (final key in _nestedListKeys) {
    if (key == 'data') continue;
    final fromRoot = coerceApiMapList(envelope[key]);
    if (fromRoot.isNotEmpty) return fromRoot;
  }
  return const <Map<String, dynamic>>[];
}

/// Default offline-safe API client placeholder ready to be backed by Dio.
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
