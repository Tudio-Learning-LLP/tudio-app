import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../../security/log_redactor.dart';

/// Development-only HTTP logging interceptor with automatic redaction of
/// sensitive headers and payload fields.
class RedactingLoggingInterceptor extends Interceptor {
  RedactingLoggingInterceptor({required this.enabled});

  final bool enabled;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (enabled) {
      final safeHeaders = LogRedactor.redactHeaders(options.headers);
      final safeBody = LogRedactor.redactPayload(options.data);
      final safePath = LogRedactor.redactUriPath(options.path);
      developer.log(
        'HTTP ${options.method} $safePath | headers=$safeHeaders | body=$safeBody',
        name: 'TudioHttp',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (enabled) {
      final safePath = LogRedactor.redactUriPath(response.requestOptions.path);
      developer.log('HTTP ${response.statusCode} $safePath', name: 'TudioHttp');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (enabled) {
      final safePath = LogRedactor.redactUriPath(err.requestOptions.path);
      final data = err.response?.data;
      String? requestId;
      String? code;
      if (data is Map && data['error'] is Map) {
        final e = data['error'] as Map;
        if (e['requestId'] is String) requestId = e['requestId'] as String;
        if (e['code'] is String) code = e['code'] as String;
      }
      developer.log(
        'HTTP ERROR ${err.response?.statusCode ?? 'NO_STATUS'} $safePath '
        '(${err.type.name}) code=${code ?? '-'} requestId=${requestId ?? '-'}',
        name: 'TudioHttp',
      );
    }
    handler.next(err);
  }
}
