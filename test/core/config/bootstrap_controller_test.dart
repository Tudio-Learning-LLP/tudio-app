import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tudio_app/core/config/app_bootstrap_config.dart';
import 'package:tudio_app/core/config/app_bootstrap_repository.dart';
import 'package:tudio_app/core/config/bootstrap_controller.dart';
import 'package:tudio_app/core/errors/app_exception.dart';
import 'package:tudio_app/core/network/api_result.dart';
import 'package:tudio_app/core/security/token_store.dart';
import 'package:tudio_app/core/storage/secure_storage.dart';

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

class _OfflineBootstrapRepo implements AppBootstrapRepository {
  _OfflineBootstrapRepo(this.cached);

  final AppBootstrapConfig? cached;

  @override
  Future<ApiResult<AppBootstrapConfig>> fetchConfig() async =>
      const ApiFailure(NetworkException());

  @override
  Future<AppBootstrapConfig?> readCachedConfig() async => cached;
}

ProviderContainer _makeContainer({
  required AppBootstrapRepository repo,
  required _InMemorySecureStorage storage,
  BootstrapSessionChecker? checker,
}) {
  return ProviderContainer(
    overrides: [
      appBootstrapRepositoryProvider.overrideWithValue(repo),
      secureStorageProvider.overrideWithValue(storage),
      appVersionProvider.overrideWith((_) async => '1.0.0'),
      bootstrapSessionCheckerProvider.overrideWithValue(checker),
    ],
  );
}

void main() {
  test('no session routes to login', () async {
    final container = _makeContainer(
      repo: FakeAppBootstrapRepository(),
      storage: _InMemorySecureStorage(),
    );
    addTearDown(container.dispose);

    final outcome = await container
        .read(bootstrapControllerProvider.notifier)
        .run(overrideAppVersion: '1.0.0');
    expect(outcome, BootstrapOutcome.login);
  });

  test('session with incomplete profile routes to onboarding', () async {
    final storage = _InMemorySecureStorage();
    await TokenStore(storage)
        .saveTokens(accessToken: 'a', refreshToken: 'r', expiresInSeconds: 900);
    final container = _makeContainer(
      repo: FakeAppBootstrapRepository(),
      storage: storage,
      checker: () async => const BootstrapSessionResult(
        isAuthenticated: true,
        accountId: 'acc-1',
      ),
    );
    addTearDown(container.dispose);

    final outcome = await container
        .read(bootstrapControllerProvider.notifier)
        .run(overrideAppVersion: '1.0.0');
    expect(outcome, BootstrapOutcome.onboarding);
  });

  test('session with complete profile routes to learn', () async {
    final storage = _InMemorySecureStorage();
    await TokenStore(storage)
        .saveTokens(accessToken: 'a', refreshToken: 'r', expiresInSeconds: 900);
    final container = _makeContainer(
      repo: FakeAppBootstrapRepository(),
      storage: storage,
      checker: () async => const BootstrapSessionResult(
        isAuthenticated: true,
        onboardingCompleted: true,
        accountId: 'acc-1',
      ),
    );
    addTearDown(container.dispose);

    final outcome = await container
        .read(bootstrapControllerProvider.notifier)
        .run(overrideAppVersion: '1.0.0');
    expect(outcome, BootstrapOutcome.learn);
  });

  test('forceUpdate and minSupportedVersion gate app launch', () async {
    final forceContainer = _makeContainer(
      repo: FakeAppBootstrapRepository(
        overrideConfig: const AppBootstrapConfig(forceUpdate: true),
      ),
      storage: _InMemorySecureStorage(),
    );
    addTearDown(forceContainer.dispose);
    expect(
      await forceContainer
          .read(bootstrapControllerProvider.notifier)
          .run(overrideAppVersion: '1.0.0'),
      BootstrapOutcome.forceUpdate,
    );

    final oldVersionContainer = _makeContainer(
      repo: FakeAppBootstrapRepository(
        overrideConfig: const AppBootstrapConfig(minSupportedVersion: '2.0.0'),
      ),
      storage: _InMemorySecureStorage(),
    );
    addTearDown(oldVersionContainer.dispose);
    expect(
      await oldVersionContainer
          .read(bootstrapControllerProvider.notifier)
          .run(overrideAppVersion: '1.9.9'),
      BootstrapOutcome.forceUpdate,
    );
  });

  test(
    'maintenanceMode gates app launch even when offline cache triggers it',
    () async {
      final container = _makeContainer(
        repo: _OfflineBootstrapRepo(
          const AppBootstrapConfig(maintenanceMode: true),
        ),
        storage: _InMemorySecureStorage(),
      );
      addTearDown(container.dispose);

      final outcome = await container
          .read(bootstrapControllerProvider.notifier)
          .run(overrideAppVersion: '1.0.0');
      expect(outcome, BootstrapOutcome.maintenance);
    },
  );

  test('unknown app version skips minSupportedVersion gate but honours server flags', () async {
    final storage = _InMemorySecureStorage();

    // Unknown version with high minSupportedVersion -> skip gate -> login.
    final skipContainer = ProviderContainer(
      overrides: [
        appBootstrapRepositoryProvider.overrideWithValue(
          FakeAppBootstrapRepository(
            overrideConfig: const AppBootstrapConfig(
              minSupportedVersion: '9.9.9',
            ),
          ),
        ),
        secureStorageProvider.overrideWithValue(storage),
        appVersionProvider.overrideWith((_) async => null),
      ],
    );
    addTearDown(skipContainer.dispose);
    expect(
      await skipContainer.read(bootstrapControllerProvider.notifier).run(),
      BootstrapOutcome.login,
    );

    // Unknown version with forceUpdate: true -> still blocks.
    final forceContainer = ProviderContainer(
      overrides: [
        appBootstrapRepositoryProvider.overrideWithValue(
          FakeAppBootstrapRepository(
            overrideConfig: const AppBootstrapConfig(forceUpdate: true),
          ),
        ),
        secureStorageProvider.overrideWithValue(storage),
        appVersionProvider.overrideWith((_) async => null),
      ],
    );
    addTearDown(forceContainer.dispose);
    expect(
      await forceContainer.read(bootstrapControllerProvider.notifier).run(),
      BootstrapOutcome.forceUpdate,
    );

    // Unknown version with maintenanceMode: true -> still blocks.
    final maintContainer = ProviderContainer(
      overrides: [
        appBootstrapRepositoryProvider.overrideWithValue(
          FakeAppBootstrapRepository(
            overrideConfig: const AppBootstrapConfig(maintenanceMode: true),
          ),
        ),
        secureStorageProvider.overrideWithValue(storage),
        appVersionProvider.overrideWith((_) async => null),
      ],
    );
    addTearDown(maintContainer.dispose);
    expect(
      await maintContainer.read(bootstrapControllerProvider.notifier).run(),
      BootstrapOutcome.maintenance,
    );
  });
}
