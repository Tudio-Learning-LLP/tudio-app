import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tudio_app/app/config/app_config.dart';
import 'package:tudio_app/app/config/environment.dart';
import 'package:tudio_app/app/config/feature_flags.dart';
import 'package:tudio_app/core/network/api_result.dart';
import 'package:tudio_app/core/network/app_failure.dart';
import 'package:tudio_app/core/network/dio_client.dart';
import 'package:tudio_app/core/network/interceptors/auth_interceptor.dart';
import 'package:tudio_app/core/security/device_identity.dart';
import 'package:tudio_app/core/security/session_coordinator.dart';
import 'package:tudio_app/core/security/token_store.dart';
import 'package:tudio_app/core/storage/secure_storage.dart';
import 'package:tudio_app/features/authentication/data/repositories/remote_auth_repository.dart';

class _InMemorySecureStorage implements SecureStorageService {
  final Map<String, String> _data = {};

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Future<void> deleteAll() async => _data.clear();

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;
}

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return _handler(options);
  }
}

ResponseBody _jsonResponse(Object body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: const {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

AppConfig _stagingConfig() {
  return AppConfig(
    environment: AppEnvironment.staging,
    apiBaseUrl: AppConfig.stagingBaseUrl,
    apiVersionPrefix: '/api/v1',
    featureFlags: FeatureFlags.february2027Defaults(),
    enableVerboseLogging: false,
    connectTimeout: AppConfig.defaultConnectTimeout,
    receiveTimeout: AppConfig.defaultReceiveTimeout,
    apiMode: ApiMode.remote,
  );
}

class _CoordinatorDelegate implements AuthTokenDelegate {
  _CoordinatorDelegate({
    required this.coordinator,
    required this.tokenStore,
    required this.onExpired,
  });

  final SessionCoordinator coordinator;
  final TokenStore tokenStore;
  final void Function() onExpired;

  @override
  Future<String?> getAccessToken() => coordinator.getAccessToken();

  @override
  Future<bool> shouldRefreshProactively() async {
    final tokens = await tokenStore.readTokens();
    if (tokens == null) return false;
    return tokens.shouldRefreshProactively(nowUtc: DateTime.now().toUtc());
  }

  @override
  Future<String?> refreshAccessToken() => coordinator.refreshAccessToken();

  @override
  Future<void> clearSession() async {
    await coordinator.invalidateSession();
    onExpired();
  }
}

void main() {
  test('parses standard error envelope including code and requestId', () async {
    final rawEnvelope = File('test/fixtures/api/error_envelope.json')
        .readAsStringSync();
    final dio =
        Dio(BaseOptions(baseUrl: 'https://api-stg.tudiolearning.com/api/v1'))
          ..httpClientAdapter = _FakeHttpClientAdapter(
            (_) async => ResponseBody.fromString(
              rawEnvelope,
              422,
              headers: const {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            ),
          );
    final client = DioApiClient(config: _stagingConfig(), dio: dio);

    final res = await client.get<Object?>('/me', parser: (j) => j);
    expect(res, isA<ApiFailure<Object?>>());
    final err = (res as ApiFailure<Object?>).error;
    expect(err.code, 'VALIDATION_ERROR');
    expect(err.cause, isA<AppFailure>());
    final failure = err.cause! as AppFailure;
    expect(failure.requestId, 'req_01J...');
    expect(failure.message, 'Human-readable error message');
  });

  test(
    '10 parallel 401 requests trigger exactly 1 refresh and rotate both tokens',
    () async {
      final storage = _InMemorySecureStorage();
      final tokenStore = TokenStore(storage);
      await tokenStore.saveTokens(
        accessToken: 'expired-access',
        refreshToken: 'refresh-1',
        expiresInSeconds: 900,
      );

      var refreshCalls = 0;
      var expiredCount = 0;
      final refreshDio =
          Dio(BaseOptions(baseUrl: 'https://api-stg.tudiolearning.com/api/v1'))
            ..httpClientAdapter = _FakeHttpClientAdapter((options) async {
              refreshCalls++;
              await Future<void>.delayed(const Duration(milliseconds: 20));
              expect(options.path, '/auth/refresh');
              return _jsonResponse({
                'accessToken': 'new-access',
                'refreshToken': 'new-refresh',
                'expiresInSeconds': 900,
              }, 200);
            });

      String? pendingRefresh;
      final coordinator = SessionCoordinator(
        readAccessToken: tokenStore.readAccessToken,
        performRefresh: () async {
          final currentRefresh = await tokenStore.readRefreshToken();
          final res = await refreshDio.post<dynamic>(
            '/auth/refresh',
            data: {'refreshToken': currentRefresh},
          );
          final map = res.data as Map;
          pendingRefresh = map['refreshToken'] as String;
          return map['accessToken'] as String;
        },
        persistAccessToken: (access) async {
          await tokenStore.saveTokens(
            accessToken: access,
            refreshToken: pendingRefresh!,
            expiresInSeconds: 900,
          );
          pendingRefresh = null;
        },
        clearCredentials: tokenStore.clear,
      );

      final apiDio =
          Dio(BaseOptions(baseUrl: 'https://api-stg.tudiolearning.com/api/v1'))
            ..httpClientAdapter = _FakeHttpClientAdapter((options) async {
              final auth = options.headers['Authorization'];
              if (auth == 'Bearer new-access') {
                return _jsonResponse({'ok': true}, 200);
              }
              return _jsonResponse({
                'error': {'code': 'UNAUTHORIZED', 'message': 'Expired'},
              }, 401);
            });

      final client = DioApiClient(
        config: _stagingConfig(),
        dio: apiDio,
        tokenDelegate: _CoordinatorDelegate(
          coordinator: coordinator,
          tokenStore: tokenStore,
          onExpired: () => expiredCount++,
        ),
      );

      final results = await Future.wait(
        List.generate(10, (_) => client.get<Object?>('/me', parser: (j) => j)),
      );

      expect(results.every((r) => r is ApiSuccess<Object?>), isTrue);
      expect(refreshCalls, 1);
      expect(expiredCount, 0);
      expect(await tokenStore.readAccessToken(), 'new-access');
      expect(await tokenStore.readRefreshToken(), 'new-refresh');
    },
  );

  test(
    'refresh failure clears tokens, retries only once, and emits expired',
    () async {
      final storage = _InMemorySecureStorage();
      final tokenStore = TokenStore(storage);
      await tokenStore.saveTokens(
        accessToken: 'old-access',
        refreshToken: 'revoked-refresh',
        expiresInSeconds: 900,
      );

      var apiCalls = 0;
      var expiredCount = 0;
      final coordinator = SessionCoordinator(
        readAccessToken: tokenStore.readAccessToken,
        performRefresh: () async => null,
        persistAccessToken: (_) async {},
        clearCredentials: tokenStore.clear,
      );

      final apiDio =
          Dio(BaseOptions(baseUrl: 'https://api-stg.tudiolearning.com/api/v1'))
            ..httpClientAdapter = _FakeHttpClientAdapter((_) async {
              apiCalls++;
              return _jsonResponse({
                'error': {'code': 'TOKEN_REVOKED', 'message': 'Unauthorized'},
              }, 401);
            });

      final client = DioApiClient(
        config: _stagingConfig(),
        dio: apiDio,
        tokenDelegate: _CoordinatorDelegate(
          coordinator: coordinator,
          tokenStore: tokenStore,
          onExpired: () => expiredCount++,
        ),
      );

      final res = await client.get<Object?>('/me', parser: (j) => j);
      expect(res, isA<ApiFailure<Object?>>());
      expect(apiCalls, 1);
      expect(expiredCount, 1);
      expect(await tokenStore.readTokens(), isNull);
    },
  );

  test('proactive refresh triggers within 60s expiry buffer', () async {
    final now = DateTime.utc(2026, 12, 31, 10);
    final expiring = StoredAuthTokens(
      accessToken: 'a',
      refreshToken: 'r',
      accessTokenExpiryUtc: now.add(const Duration(seconds: 45)),
    );
    final fresh = StoredAuthTokens(
      accessToken: 'a',
      refreshToken: 'r',
      accessTokenExpiryUtc: now.add(const Duration(seconds: 120)),
    );
    expect(expiring.shouldRefreshProactively(nowUtc: now), isTrue);
    expect(fresh.shouldRefreshProactively(nowUtc: now), isFalse);
  });

  test('skipAuth sends no Bearer header and does not refresh on 401', () async {
    final storage = _InMemorySecureStorage();
    final tokenStore = TokenStore(storage);
    await tokenStore.saveTokens(
      accessToken: 'secret-token',
      refreshToken: 'refresh-token',
      expiresInSeconds: 900,
    );

    var refreshCalls = 0;
    String? seenAuthHeader;
    final coordinator = SessionCoordinator(
      readAccessToken: tokenStore.readAccessToken,
      performRefresh: () async {
        refreshCalls++;
        return 'should-not-happen';
      },
      persistAccessToken: (_) async {},
      clearCredentials: tokenStore.clear,
    );

    final apiDio =
        Dio(BaseOptions(baseUrl: 'https://api-stg.tudiolearning.com/api/v1'))
          ..httpClientAdapter = _FakeHttpClientAdapter((options) async {
            seenAuthHeader = options.headers['Authorization'] as String?;
            return _jsonResponse({
              'error': {'code': 'NOPE'},
            }, 401);
          });

    final client = DioApiClient(
      config: _stagingConfig(),
      dio: apiDio,
      tokenDelegate: _CoordinatorDelegate(
        coordinator: coordinator,
        tokenStore: tokenStore,
        onExpired: () {},
      ),
    );

    await client.get<Object?>('/app/config', skipAuth: true, parser: (j) => j);
    expect(seenAuthHeader, isNull);
    expect(refreshCalls, 0);
  });

  test('logout sends POST /auth/logout with NO request body', () async {
    final storage = _InMemorySecureStorage();
    final tokenStore = TokenStore(storage);
    RequestOptions? captured;

    final dio =
        Dio(BaseOptions(baseUrl: 'https://api-stg.tudiolearning.com/api/v1'))
          ..httpClientAdapter = _FakeHttpClientAdapter((options) async {
            captured = options;
            return ResponseBody.fromString('', 204);
          });

    final repo = RemoteAuthRepository(
      apiClient: DioApiClient(config: _stagingConfig(), dio: dio),
      refreshDio: Dio(),
      tokenStore: tokenStore,
      deviceIdentity: DeviceIdentityService(storage),
    );

    final res = await repo.logout();
    expect(res, isA<ApiSuccess<void>>());
    expect(captured?.method, 'POST');
    expect(captured?.path, '/auth/logout');
    expect(captured?.data, isNull);
  });
}
