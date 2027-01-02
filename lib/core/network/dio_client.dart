import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/config/app_config.dart';
import '../errors/app_exception.dart';
import '../security/session_coordinator.dart';
import '../security/token_store.dart';
import 'api_result.dart';
import 'app_failure.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

/// Abstract HTTP client boundary used by data-layer repositories.
///
/// Presentation and domain layers must never import or call Dio directly.
abstract interface class ApiClient {
  Future<ApiResult<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool skipAuth = false,
    required T Function(dynamic json) parser,
    CancelToken? cancelToken,
  });

  Future<ApiResult<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool skipAuth = false,
    required T Function(dynamic json) parser,
    CancelToken? cancelToken,
  });

  Future<ApiResult<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool skipAuth = false,
    required T Function(dynamic json) parser,
    CancelToken? cancelToken,
  });

  Future<ApiResult<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool skipAuth = false,
    required T Function(dynamic json) parser,
    CancelToken? cancelToken,
  });

  Future<ApiResult<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool skipAuth = false,
    required T Function(dynamic json) parser,
    CancelToken? cancelToken,
  });
}

class DioApiClient implements ApiClient {
  DioApiClient({
    required AppConfig config,
    AuthTokenDelegate? tokenDelegate,
    Dio? dio,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: config.fullApiUrl,
               connectTimeout: config.connectTimeout,
               receiveTimeout: config.receiveTimeout,
               headers: const <String, dynamic>{
                 'Accept': 'application/json',
                 'Content-Type': 'application/json',
               },
             ),
           ) {
    if (tokenDelegate != null) {
      _dio.interceptors.add(
        AuthInterceptor(tokenDelegate: tokenDelegate, retryDio: _dio),
      );
    }
    _dio.interceptors.add(
      RedactingLoggingInterceptor(enabled: config.enableVerboseLogging),
    );
  }

  final Dio _dio;

  Options _buildOptions({
    Map<String, dynamic>? headers,
    required bool skipAuth,
  }) {
    return Options(
      headers: headers,
      extra: skipAuth ? const <String, dynamic>{kSkipAuthExtraKey: true} : null,
    );
  }

  @override
  Future<ApiResult<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool skipAuth = false,
    required T Function(dynamic json) parser,
    CancelToken? cancelToken,
  }) async {
    return _execute(
      () => _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: _buildOptions(headers: headers, skipAuth: skipAuth),
        cancelToken: cancelToken,
      ),
      parser: parser,
    );
  }

  @override
  Future<ApiResult<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool skipAuth = false,
    required T Function(dynamic json) parser,
    CancelToken? cancelToken,
  }) async {
    return _execute(
      () => _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _buildOptions(headers: headers, skipAuth: skipAuth),
        cancelToken: cancelToken,
      ),
      parser: parser,
    );
  }

  @override
  Future<ApiResult<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool skipAuth = false,
    required T Function(dynamic json) parser,
    CancelToken? cancelToken,
  }) async {
    return _execute(
      () => _dio.patch<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _buildOptions(headers: headers, skipAuth: skipAuth),
        cancelToken: cancelToken,
      ),
      parser: parser,
    );
  }

  @override
  Future<ApiResult<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool skipAuth = false,
    required T Function(dynamic json) parser,
    CancelToken? cancelToken,
  }) async {
    return _execute(
      () => _dio.put<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _buildOptions(headers: headers, skipAuth: skipAuth),
        cancelToken: cancelToken,
      ),
      parser: parser,
    );
  }

  @override
  Future<ApiResult<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool skipAuth = false,
    required T Function(dynamic json) parser,
    CancelToken? cancelToken,
  }) async {
    return _execute(
      () => _dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _buildOptions(headers: headers, skipAuth: skipAuth),
        cancelToken: cancelToken,
      ),
      parser: parser,
    );
  }

  Future<ApiResult<T>> _execute<T>(
    Future<Response<dynamic>> Function() request, {
    required T Function(dynamic json) parser,
  }) async {
    try {
      final response = await request();
      return ApiSuccess<T>(parser(response.data));
    } on DioException catch (err) {
      return ApiFailure<T>(_mapDioException(err));
    } catch (err) {
      return ApiFailure<T>(UnknownException(cause: err));
    }
  }

  AppException _mapDioException(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return TimeoutException(cause: err);
      case DioExceptionType.connectionError:
        return NetworkException(cause: err);
      case DioExceptionType.badResponse:
        final status = err.response?.statusCode ?? 0;
        final failure = AppFailure.fromResponse(
          statusCode: status,
          body: err.response?.data,
        );
        return failure.toAppException();
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return UnknownException(cause: err);
    }
  }
}

/// Separate bare [Dio] instance without auth interceptors, dedicated to
/// single-flight `POST /api/v1/auth/refresh` calls so refresh never loops.
final refreshDioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  return Dio(
    BaseOptions(
      baseUrl: config.fullApiUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      headers: const <String, dynamic>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );
});

/// Monotonic counter incremented when a token refresh fails and the user's
/// session must return to Login. Manual logout does not increment this.
class SessionExpiredNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void emit() => state = state + 1;
}

final sessionExpiredProvider = NotifierProvider<SessionExpiredNotifier, int>(
  SessionExpiredNotifier.new,
);

class _RotatedTokenHolder {
  String? accessToken;
  String? refreshToken;
  int expiresInSeconds = 900;

  void clear() {
    accessToken = null;
    refreshToken = null;
    expiresInSeconds = 900;
  }
}

/// Core single-flight [SessionCoordinator] wired to [TokenStore] and the bare
/// [refreshDioProvider] so `core/` has zero dependency on `features/`.
final coreSessionCoordinatorProvider = Provider<SessionCoordinator>((ref) {
  final tokenStore = ref.watch(tokenStoreProvider);
  final refreshDio = ref.watch(refreshDioProvider);
  final config = ref.watch(appConfigProvider);
  final pending = _RotatedTokenHolder();

  return SessionCoordinator(
    readAccessToken: tokenStore.readAccessToken,
    performRefresh: () async {
      pending.clear();
      if (config.apiMode.isFake) return null;
      final refresh = await tokenStore.readRefreshToken();
      if (refresh == null || refresh.isEmpty) return null;

      try {
        final response = await refreshDio.post<dynamic>(
          '/auth/refresh',
          data: <String, dynamic>{'refreshToken': refresh},
        );
        final data = response.data;
        if (data is! Map) return null;
        final access = data['accessToken'];
        final rotatedRefresh = data['refreshToken'];
        final expiresRaw = data['expiresInSeconds'];
        if (access is! String ||
            access.isEmpty ||
            rotatedRefresh is! String ||
            rotatedRefresh.isEmpty) {
          return null;
        }
        pending
          ..accessToken = access
          ..refreshToken = rotatedRefresh
          ..expiresInSeconds = expiresRaw is int
              ? expiresRaw
              : (expiresRaw is num ? expiresRaw.toInt() : 900);
        return access;
      } on DioException {
        return null;
      } catch (_) {
        return null;
      }
    },
    persistAccessToken: (token) async {
      final rotatedRefresh = pending.refreshToken;
      final expiresIn = pending.expiresInSeconds;
      pending.clear();
      if (rotatedRefresh != null && rotatedRefresh.isNotEmpty) {
        await tokenStore.saveTokens(
          accessToken: token,
          refreshToken: rotatedRefresh,
          expiresInSeconds: expiresIn,
        );
      }
    },
    clearCredentials: () async {
      pending.clear();
      await tokenStore.clear();
    },
  );
});

class _SessionAuthTokenDelegate implements AuthTokenDelegate {
  _SessionAuthTokenDelegate({
    required this._coordinator,
    required this._tokenStore,
    required this._onSessionExpired,
  });

  final SessionCoordinator _coordinator;
  final TokenStore _tokenStore;
  final void Function() _onSessionExpired;

  @override
  Future<String?> getAccessToken() => _coordinator.getAccessToken();

  @override
  Future<bool> shouldRefreshProactively() async {
    final tokens = await _tokenStore.readTokens();
    if (tokens == null) return false;
    return tokens.shouldRefreshProactively(nowUtc: DateTime.now().toUtc());
  }

  @override
  Future<String?> refreshAccessToken() => _coordinator.refreshAccessToken();

  @override
  Future<void> clearSession() async {
    await _coordinator.invalidateSession();
    _onSessionExpired();
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.apiMode.isRemote) {
    final delegate = _SessionAuthTokenDelegate(
      coordinator: ref.watch(coreSessionCoordinatorProvider),
      tokenStore: ref.watch(tokenStoreProvider),
      onSessionExpired: () => ref.read(sessionExpiredProvider.notifier).emit(),
    );
    return DioApiClient(config: config, tokenDelegate: delegate);
  }
  return DioApiClient(config: config);
});
