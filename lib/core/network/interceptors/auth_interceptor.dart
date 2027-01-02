import 'package:dio/dio.dart';

/// Contract for reading/refreshing session tokens without coupling the network
/// layer to a concrete auth repository implementation.
abstract interface class AuthTokenDelegate {
  Future<String?> getAccessToken();
  Future<bool> shouldRefreshProactively() async => false;
  Future<String?> refreshAccessToken();
  Future<void> clearSession();
}

/// Request `extra` key marking a request as public (no Bearer header, no 401
/// refresh/retry cycle).
const String kSkipAuthExtraKey = 'skipAuth';

/// Attaches the bearer token to outgoing requests, proactively refreshes when
/// close to expiry, and provides a single-flight 401 refresh + one-shot retry.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required AuthTokenDelegate tokenDelegate, Dio? retryDio})
    : this._(tokenDelegate, retryDio);

  AuthInterceptor._(this._tokenDelegate, this._retryDio);

  final AuthTokenDelegate _tokenDelegate;
  final Dio? _retryDio;

  static const String _retriedFlag = '_tudioAuthRetried';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[kSkipAuthExtraKey] == true) {
      handler.next(options);
      return;
    }

    String? token;
    if (await _tokenDelegate.shouldRefreshProactively()) {
      token = await _tokenDelegate.refreshAccessToken();
    }
    token ??= await _tokenDelegate.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final skipAuth = err.requestOptions.extra[kSkipAuthExtraKey] == true;
    final alreadyRetried = err.requestOptions.extra[_retriedFlag] == true;
    if (!skipAuth && err.response?.statusCode == 401 && !alreadyRetried) {
      final refreshed = await _tokenDelegate.refreshAccessToken();
      if (refreshed == null || refreshed.isEmpty) {
        await _tokenDelegate.clearSession();
        handler.next(err);
        return;
      }

      final dio = _retryDio;
      if (dio != null) {
        final retryOptions = err.requestOptions;
        retryOptions.extra[_retriedFlag] = true;
        retryOptions.headers['Authorization'] = 'Bearer $refreshed';
        try {
          final response = await dio.fetch<dynamic>(retryOptions);
          handler.resolve(response);
          return;
        } on DioException catch (retryErr) {
          if (retryErr.response?.statusCode == 401) {
            await _tokenDelegate.clearSession();
          }
          handler.next(retryErr);
          return;
        }
      }
    }
    handler.next(err);
  }
}
