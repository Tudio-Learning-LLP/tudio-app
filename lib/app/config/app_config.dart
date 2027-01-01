import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'environment.dart';
import 'feature_flags.dart';

/// Selects between local fake repositories (`fake`) and live HTTP (`remote`).
enum ApiMode {
  fake,
  remote;

  static ApiMode fromString(String value, {required AppEnvironment env}) {
    switch (value.trim().toLowerCase()) {
      case 'fake':
      case 'mock':
        return ApiMode.fake;
      case 'remote':
      case 'live':
        return ApiMode.remote;
      default:
        // Staging and production default to live remote calls.
        return env.isDevelopment ? ApiMode.fake : ApiMode.remote;
    }
  }

  bool get isRemote => this == ApiMode.remote;
  bool get isFake => this == ApiMode.fake;
}

/// Centralized, immutable application configuration.
///
/// Uses `--dart-define` values for non-secret environment selection and public
/// base URLs. Compile-time defines are NOT a secure secret store; never embed
/// private API keys, signing credentials, or service secrets here.
@immutable
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.apiVersionPrefix,
    required this.featureFlags,
    required this.enableVerboseLogging,
    required this.connectTimeout,
    required this.receiveTimeout,
    this.apiMode = ApiMode.fake,
    this.enableLoginTermsConsent = false,
  });

  /// Staging base URL from `docs/flutter_developer_api_guide.md`.
  static const String stagingBaseUrl = 'https://api-stg.tudiolearning.com';

  /// Default HTTP timeouts (project defaults; not specified by API guide).
  static const Duration defaultConnectTimeout = Duration(seconds: 10);
  static const Duration defaultReceiveTimeout = Duration(seconds: 30);

  factory AppConfig.fromEnvironment() {
    const envRaw = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    );
    final environment = AppEnvironment.fromString(envRaw);

    const modeRaw = String.fromEnvironment('API_MODE');
    final apiMode = ApiMode.fromString(modeRaw, env: environment);

    const definedBaseUrl = String.fromEnvironment('API_BASE_URL');
    final String apiBaseUrl;
    if (definedBaseUrl.isNotEmpty) {
      apiBaseUrl = definedBaseUrl;
    } else if (environment.isProduction) {
      throw StateError(
        'Production build requires --dart-define=API_BASE_URL=<https-url>. '
        'Refusing to default to staging.',
      );
    } else {
      apiBaseUrl = stagingBaseUrl;
    }

    // Enforce HTTPS for production API calls.
    if (environment.isProduction && !apiBaseUrl.startsWith('https://')) {
      throw StateError(
        'Production API_BASE_URL must use HTTPS. Received: $apiBaseUrl',
      );
    }

    // Never allow fake repositories in production builds.
    if (environment.isProduction && apiMode.isFake) {
      throw StateError('Production builds must use API_MODE=remote.');
    }

    return AppConfig(
      environment: environment,
      apiBaseUrl: apiBaseUrl,
      apiVersionPrefix: '/api/v1',
      apiMode: apiMode,
      // February 10, 2027 defaults are active by default.
      featureFlags: FeatureFlags.february2027Defaults(),
      enableVerboseLogging: environment.isDevelopment && !kReleaseMode,
      connectTimeout: defaultConnectTimeout,
      receiveTimeout: defaultReceiveTimeout,
    );
  }

  final AppEnvironment environment;
  final String apiBaseUrl;
  final String apiVersionPrefix;
  final FeatureFlags featureFlags;
  final bool enableVerboseLogging;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final ApiMode apiMode;

  /// Feature flag gating automatic `POST /api/v1/me/consents` on new-user
  /// login until exact `displayedScope` wording is confirmed with backend.
  final bool enableLoginTermsConsent;

  String get fullApiUrl => '$apiBaseUrl$apiVersionPrefix';
}

final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.fromEnvironment();
});

final apiModeProvider = Provider<ApiMode>((ref) {
  return ref.watch(appConfigProvider).apiMode;
});

final featureFlagsProvider = Provider<FeatureFlags>((ref) {
  return ref.watch(appConfigProvider).featureFlags;
});
