import 'package:dio/dio.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/security/device_identity.dart';
import '../../../../core/security/token_store.dart';
import '../../domain/entities/auth_entities.dart';
import '../../domain/repositories/auth_repository.dart';

/// Parsed rotated token pair returned by `POST /api/v1/auth/refresh`.
class RotatedTokenPair {
  const RotatedTokenPair({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresInSeconds,
  });

  final String accessToken;
  final String refreshToken;
  final int expiresInSeconds;
}

/// Live staging/production implementation of [AuthRepository] backed by Dio.
class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository({
    required this._apiClient,
    required this._refreshDio,
    required this._tokenStore,
    required this._deviceIdentity,
  });

  final ApiClient _apiClient;
  final Dio _refreshDio;
  final TokenStore _tokenStore;
  final DeviceIdentityService _deviceIdentity;

  String? _currentDeviceSessionId;
  bool _lastVerifyIsNewUser = false;

  bool get lastVerifyIsNewUser => _lastVerifyIsNewUser;

  @override
  Future<ApiResult<OtpChallenge>> requestOtp({
    required String phoneNumber,
  }) async {
    final normalized = PhoneNormalizer.normalizeIndianMobile(phoneNumber);
    if (normalized == null) {
      return const ApiFailure(
        ValidationException(
          userMessage: 'Enter a valid 10-digit mobile number.',
        ),
      );
    }

    final device = await _deviceIdentity.readInfo();
    final now = DateTime.now().toUtc();

    return _apiClient.post<OtpChallenge>(
      '/auth/otp/request',
      skipAuth: true,
      data: <String, dynamic>{
        'phone': normalized,
        'purpose': 'STUDENT_LOGIN',
        'deviceIdentifier': device.deviceIdentifier,
      },
      parser: (json) {
        final map = json is Map ? json : const <Object?, Object?>{};
        final expiresIn = _readInt(map['expiresInSeconds'], fallback: 300);
        final resendAfter = _readInt(map['resendAfterSeconds'], fallback: 60);
        return OtpChallenge(
          challengeId: _readString(map['challengeId']),
          normalizedPhone: normalized,
          expiresAtUtc: now.add(Duration(seconds: expiresIn)),
          resendAvailableAtUtc: now.add(Duration(seconds: resendAfter)),
          attemptsRemaining: _readInt(map['attemptsRemaining'], fallback: 3),
          purpose: 'STUDENT_LOGIN',
        );
      },
    );
  }

  @override
  Future<ApiResult<AuthSessionTokens>> verifyOtp({
    required String challengeId,
    required String phoneNumber,
    required String otp,
  }) async {
    final normalized = PhoneNormalizer.normalizeIndianMobile(phoneNumber);
    if (normalized == null) {
      return const ApiFailure(
        ValidationException(
          userMessage: 'Enter a valid 10-digit mobile number.',
        ),
      );
    }
    final code = otp.trim();
    if (code.length != 6 || !RegExp(r'^\d{6}$').hasMatch(code)) {
      return const ApiFailure(
        ValidationException(userMessage: 'Enter the 6-digit OTP.'),
      );
    }

    final device = await _deviceIdentity.readInfo();
    final result = await _apiClient.post<AuthSessionTokens>(
      '/auth/otp/verify',
      skipAuth: true,
      data: <String, dynamic>{
        'challengeId': challengeId,
        'phone': normalized,
        'code': code,
        'deviceIdentifier': device.deviceIdentifier,
        'deviceName': device.deviceName,
        'platform': device.platform,
        'appVersion': device.appVersion,
      },
      parser: (json) {
        final map = json is Map ? json : const <Object?, Object?>{};
        _currentDeviceSessionId = _readStringOrNull(map['deviceSessionId']);
        _lastVerifyIsNewUser = _readBool(map['isNewUser'], fallback: false);
        return AuthSessionTokens(
          accountId: _readString(map['accountId']),
          accessToken: _readString(map['accessToken']),
          refreshToken: _readString(map['refreshToken']),
          onboardingCompleted: _readBool(
            map['onboardingCompleted'],
            fallback: false,
          ),
        );
      },
    );

    if (result is ApiSuccess<AuthSessionTokens>) {
      await _tokenStore.saveTokens(
        accessToken: result.data.accessToken,
        refreshToken: result.data.refreshToken,
        expiresInSeconds: 900,
      );
    }
    return result;
  }

  /// Calls `POST /api/v1/auth/refresh` on the dedicated bare [_refreshDio]
  /// instance (no auth interceptors) and returns both rotated tokens.
  Future<ApiResult<RotatedTokenPair>> refreshTokenPair({
    required String refreshToken,
  }) async {
    if (refreshToken.isEmpty) {
      return const ApiFailure(AuthException());
    }
    try {
      final response = await _refreshDio.post<dynamic>(
        '/auth/refresh',
        data: <String, dynamic>{'refreshToken': refreshToken},
      );
      final map = response.data is Map
          ? response.data as Map
          : const <Object?, Object?>{};
      final access = _readString(map['accessToken']);
      final refresh = _readString(map['refreshToken']);
      final expiresIn = _readInt(map['expiresInSeconds'], fallback: 900);
      if (access.isEmpty || refresh.isEmpty) {
        return const ApiFailure(AuthException());
      }
      return ApiSuccess(
        RotatedTokenPair(
          accessToken: access,
          refreshToken: refresh,
          expiresInSeconds: expiresIn,
        ),
      );
    } on DioException catch (err) {
      if (err.response != null) {
        return ApiFailure(
          AppFailure.fromResponse(
            statusCode: err.response!.statusCode ?? 0,
            body: err.response!.data,
          ).toAppException(),
        );
      }
      return ApiFailure(NetworkException(cause: err));
    } catch (err) {
      return ApiFailure(UnknownException(cause: err));
    }
  }

  @override
  Future<ApiResult<String>> refreshToken({required String refreshToken}) async {
    final res = await refreshTokenPair(refreshToken: refreshToken);
    if (res is ApiSuccess<RotatedTokenPair>) {
      await _tokenStore.saveTokens(
        accessToken: res.data.accessToken,
        refreshToken: res.data.refreshToken,
        expiresInSeconds: res.data.expiresInSeconds,
      );
      return ApiSuccess(res.data.accessToken);
    }
    return ApiFailure((res as ApiFailure<RotatedTokenPair>).error);
  }

  /// Calls `POST /api/v1/auth/logout` with Bearer header only and NO body.
  @override
  Future<ApiResult<void>> logout() async {
    return _apiClient.post<void>('/auth/logout', parser: (_) {});
  }

  @override
  Future<ApiResult<List<RegisteredDevice>>> fetchDevices() async {
    return _apiClient.get<List<RegisteredDevice>>(
      '/me/devices',
      parser: (json) {
        final map = json is Map ? json : const <Object?, Object?>{};
        final currentId =
            _readStringOrNull(map['currentDeviceSessionId']) ??
            _currentDeviceSessionId;
        final rawDevices = map['devices'];
        if (rawDevices is! List) return const <RegisteredDevice>[];
        return rawDevices
            .whereType<Map<Object?, Object?>>()
            .map((d) {
              final id = _readString(d['id']);
              return RegisteredDevice(
                deviceId: id,
                deviceName: _readString(d['deviceName'], fallback: 'Device'),
                lastActiveUtc:
                    DateTime.tryParse(_readString(d['lastSeenAt']))?.toUtc() ??
                    DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
                isCurrentDevice: currentId != null && id == currentId,
              );
            })
            .toList(growable: false);
      },
    );
  }

  @override
  Future<ApiResult<void>> revokeDevice({required String deviceId}) async {
    return _apiClient.delete<void>('/me/devices/$deviceId', parser: (_) {});
  }

  /// Legacy interface method retained for backwards compatibility.
  /// Phase 5 replaces authenticated deletion with `POST /me/deletion-requests`.
  @override
  Future<ApiResult<DeletionReceipt>> requestAccountDeletion({
    required String reauthChallengeId,
    required String reauthOtp,
    required String idempotencyKey,
  }) async {
    return _apiClient.post<DeletionReceipt>(
      '/me/deletion-requests',
      headers: <String, dynamic>{'Idempotency-Key': idempotencyKey},
      parser: (json) {
        final map = json is Map ? json : const <Object?, Object?>{};
        return DeletionReceipt(
          receiptId: _readString(map['id']),
          status: _readString(map['status'], fallback: 'SCHEDULED'),
          submittedAtUtc:
              DateTime.tryParse(_readString(map['requestedAt']))?.toUtc() ??
              DateTime.now().toUtc(),
          retentionNotice: _readStringOrNull(map['deadlineAt']),
        );
      },
    );
  }
}

String _readString(Object? v, {String fallback = ''}) =>
    v is String ? v : fallback;
String? _readStringOrNull(Object? v) => v is String ? v : null;
int _readInt(Object? v, {required int fallback}) =>
    v is int ? v : (v is num ? v.toInt() : fallback);
bool _readBool(Object? v, {required bool fallback}) => v is bool ? v : fallback;
