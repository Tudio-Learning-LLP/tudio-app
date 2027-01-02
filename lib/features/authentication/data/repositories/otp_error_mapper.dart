import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/app_failure.dart';

/// OTP UI state enum mapped from HTTP status and backend `error.code`.
enum OtpErrorKind {
  wrongCode,
  expired,
  locked,
  rateLimited,
  offline,
  timeout,
  validation,
  failure,
}

/// Centralized OTP error-code mapping (ONE file for all OTP codes).
///
/// The staging API guide does not yet enumerate OTP `error.code` values;
/// unknown codes are logged in debug builds only and reported to backend.
abstract final class OtpErrorMapper {
  static const Set<String> _wrongCodes = {
    'OTP_INVALID',
    'INVALID_OTP',
    'OTP_MISMATCH',
    'OTP_WRONG',
    'WRONG_OTP',
  };

  static const Set<String> _expiredCodes = {
    'OTP_EXPIRED',
    'CHALLENGE_EXPIRED',
    'OTP_CHALLENGE_EXPIRED',
  };

  static const Set<String> _lockedCodes = {
    'OTP_LOCKED',
    'OTP_MAX_ATTEMPTS',
    'MAX_ATTEMPTS_EXCEEDED',
    'ACCOUNT_LOCKED',
  };

  static const Set<String> _rateLimitedCodes = {
    'OTP_RATE_LIMITED',
    'RATE_LIMITED',
    'TOO_MANY_REQUESTS',
  };

  static OtpErrorKind mapException(AppException error) {
    if (error is NetworkException) return OtpErrorKind.offline;
    if (error is TimeoutException) return OtpErrorKind.timeout;

    final failure = error.cause is AppFailure
        ? error.cause as AppFailure
        : null;
    final code = (failure?.code ?? error.code)?.trim().toUpperCase();
    final status = failure?.statusCode;

    if (code != null && code.isNotEmpty) {
      if (_wrongCodes.contains(code)) return OtpErrorKind.wrongCode;
      if (_expiredCodes.contains(code)) return OtpErrorKind.expired;
      if (_lockedCodes.contains(code)) return OtpErrorKind.locked;
      if (_rateLimitedCodes.contains(code)) return OtpErrorKind.rateLimited;

      if (kDebugMode) {
        debugPrint(
          '[OtpErrorMapper] Unknown OTP error.code="$code" '
          'status=$status requestId=${failure?.requestId ?? '-'}',
        );
      }
    }

    if (status == 429) return OtpErrorKind.rateLimited;
    if (status == 423) return OtpErrorKind.locked;
    if (status == 410) return OtpErrorKind.expired;
    if (status == 401 || status == 400 || status == 422) {
      return error is ValidationException
          ? OtpErrorKind.validation
          : OtpErrorKind.wrongCode;
    }

    return OtpErrorKind.failure;
  }

  static String messageFor(OtpErrorKind kind, {String? fallback}) {
    return switch (kind) {
      OtpErrorKind.wrongCode => 'Incorrect code. Please check and try again.',
      OtpErrorKind.expired =>
        'This code has expired. Please request a new one.',
      OtpErrorKind.locked =>
        'Too many incorrect attempts. Please try again later.',
      OtpErrorKind.rateLimited => 'Please wait before requesting another code.',
      OtpErrorKind.offline =>
        'You appear to be offline. Check your connection and try again.',
      OtpErrorKind.timeout => 'Request timed out. Please try again.',
      OtpErrorKind.validation => fallback ?? 'Enter a valid 6-digit code.',
      OtpErrorKind.failure =>
        fallback ?? 'Something went wrong. Please try again.',
    };
  }
}
