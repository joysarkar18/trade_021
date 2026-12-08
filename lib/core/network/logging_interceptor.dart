import 'dart:convert';
import 'dart:developer' as developer;
import 'package:dio/dio.dart';

/// A beautiful logger interceptor for Dio requests, responses, and errors.
class LoggingInterceptor extends Interceptor {
  final bool request;
  final bool requestHeader;
  final bool requestBody;
  final bool responseHeader;
  final bool responseBody;
  final bool error;

  LoggingInterceptor({
    this.request = true,
    this.requestHeader = true,
    this.requestBody = true,
    this.responseHeader = false,
    this.responseBody = true,
    this.error = true,
  });

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (request) {
      final buffer = StringBuffer();
      buffer.writeln('┌──────────────────────────────────────────────────────────');
      buffer.writeln('│ 🚀 [DIO REQUEST] ➜ ${options.method.toUpperCase()} ${options.uri}');
      if (requestHeader && options.headers.isNotEmpty) {
        buffer.writeln('├─ Headers:');
        options.headers.forEach((key, value) {
          buffer.writeln('│  • $key: $value');
        });
      }
      if (options.queryParameters.isNotEmpty) {
        buffer.writeln('├─ Query Parameters:');
        options.queryParameters.forEach((key, value) {
          buffer.writeln('│  • $key: $value');
        });
      }
      if (requestBody && options.data != null) {
        buffer.writeln('├─ Body:');
        buffer.writeln('│  ${_prettyJson(options.data)}');
      }
      buffer.writeln('└──────────────────────────────────────────────────────────');
      _log(buffer.toString());
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (responseBody) {
      final buffer = StringBuffer();
      final statusCode = response.statusCode ?? 0;
      final statusEmoji = statusCode >= 200 && statusCode < 300 ? '✅' : '⚠️';
      buffer.writeln('┌──────────────────────────────────────────────────────────');
      buffer.writeln('│ $statusEmoji [DIO RESPONSE] ➜ ${response.requestOptions.method} ${response.requestOptions.uri}');
      buffer.writeln('│ Status: $statusCode ${response.statusMessage ?? ''}');
      if (responseHeader && response.headers.map.isNotEmpty) {
        buffer.writeln('├─ Headers:');
        response.headers.map.forEach((key, value) {
          buffer.writeln('│  • $key: ${value.join(', ')}');
        });
      }
      if (response.data != null) {
        buffer.writeln('├─ Response Data:');
        buffer.writeln('│  ${_prettyJson(response.data)}');
      }
      buffer.writeln('└──────────────────────────────────────────────────────────');
      _log(buffer.toString());
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (error) {
      final buffer = StringBuffer();
      buffer.writeln('┌──────────────────────────────────────────────────────────');
      buffer.writeln('│ 💥 [DIO ERROR] ➜ ${err.requestOptions.method} ${err.requestOptions.uri}');
      buffer.writeln('│ Type: ${err.type}');
      buffer.writeln('│ Message: ${err.message}');
      if (err.response != null) {
        buffer.writeln('│ Status: ${err.response?.statusCode} ${err.response?.statusMessage ?? ''}');
        if (err.response?.data != null) {
          buffer.writeln('├─ Error Data:');
          buffer.writeln('│  ${_prettyJson(err.response?.data)}');
        }
      }
      buffer.writeln('└──────────────────────────────────────────────────────────');
      _log(buffer.toString());
    }
    super.onError(err, handler);
  }

  String _prettyJson(dynamic data) {
    try {
      if (data is Map || data is List) {
        const encoder = JsonEncoder.withIndent('  ');
        return encoder.convert(data).replaceAll('\n', '\n│  ');
      } else if (data is String) {
        try {
          final decoded = jsonDecode(data);
          const encoder = JsonEncoder.withIndent('  ');
          return encoder.convert(decoded).replaceAll('\n', '\n│  ');
        } catch (_) {
          return data;
        }
      }
      return data.toString();
    } catch (_) {
      return data.toString();
    }
  }

  void _log(String message) {
    developer.log(message, name: 'DioClient');
  }
}
