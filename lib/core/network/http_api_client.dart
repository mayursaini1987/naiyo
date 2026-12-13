import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_config.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/result.dart';

/// `package:http` implementation of [ApiClient] wired to the NAIYO PHP backend.
final class HttpApiClient implements ApiClient {
  HttpApiClient({
    required StorageService storageService,
    http.Client? client,
    this.baseUrl,
    this.timeout = ApiConfig.requestTimeout,
  }) : _storage = storageService,
       _client = client ?? http.Client();

  final StorageService _storage;
  final http.Client _client;
  final String? baseUrl;
  final Duration timeout;

  @override
  Future<Result<Map<String, dynamic>>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) {
    final uri = _buildUri(path, queryParameters);
    return _send(
      () => _client.get(uri, headers: _buildHeaders(hasBody: false)),
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) {
    final uri = _buildUri(path, queryParameters);
    return _send(
      () => _client.post(
        uri,
        headers: _buildHeaders(hasBody: true),
        body: jsonEncode(body ?? const <String, dynamic>{}),
      ),
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) {
    final uri = _buildUri(path, queryParameters);
    return _send(
      () => _client.put(
        uri,
        headers: _buildHeaders(hasBody: true),
        body: jsonEncode(body ?? const <String, dynamic>{}),
      ),
    );
  }

  Uri _buildUri(String path, Map<String, String>? queryParameters) {
    final resolvedBase = (baseUrl ?? ApiConfig.baseUrl).trim();
    final cleanBase = resolvedBase.endsWith('/')
        ? resolvedBase.substring(0, resolvedBase.length - 1)
        : resolvedBase;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$cleanBase$cleanPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        ...queryParameters,
      },
    );
  }

  Map<String, String> _buildHeaders({required bool hasBody}) {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (hasBody) {
      headers['Content-Type'] = 'application/json; charset=UTF-8';
    }
    final token = _storage.readString(AppConstants.keyAuthToken)?.trim();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<Result<Map<String, dynamic>>> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      final response = await request().timeout(timeout);
      return _parseResponse(response);
    } on TimeoutException {
      return const ResultError(
        ServerFailure('Request timed out. Please try again.'),
      );
    } on http.ClientException catch (e) {
      return ResultError(ServerFailure('Network error: ${e.message}'));
    } catch (e) {
      return ResultError(ServerFailure('Unexpected network error: $e'));
    }
  }

  Result<Map<String, dynamic>> _parseResponse(http.Response response) {
    final raw = response.body.trim();
    Object? decoded;
    if (raw.isNotEmpty) {
      try {
        decoded = jsonDecode(raw);
      } on FormatException {
        return ResultError(
          ServerFailure(
            'Invalid server response (HTTP ${response.statusCode}).',
            code: '${response.statusCode}',
          ),
        );
      }
    }

    final map = decoded is Map
        ? Map<String, dynamic>.from(decoded)
        : <String, dynamic>{'data': decoded};

    final isHttpSuccess =
        response.statusCode >= 200 && response.statusCode < 300;
    final isApiSuccess = map['success'] != false;

    if (isHttpSuccess && isApiSuccess) {
      return Success(map);
    }

    final message = (map['message'] as String?)?.trim();
    final resolvedMessage = (message != null && message.isNotEmpty)
        ? message
        : 'Request failed with status ${response.statusCode}.';
    final code = '${response.statusCode}';

    if (response.statusCode == 400 || response.statusCode == 422) {
      return ResultError(ValidationFailure(resolvedMessage, code: code));
    }
    return ResultError(ServerFailure(resolvedMessage, code: code));
  }
}
