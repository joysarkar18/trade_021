/// Base class for application exceptions
class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException({required this.message, this.statusCode});

  @override
  String toString() => 'AppException: $message (statusCode: $statusCode)';
}

/// Thrown when server responds with an error (4xx, 5xx)
class ServerException extends AppException {
  const ServerException({required super.message, super.statusCode});
}

/// Thrown when connection fails, timeout, or no internet
class NetworkException extends AppException {
  const NetworkException({required super.message, super.statusCode});
}

/// Thrown when cache operation fails
class CacheException extends AppException {
  const CacheException({required super.message, super.statusCode});
}

/// Thrown on 401 Unauthorized or 403 Forbidden
class AuthException extends AppException {
  const AuthException({required super.message, super.statusCode});
}

/// Thrown on 422 Unprocessable Entity with field validation errors
class ValidationException extends AppException {
  final Map<String, dynamic>? errors;

  const ValidationException({
    required super.message,
    super.statusCode = 422,
    this.errors,
  });
}
