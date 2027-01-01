import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tudio_app/app/config/app_config.dart';
import 'package:tudio_app/app/config/environment.dart';
import 'package:tudio_app/app/config/feature_flags.dart';
import 'package:tudio_app/core/errors/app_exception.dart';
import 'package:tudio_app/core/network/api_result.dart';
import 'package:tudio_app/core/network/app_failure.dart';
import 'package:tudio_app/core/network/dio_client.dart';
import 'package:tudio_app/core/security/device_identity.dart';
import 'package:tudio_app/core/security/token_store.dart';
import 'package:tudio_app/core/storage/secure_storage.dart';
import 'package:tudio_app/features/authentication/data/repositories/otp_error_mapper.dart';
import 'package:tudio_app/features/authentication/data/repositories/remote_auth_repository.dart';
import 'package:tudio_app/features/authentication/domain/entities/auth_entities.dart';
import 'package:tudio_app/features/authentication/domain/repositories/auth_repository.dart';
import 'package:tudio_app/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:tudio_app/features/authentication/presentation/controllers/otp_state_machine.dart';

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

class _MockAuthRepository extends Mock implements AuthRepository {}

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
  ) => _handler(options);
}

ResponseBody _json(String raw, int code) => ResponseBody.fromString(
  raw,
  code,
  headers: const {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

AppConfig _stagingConfig() => AppConfig(
  environment: AppEnvironment.staging,
  apiBaseUrl: AppConfig.stagingBaseUrl,
  apiVersionPrefix: '/api/v1',
  featureFlags: FeatureFlags.february2027Defaults(),
  enableVerboseLogging: false,
  connectTimeout: AppConfig.defaultConnectTimeout,
  receiveTimeout: AppConfig.defaultReceiveTimeout,
  apiMode: ApiMode.remote,
);

void main() {
  group('RemoteAuthRepository contract tests', () {
    test(
      'parses otp_request, otp_verify, auth_refresh, and me_devices',
      () async {
        final storage = _InMemorySecureStorage();
        final tokenStore = TokenStore(storage);
        final reqJson = File('test/fixtures/api/otp_request.json')
            .readAsStringSync();
        final verifyJson = File('test/fixtures/api/otp_verify.json')
            .readAsStringSync();
        final refreshJson = File('test/fixtures/api/auth_refresh.json')
            .readAsStringSync();
        final devicesJson = File('test/fixtures/api/me_devices.json')
            .readAsStringSync();

        final apiDio =
            Dio(
                BaseOptions(
                  baseUrl: 'https://api-stg.tudiolearning.com/api/v1',
                ),
              )
              ..httpClientAdapter = _FakeHttpClientAdapter((options) async {
                switch (options.path) {
                  case '/auth/otp/request':
                    final body = options.data as Map;
                    expect(body['phone'], '+919876543210');
                    expect(body['purpose'], 'STUDENT_LOGIN');
                    return _json(reqJson, 200);
                  case '/auth/otp/verify':
                    final body = options.data as Map;
                    expect(body['code'], '123456');
                    expect(body['platform'], isIn(['android', 'ios']));
                    return _json(verifyJson, 200);
                  case '/me/devices':
                    return _json(devicesJson, 200);
                  case '/me/devices/uuid':
                    expect(options.method, 'DELETE');
                    return ResponseBody.fromString('', 204);
                  default:
                    return _json(
                      jsonEncode({
                        'error': {'code': 'NOT_FOUND'},
                      }),
                      404,
                    );
                }
              });

        final refreshDio =
            Dio(
                BaseOptions(
                  baseUrl: 'https://api-stg.tudiolearning.com/api/v1',
                ),
              )
              ..httpClientAdapter = _FakeHttpClientAdapter((options) async {
                expect(options.path, '/auth/refresh');
                return _json(refreshJson, 200);
              });

        final repo = RemoteAuthRepository(
          apiClient: DioApiClient(config: _stagingConfig(), dio: apiDio),
          refreshDio: refreshDio,
          tokenStore: tokenStore,
          deviceIdentity: DeviceIdentityService(storage),
        );

        final otpRes = await repo.requestOtp(phoneNumber: '9876543210');
        expect(otpRes, isA<ApiSuccess<OtpChallenge>>());
        final challenge = (otpRes as ApiSuccess<OtpChallenge>).data;
        expect(challenge.challengeId, 'uuid');

        final verifyRes = await repo.verifyOtp(
          challengeId: challenge.challengeId,
          phoneNumber: '9876543210',
          otp: '123456',
        );
        expect(verifyRes, isA<ApiSuccess<AuthSessionTokens>>());
        expect(await tokenStore.readAccessToken(), 'eyJhbGciOi...');
        expect(
          await tokenStore.readRefreshToken(),
          'opaque-refresh-token-string',
        );

        final pairRes = await repo.refreshTokenPair(
          refreshToken: 'opaque-refresh-token-string',
        );
        expect(pairRes, isA<ApiSuccess<RotatedTokenPair>>());
        expect(
          (pairRes as ApiSuccess<RotatedTokenPair>).data.refreshToken,
          'new-rotated-refresh-token',
        );

        final devicesRes = await repo.fetchDevices();
        expect(devicesRes, isA<ApiSuccess<List<RegisteredDevice>>>());
        final devices = (devicesRes as ApiSuccess<List<RegisteredDevice>>).data;
        expect(devices, hasLength(1));
        expect(devices.first.deviceName, 'Samsung Galaxy A54');
        expect(devices.first.isCurrentDevice, isTrue);

        final revokeRes = await repo.revokeDevice(deviceId: 'uuid');
        expect(revokeRes, isA<ApiSuccess<void>>());
      },
    );
  });

  group('OtpErrorMapper & OtpFlowState', () {
    test('maps known codes, HTTP fallbacks, and unknown codes safely', () {
      AppException wrap(int status, String code) => AuthException(
        code: code,
        cause: AppFailure(
          kind: AppFailureKind.unauthorized,
          statusCode: status,
          code: code,
          message: 'err',
        ),
      );

      expect(
        OtpErrorMapper.mapException(wrap(400, 'OTP_INVALID')),
        OtpErrorKind.wrongCode,
      );
      expect(
        OtpErrorMapper.mapException(wrap(410, 'OTP_EXPIRED')),
        OtpErrorKind.expired,
      );
      expect(
        OtpErrorMapper.mapException(wrap(423, 'OTP_LOCKED')),
        OtpErrorKind.locked,
      );
      expect(
        OtpErrorMapper.mapException(wrap(429, 'RATE_LIMITED')),
        OtpErrorKind.rateLimited,
      );
      expect(
        OtpErrorMapper.mapException(const NetworkException()),
        OtpErrorKind.offline,
      );
      expect(
        OtpErrorMapper.mapException(wrap(500, 'SOMETHING_NEW')),
        OtpErrorKind.failure,
      );
    });

    test('canResend enforces countdown and non-locked state', () {
      expect(const OtpFlowState(resendCountdownSeconds: 30).canResend, isFalse);
      expect(
        const OtpFlowState(status: OtpFlowStatus.locked).canResend,
        isFalse,
      );
      expect(
        const OtpFlowState(status: OtpFlowStatus.codeSent).canResend,
        isTrue,
      );
    });
  });

  test('logout clears local tokens even if remote call fails', () async {
    final storage = _InMemorySecureStorage();
    final repo = _MockAuthRepository();
    await storage.write(SecureStorageKeys.accessToken, 'tok');
    await storage.write(SecureStorageKeys.refreshToken, 'ref');
    when(repo.logout).thenThrow(Exception('network down'));

    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(storage),
        authRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);

    await container.read(authControllerProvider.notifier).logout();
    expect(
      container.read(authControllerProvider).status,
      AuthLifecycleStatus.signedOut,
    );
    expect(await storage.read(SecureStorageKeys.accessToken), isNull);
    expect(await storage.read(SecureStorageKeys.refreshToken), isNull);
  });
}
