import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/secure_storage.dart';

/// Immutable snapshot of stored auth tokens and expiry metadata.
@immutable
class StoredAuthTokens {
  const StoredAuthTokens({
    required this.accessToken,
    required this.refreshToken,
    this.accessTokenExpiryUtc,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime? accessTokenExpiryUtc;

  /// Returns `true` when the access token expires within [buffer] (default 60s).
  bool shouldRefreshProactively({
    required DateTime nowUtc,
    Duration buffer = const Duration(seconds: 60),
  }) {
    final expiry = accessTokenExpiryUtc;
    if (expiry == null) return false;
    return !nowUtc.isBefore(expiry.subtract(buffer));
  }
}

/// Secure storage wrapper for accessToken, refreshToken, and access expiry.
///
/// Uses [SecureStorageService] (`FlutterSecureStorage`) — never plain prefs.
class TokenStore {
  TokenStore(this._storage);

  final SecureStorageService _storage;

  static const String expiryKey = 'auth_access_token_expiry_utc';

  Future<StoredAuthTokens?> readTokens() async {
    final access = await _storage.read(SecureStorageKeys.accessToken);
    final refresh = await _storage.read(SecureStorageKeys.refreshToken);
    if (access == null ||
        access.isEmpty ||
        refresh == null ||
        refresh.isEmpty) {
      return null;
    }
    final expiryRaw = await _storage.read(expiryKey);
    final expiry = expiryRaw != null
        ? DateTime.tryParse(expiryRaw)?.toUtc()
        : null;
    return StoredAuthTokens(
      accessToken: access,
      refreshToken: refresh,
      accessTokenExpiryUtc: expiry,
    );
  }

  Future<String?> readAccessToken() =>
      _storage.read(SecureStorageKeys.accessToken);

  Future<String?> readRefreshToken() =>
      _storage.read(SecureStorageKeys.refreshToken);

  /// Persists rotated access + refresh tokens and expiry together.
  ///
  /// Both token writes are issued together so consumers never observe an old
  /// refresh token paired with a new access token after an await boundary.
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    required int expiresInSeconds,
    DateTime? nowUtc,
  }) async {
    final now = (nowUtc ?? DateTime.now()).toUtc();
    final expiry = now.add(Duration(seconds: expiresInSeconds));
    await Future.wait([
      _storage.write(SecureStorageKeys.accessToken, accessToken),
      _storage.write(SecureStorageKeys.refreshToken, refreshToken),
      _storage.write(expiryKey, expiry.toIso8601String()),
    ]);
  }

  Future<void> clear() async {
    await Future.wait([
      _storage.delete(SecureStorageKeys.accessToken),
      _storage.delete(SecureStorageKeys.refreshToken),
      _storage.delete(expiryKey),
    ]);
  }
}

final tokenStoreProvider = Provider<TokenStore>((ref) {
  return TokenStore(ref.watch(secureStorageProvider));
});
