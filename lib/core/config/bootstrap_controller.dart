import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app/router/route_guards.dart';
import '../network/api_result.dart';
import '../security/token_store.dart';
import 'app_bootstrap_config.dart';
import 'app_bootstrap_repository.dart';
import 'semver.dart';

/// Destination / gate outcome determined during app launch bootstrap.
enum BootstrapOutcome {
  loading,
  login,
  onboarding,
  learn,
  maintenance,
  forceUpdate,
}

@immutable
class BootstrapState {
  const BootstrapState({
    this.outcome = BootstrapOutcome.loading,
    this.config = const AppBootstrapConfig(),
    this.accountId,
    this.errorMessage,
  });

  final BootstrapOutcome outcome;
  final AppBootstrapConfig config;
  final String? accountId;
  final String? errorMessage;
}

/// Optional callback invoked when bootstrap finds stored tokens and needs to
/// validate the session via `GET /api/v1/me`.
typedef BootstrapSessionChecker = Future<BootstrapSessionResult> Function();

@immutable
class BootstrapSessionResult {
  const BootstrapSessionResult({
    required this.isAuthenticated,
    this.onboardingCompleted = false,
    this.accountId,
  });

  final bool isAuthenticated;
  final bool onboardingCompleted;
  final String? accountId;
}

final appVersionProvider = FutureProvider<String?>((ref) async {
  try {
    final pkg = await PackageInfo.fromPlatform();
    final version = pkg.version.trim();
    if (version.isNotEmpty) return version;
  } catch (err) {
    if (kDebugMode) {
      debugPrint('[Bootstrap] Unable to read app version: $err');
    }
  }
  return null;
});

/// Overridden by the app/auth feature layer or tests to verify stored sessions
/// via `GET /api/v1/me` without creating a `core/ -> features/` import cycle.
final bootstrapSessionCheckerProvider = Provider<BootstrapSessionChecker?>((
  ref,
) {
  return null;
});

class BootstrapController extends Notifier<BootstrapState> {
  @override
  BootstrapState build() => const BootstrapState();

  /// Runs launch bootstrap:
  /// 1. Fetches `GET /app/config` (falls back to cached config offline).
  /// 2. Gates on `maintenanceMode` or `forceUpdate` / `minSupportedVersion`.
  /// 3. If tokens exist, verifies session via [bootstrapSessionCheckerProvider].
  Future<BootstrapOutcome> run({String? overrideAppVersion}) async {
    state = const BootstrapState();

    final repo = ref.read(appBootstrapRepositoryProvider);
    final configResult = await repo.fetchConfig();

    AppBootstrapConfig config;
    if (configResult is ApiSuccess<AppBootstrapConfig>) {
      config = configResult.data;
    } else {
      config = await repo.readCachedConfig() ?? const AppBootstrapConfig();
    }

    ref.read(appBootstrapConfigProvider.notifier).update(config);

    final Object? rawVersion =
        overrideAppVersion ?? await ref.read(appVersionProvider.future);
    final String? currentVersion =
        rawVersion is String && rawVersion.trim().isNotEmpty
        ? rawVersion.trim()
        : null;

    if (config.maintenanceMode) {
      state = BootstrapState(
        outcome: BootstrapOutcome.maintenance,
        config: config,
      );
      return BootstrapOutcome.maintenance;
    }

    if (config.forceUpdate) {
      state = BootstrapState(
        outcome: BootstrapOutcome.forceUpdate,
        config: config,
      );
      return BootstrapOutcome.forceUpdate;
    }

    if (currentVersion == null) {
      if (kDebugMode) {
        debugPrint(
          '[Bootstrap] App version unknown; skipping minSupportedVersion gate.',
        );
      }
    } else if (isVersionBelow(currentVersion, config.minSupportedVersion)) {
      state = BootstrapState(
        outcome: BootstrapOutcome.forceUpdate,
        config: config,
      );
      return BootstrapOutcome.forceUpdate;
    }

    final tokens = await ref.read(tokenStoreProvider).readTokens();
    if (tokens == null) {
      state = BootstrapState(outcome: BootstrapOutcome.login, config: config);
      return BootstrapOutcome.login;
    }

    final checker = ref.read(bootstrapSessionCheckerProvider);
    if (checker == null) {
      state = BootstrapState(outcome: BootstrapOutcome.login, config: config);
      return BootstrapOutcome.login;
    }

    final session = await checker();
    if (!session.isAuthenticated) {
      ref
          .read(routeGuardStateProvider.notifier)
          .setState(const RouteGuardState.initial());
      state = BootstrapState(outcome: BootstrapOutcome.login, config: config);
      return BootstrapOutcome.login;
    }

    final onboardingStatus = session.onboardingCompleted
        ? OnboardingStatus.completed
        : OnboardingStatus.incomplete;
    ref
        .read(routeGuardStateProvider.notifier)
        .setState(
          RouteGuardState(
            authStatus: AuthSessionStatus.authenticated,
            onboardingStatus: onboardingStatus,
            entitlementStatus: EntitlementStatus.loading,
          ),
        );

    final outcome = session.onboardingCompleted
        ? BootstrapOutcome.learn
        : BootstrapOutcome.onboarding;
    state = BootstrapState(
      outcome: outcome,
      config: config,
      accountId: session.accountId,
    );
    return outcome;
  }
}

final bootstrapControllerProvider =
    NotifierProvider<BootstrapController, BootstrapState>(
      BootstrapController.new,
    );
