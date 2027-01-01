import 'package:flutter/foundation.dart';

import '../errors/app_exception.dart';

/// Typed failure categories matching the Tudio API error envelope:
/// `{ "error": { "code": "...", "message": "...", "requestId": "...", "details": [] } }`.
enum AppFailureKind {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validation,
  rateLimited,
  server,
  unknown,
}

/// Structured API failure preserving backend `code`, `message`, `requestId`,
/// and optional field-level `details[]`.
@immutable
class AppFailure {
  const AppFailure({
    required this.kind,
    required this.message,
    this.code,
    this.requestId,
    this.statusCode,
    this.details = const <Object?>[],
  });

  final AppFailureKind kind;
  final String message;
  final String? code;
  final String? requestId;
  final int? statusCode;

  /// UNKNOWN exact detail element shape across all endpoints — kept raw.
  final List<Object?> details;

  /// Parses an HTTP status + response body defensively without ever throwing.
  factory AppFailure.fromResponse({
    required int statusCode,
    required Object? body,
  }) {
    String? code;
    String? message;
    String? requestId;
    var details = const <Object?>[];

    if (body is Map) {
      final err = body['error'];
      if (err is Map) {
        if (err['code'] is String) code = err['code'] as String;
        if (err['message'] is String) message = err['message'] as String;
        if (err['requestId'] is String) {
          requestId = err['requestId'] as String;
        }
        final rawDetails = err['details'];
        if (rawDetails is List) {
          details = List<Object?>.unmodifiable(rawDetails);
        }
      }
    }

    final kind = switch (statusCode) {
      400 || 422 => AppFailureKind.validation,
      401 => AppFailureKind.unauthorized,
      403 => AppFailureKind.forbidden,
      404 => AppFailureKind.notFound,
      409 => AppFailureKind.conflict,
      429 => AppFailureKind.rateLimited,
      >= 500 => AppFailureKind.server,
      _ => AppFailureKind.unknown,
    };

    return AppFailure(
      kind: kind,
      message: (message != null && message.trim().isNotEmpty)
          ? message.trim()
          : _defaultMessageFor(kind),
      code: code,
      requestId: requestId,
      statusCode: statusCode,
      details: details,
    );
  }

  static String _defaultMessageFor(AppFailureKind kind) {
    return switch (kind) {
      AppFailureKind.network =>
        'Unable to connect. Please check your internet connection.',
      AppFailureKind.timeout => 'The request timed out. Please try again.',
      AppFailureKind.unauthorized =>
        'Your session has expired. Please sign in again.',
      AppFailureKind.forbidden => 'You do not have access to this content.',
      AppFailureKind.notFound => 'The requested content could not be found.',
      AppFailureKind.conflict =>
        'This action conflicts with the current state. Please refresh.',
      AppFailureKind.validation => 'Please check your input and try again.',
      AppFailureKind.rateLimited =>
        'Too many attempts. Please wait a moment and try again.',
      AppFailureKind.server =>
        'Something went wrong on our side. Please try again later.',
      AppFailureKind.unknown => 'An unexpected error occurred.',
    };
  }

  /// Maps this structured failure to the app's existing sealed [AppException],
  /// storing `this` in `cause` so callers can inspect `requestId`/`details`.
  AppException toAppException() {
    return switch (kind) {
      AppFailureKind.network => NetworkException(
        userMessage: message,
        code: code,
        cause: this,
      ),
      AppFailureKind.timeout => TimeoutException(
        userMessage: message,
        code: code,
        cause: this,
      ),
      AppFailureKind.unauthorized => AuthException(
        userMessage: message,
        code: code,
        cause: this,
      ),
      AppFailureKind.forbidden => ForbiddenException(
        userMessage: message,
        code: code,
        cause: this,
      ),
      AppFailureKind.notFound => NotFoundException(
        userMessage: message,
        code: code,
        cause: this,
      ),
      AppFailureKind.validation => ValidationException(
        userMessage: message,
        code: code,
        cause: this,
      ),
      AppFailureKind.conflict ||
      AppFailureKind.rateLimited ||
      AppFailureKind.server => ServerException(
        userMessage: message,
        code: code,
        cause: this,
      ),
      AppFailureKind.unknown => UnknownException(
        userMessage: message,
        code: code,
        cause: this,
      ),
    };
  }
}
