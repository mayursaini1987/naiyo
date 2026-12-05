/// Exceptions thrown by data sources and mapped to [Failure] in repositories.
class ServerException implements Exception {
  const ServerException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;
}

class CacheException implements Exception {
  const CacheException(this.message);

  final String message;
}

class ValidationException implements Exception {
  const ValidationException(this.message);

  final String message;
}
