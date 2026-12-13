import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_config.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/core/utils/result.dart';

/// `package:dio` implementation of [ApiClient] wired to the NAIYO PHP backend.
final class DioApiClient implements ApiClient {
  DioApiClient({
    required StorageService storageService,
    Dio? dio,
    String? baseUrl,
    this.timeout = ApiConfig.requestTimeout,
    bool enableLogging = kDebugMode,
  }) : baseUrl = baseUrl != null ? _normalizeBaseUrl(baseUrl) : null,
       _dio = _configureDio(
         dio: dio,
         storageService: storageService,
         baseUrl: baseUrl,
         timeout: timeout,
         enableLogging: enableLogging,
       );

  final Dio _dio;
  final String? baseUrl;
  final Duration timeout;

  @override
  Future<Result<Map<String, dynamic>>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) {
    return _send(
      () => _dio.get<dynamic>(
        _normalizePath(path),
        queryParameters: queryParameters,
      ),
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) {
    return _send(
      () => _dio.post<dynamic>(
        _normalizePath(path),
        data: body ?? const <String, dynamic>{},
        queryParameters: queryParameters,
        options: Options(
          contentType: 'application/json; charset=UTF-8',
          sendTimeout: timeout,
        ),
      ),
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) {
    return _send(
      () => _dio.put<dynamic>(
        _normalizePath(path),
        data: body ?? const <String, dynamic>{},
        queryParameters: queryParameters,
        options: Options(
          contentType: 'application/json; charset=UTF-8',
          sendTimeout: timeout,
        ),
      ),
    );
  }

  /// Releases underlying HTTP client resources.
  void close({bool force = false}) => _dio.close(force: force);

  static Dio _configureDio({
    required Dio? dio,
    required StorageService storageService,
    required String? baseUrl,
    required Duration timeout,
    required bool enableLogging,
  }) {
    final resolvedBaseUrl = _resolveBaseUrl(baseUrl: baseUrl, dio: dio);
    final instance =
        dio ??
        Dio(
          BaseOptions(
            baseUrl: resolvedBaseUrl,
            connectTimeout: timeout,
            receiveTimeout: timeout,
            headers: const <String, dynamic>{'Accept': 'application/json'},
            responseType: ResponseType.json,
          ),
        );

    if (dio != null) {
      instance.options
        ..baseUrl = resolvedBaseUrl
        ..connectTimeout = timeout != ApiConfig.requestTimeout
            ? timeout
            : (instance.options.connectTimeout ?? timeout)
        ..receiveTimeout = timeout != ApiConfig.requestTimeout
            ? timeout
            : (instance.options.receiveTimeout ?? timeout)
        ..responseType = ResponseType.json;
      instance.options.headers['Accept'] ??= 'application/json';
    }

    if (!instance.interceptors.any((i) => i is _AuthInterceptor)) {
      instance.interceptors.add(_AuthInterceptor(storageService));
    }
    if (enableLogging &&
        !instance.interceptors.any((i) => i is LogInterceptor)) {
      instance.interceptors.add(
        LogInterceptor(
          request: true,
          requestUrl: true,
          requestHeader: true,
          requestBody: true,
          responseUrl: true,
          responseHeader: true,
          responseBody: true,
          error: true,
          logPrint: (object) => debugPrint(object.toString()),
        ),
      );
    }
    return instance;
  }

  static String _resolveBaseUrl({required String? baseUrl, required Dio? dio}) {
    if (baseUrl != null && baseUrl.trim().isNotEmpty) {
      return _normalizeBaseUrl(baseUrl);
    }
    final dioBase = dio?.options.baseUrl.trim() ?? '';
    if (dioBase.isNotEmpty) {
      return _normalizeBaseUrl(dioBase);
    }
    return _normalizeBaseUrl(ApiConfig.baseUrl);
  }

  static String _normalizeBaseUrl(String value) {
    final trimmed = value.trim();
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  static String _normalizePath(String path) {
    final trimmed = path.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return trimmed.startsWith('/') ? trimmed : '/$trimmed';
  }

  Future<Result<Map<String, dynamic>>> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final response = await request();
      return _parseResponse(response);
    } on DioException catch (e) {
      return _handleDioException(e);
    } catch (e) {
      return ResultError(ServerFailure('Unexpected network error: $e'));
    }
  }

  Result<Map<String, dynamic>> _handleDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ResultError(
          ServerFailure('Request timed out. Please try again.'),
        );
      case DioExceptionType.badResponse:
        final response = error.response;
        if (response != null) {
          return _parseResponse(response);
        }
        return ResultError(
          ServerFailure(
            error.message ?? 'Server returned an invalid response.',
          ),
        );
      case DioExceptionType.cancel:
        return const ResultError(ServerFailure('Request was cancelled.'));
      case DioExceptionType.badCertificate:
        return const ResultError(
          ServerFailure('SSL certificate validation failed.'),
        );
      case DioExceptionType.connectionError:
        return ResultError(
          ServerFailure('Network error: ${_describeDioError(error)}'),
        );
      case DioExceptionType.unknown:
        if (error.error is FormatException) {
          return const ResultError(ServerFailure('Invalid server response.'));
        }
        return ResultError(
          ServerFailure('Network error: ${_describeDioError(error)}'),
        );
    }
  }

  String _describeDioError(DioException error) {
    final underlying = error.error?.toString().trim();
    if (underlying != null && underlying.isNotEmpty) {
      return underlying;
    }
    final message = error.message?.trim();
    if (message != null && message.isNotEmpty) {
      return message;
    }
    return 'Connection failed.';
  }

  Result<Map<String, dynamic>> _parseResponse(Response<dynamic> response) {
    final statusCode = response.statusCode ?? 0;
    final data = response.data;
    final contentTypes = response.headers[Headers.contentTypeHeader];
    final contentType = (contentTypes != null && contentTypes.isNotEmpty)
        ? contentTypes.first
        : null;
    final isJsonContent = Transformer.isJsonMimeType(contentType);

    Object? decoded;
    if (data is String && !isJsonContent) {
      final raw = data.trim();
      if (raw.isNotEmpty) {
        try {
          decoded = jsonDecode(raw);
        } on FormatException {
          return ResultError(
            ServerFailure(
              'Invalid server response (HTTP $statusCode).',
              code: '$statusCode',
            ),
          );
        }
      }
    } else {
      decoded = data;
    }

    final map = decoded is Map
        ? Map<String, dynamic>.from(decoded)
        : <String, dynamic>{'data': decoded};

    final isHttpSuccess = statusCode >= 200 && statusCode < 300;
    final isApiSuccess = map['success'] != false;

    if (isHttpSuccess && isApiSuccess) {
      return Success(map);
    }

    final rawMessage = map['message'];
    final message = rawMessage is String
        ? rawMessage.trim()
        : rawMessage?.toString().trim();
    final resolvedMessage = (message != null && message.isNotEmpty)
        ? message
        : 'Request failed with status $statusCode.';
    final code = '$statusCode';

    if (statusCode == 400 || statusCode == 422) {
      return ResultError(ValidationFailure(resolvedMessage, code: code));
    }
    return ResultError(ServerFailure(resolvedMessage, code: code));
  }
}

final class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._storage);

  final StorageService _storage;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _storage.readString(AppConstants.keyAuthToken)?.trim();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    } else {
      options.headers.remove('Authorization');
    }
    handler.next(options);
  }
}
