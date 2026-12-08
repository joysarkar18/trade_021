import 'package:dio/dio.dart';
import '../error/exceptions.dart';

class NetworkExceptions {
  static AppException fromDioError(DioException dioError) {
    switch (dioError.type) {
      case DioExceptionType.connectionTimeout:
        return const NetworkException(message: 'Connection timeout with server');
      case DioExceptionType.sendTimeout:
        return const NetworkException(message: 'Send timeout with server');
      case DioExceptionType.receiveTimeout:
        return const NetworkException(message: 'Receive timeout in connection with server');
      case DioExceptionType.badCertificate:
        return const NetworkException(message: 'Bad certificate from server');
      case DioExceptionType.badResponse:
        return _handleBadResponse(dioError.response);
      case DioExceptionType.cancel:
        return const AppException(message: 'Request to server was cancelled');
      case DioExceptionType.connectionError:
        return const NetworkException(message: 'No internet connection. Please check your network.');
      case DioExceptionType.unknown:
      default:
        return AppException(
          message: dioError.message ?? 'Unexpected error occurred',
        );
    }
  }

  static AppException _handleBadResponse(Response? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;

    String message = 'Received invalid status code: $statusCode';
    Map<String, dynamic>? errors;

    if (data is Map<String, dynamic>) {
      if (data.containsKey('message') && data['message'] is String) {
        message = data['message'];
      } else if (data.containsKey('error') && data['error'] is String) {
        message = data['error'];
      }
      if (data.containsKey('errors') && data['errors'] is Map<String, dynamic>) {
        errors = data['errors'];
      }
    }

    switch (statusCode) {
      case 400:
        return ServerException(message: message, statusCode: statusCode);
      case 401:
      case 403:
        return AuthException(message: message, statusCode: statusCode);
      case 404:
        return ServerException(message: 'Resource not found: $message', statusCode: statusCode);
      case 422:
        return ValidationException(message: message, statusCode: statusCode, errors: errors);
      case 500:
      case 502:
      case 503:
        return ServerException(message: 'Internal server error: $message', statusCode: statusCode);
      default:
        return ServerException(message: message, statusCode: statusCode);
    }
  }
}
