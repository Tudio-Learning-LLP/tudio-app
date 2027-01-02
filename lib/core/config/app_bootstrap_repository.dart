import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/config/app_config.dart';
import '../network/api_result.dart';
import '../network/dio_client.dart';
import '../storage/preferences.dart';
import 'app_bootstrap_config.dart';

abstract interface class AppBootstrapRepository {
  Future<ApiResult<AppBootstrapConfig>> fetchConfig();
  Future<AppBootstrapConfig?> readCachedConfig();
}

class RemoteAppBootstrapRepository implements AppBootstrapRepository {
  RemoteAppBootstrapRepository(this._apiClient, this._preferences);

  static const String _cacheKey = 'cached_app_bootstrap_config_json';

  final ApiClient _apiClient;
  final PreferencesService _preferences;

  @override
  Future<ApiResult<AppBootstrapConfig>> fetchConfig() async {
    final result = await _apiClient.get<AppBootstrapConfig>(
      '/app/config',
      skipAuth: true,
      parser: (json) => AppBootstrapConfig.fromJson(json),
    );
    if (result is ApiSuccess<AppBootstrapConfig>) {
      await _preferences.setString(_cacheKey, jsonEncode(result.data.toJson()));
    }
    return result;
  }

  @override
  Future<AppBootstrapConfig?> readCachedConfig() async {
    final raw = await _preferences.getString(_cacheKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AppBootstrapConfig.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }
}

class FakeAppBootstrapRepository implements AppBootstrapRepository {
  FakeAppBootstrapRepository({this.overrideConfig});

  final AppBootstrapConfig? overrideConfig;

  @override
  Future<ApiResult<AppBootstrapConfig>> fetchConfig() async {
    return ApiSuccess(
      overrideConfig ??
          const AppBootstrapConfig(
            releaseId: '2026.12.31',
            featureFlags: RemoteFeatureFlags(billingEnabled: true),
            legal: AppLegalLinks(
              privacyPolicyUrl: 'https://admin-stg.tudiolearning.com/privacy',
              termsUrl: 'https://admin-stg.tudiolearning.com/terms',
              supportUrl: 'https://admin-stg.tudiolearning.com/support',
              accountDeletionUrl:
                  'https://admin-stg.tudiolearning.com/account-deletion',
              supportEmail: 'support@tudiolearning.com',
            ),
          ),
    );
  }

  @override
  Future<AppBootstrapConfig?> readCachedConfig() async => null;
}

final appBootstrapRepositoryProvider = Provider<AppBootstrapRepository>((ref) {
  final mode = ref.watch(apiModeProvider);
  if (mode.isRemote) {
    return RemoteAppBootstrapRepository(
      ref.watch(apiClientProvider),
      ref.watch(preferencesProvider),
    );
  }
  return FakeAppBootstrapRepository();
});

final appBootstrapConfigProvider =
    NotifierProvider<AppBootstrapConfigNotifier, AppBootstrapConfig>(
      AppBootstrapConfigNotifier.new,
    );

class AppBootstrapConfigNotifier extends Notifier<AppBootstrapConfig> {
  @override
  AppBootstrapConfig build() => const AppBootstrapConfig();

  void update(AppBootstrapConfig config) => state = config;
}
