/// Redacts sensitive fields (tokens, OTPs, phone numbers, media URLs, PII)
/// from logs and diagnostic output.
abstract final class LogRedactor {
  static const String redactedValue = '[REDACTED]';

  static final Set<String> _sensitiveKeys = {
    'authorization',
    'token',
    'access_token',
    'refresh_token',
    'accesstoken',
    'refreshtoken',
    'mediatoken',
    'media_token',
    'downloadtoken',
    'download_token',
    'fcmtoken',
    'fcm_token',
    'receipttoken',
    'receipt_token',
    'prooftoken',
    'proof_token',
    'x-deletion-proof-token',
    'otp',
    'otpcode',
    'otp_code',
    'code',
    'pin',
    'password',
    'secret',
    'phone',
    'phone_number',
    'phonenumber',
    'phonee164',
    'guardianphone',
    'guardian_phone',
    'mobile',
    'signed_url',
    'signedurl',
    'streamurl',
    'stream_url',
    'downloadurl',
    'download_url',
    'license_key',
    'licensekey',
  };

  /// Masks a phone number for safe debug diagnostics (keeps last 2 digits).
  static String maskPhone(String phone) {
    final trimmed = phone.trim();
    if (trimmed.length <= 2) return redactedValue;
    return '***${trimmed.substring(trimmed.length - 2)}';
  }

  /// Strips query parameter values from paths when logging requests.
  static String redactUriPath(String path) {
    final uri = Uri.tryParse(path);
    if (uri == null || uri.queryParameters.isEmpty) return path;
    final redactedParams = uri.queryParameters.map(
      (k, v) => MapEntry(k, isSensitiveKey(k) ? redactedValue : v),
    );
    return uri.replace(queryParameters: redactedParams).toString();
  }

  static bool isSensitiveKey(String key) {
    final normalized = key.trim().toLowerCase();
    return _sensitiveKeys.contains(normalized);
  }

  /// Returns a redacted copy of [headers].
  static Map<String, dynamic> redactHeaders(Map<String, dynamic> headers) {
    return headers.map((key, value) {
      if (isSensitiveKey(key)) {
        return MapEntry(key, redactedValue);
      }
      return MapEntry(key, value);
    });
  }

  /// Recursively redacts sensitive keys inside JSON-like structures.
  static dynamic redactPayload(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data.map((key, value) {
        if (isSensitiveKey(key)) {
          return MapEntry(key, redactedValue);
        }
        return MapEntry(key, redactPayload(value));
      });
    }
    if (data is Map) {
      return data.map((key, value) {
        final keyStr = key.toString();
        if (isSensitiveKey(keyStr)) {
          return MapEntry(keyStr, redactedValue);
        }
        return MapEntry(keyStr, redactPayload(value));
      });
    }
    if (data is List) {
      return data.map(redactPayload).toList();
    }
    return data;
  }
}
