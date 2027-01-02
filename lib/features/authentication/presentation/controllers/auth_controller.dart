import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/router/route_guards.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/security/device_identity.dart';
import '../../../../core/security/session_coordinator.dart';
import '../../../../core/security/token_store.dart';
import '../../../../core/storage/local_database/local_outbox.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../data/repositories/draft_auth_repository.dart';
import '../../data/repositories/otp_error_mapper.dart';
import '../../data/repositories/remote_auth_repository.dart';
import '../../domain/entities/auth_entities.dart';
import '../../domain/repositories/auth_repository.dart';
import 'otp_state_machine.dart';

@immutable
class AuthState {
  const AuthState({
    required this.status,
    this.accountId,
    this.pendingChallenge,
    this.isSubmitting = false,
    this.errorMessage,
    this.devices = const [],
    this.deletionReceipt,
    this.otpFlow = const OtpFlowState(),
  });

  const AuthState.initial()
    : status = AuthLifecycleStatus.signedOut,
      accountId = null,
      pendingChallenge = null,
      isSubmitting = false,
      errorMessage = null,
      devices = const [],
      deletionReceipt = null,
      otpFlow = const OtpFlowState();

  final AuthLifecycleStatus status;
  final String? accountId;
  final OtpChallenge? pendingChallenge;
  final bool isSubmitting;
  final String? errorMessage;
  final List<RegisteredDevice> devices;
  final DeletionReceipt? deletionReceipt;
  final OtpFlowState otpFlow;

  AuthState copyWith({
    AuthLifecycleStatus? status,
    String? accountId,
    bool clearAccountId = false,
    OtpChallenge? pendingChallenge,
    bool clearChallenge = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    List<RegisteredDevice>? devices,
    DeletionReceipt? deletionReceipt,
    OtpFlowState? otpFlow,
  }) {
    return AuthState(
      status: status ?? this.status,
      accountId: clearAccountId ? null : (accountId ?? this.accountId),
      pendingChallenge: clearChallenge
          ? null
          : (pendingChallenge ?? this.pendingChallenge),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      devices: devices ?? this.devices,
      deletionReceipt: deletionReceipt ?? this.deletionReceipt,
      otpFlow: otpFlow ?? this.otpFlow,
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.apiMode.isRemote) {
    return RemoteAuthRepository(
      apiClient: ref.watch(apiClientProvider),
      refreshDio: ref.watch(refreshDioProvider),
      tokenStore: ref.watch(tokenStoreProvider),
      deviceIdentity: ref.watch(deviceIdentityServiceProvider),
    );
  }
  if (config.environment.isProduction) {
    throw StateError(
      'DraftAuthRepository must not be used in production builds.',
    );
  }
  return DraftAuthRepository();
});

final localOutboxProvider = Provider<LocalOutbox>((ref) {
  return InMemoryLocalOutbox();
});

final sessionCoordinatorProvider = Provider<SessionCoordinator>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.apiMode.isRemote) {
    return ref.watch(coreSessionCoordinatorProvider);
  }
  final storage = ref.watch(secureStorageProvider);
  final repo = ref.watch(authRepositoryProvider);

  return SessionCoordinator(
    readAccessToken: () => storage.read(SecureStorageKeys.accessToken),
    performRefresh: () async {
      final refresh = await storage.read(SecureStorageKeys.refreshToken);
      if (refresh == null || refresh.isEmpty) return null;
      final result = await repo.refreshToken(refreshToken: refresh);
      return result.when(success: (token) => token, failure: (_) => null);
    },
    persistAccessToken: (token) =>
        storage.write(SecureStorageKeys.accessToken, token),
    clearCredentials: () async {
      await storage.delete(SecureStorageKeys.accessToken);
      await storage.delete(SecureStorageKeys.refreshToken);
    },
  );
});

class AuthController extends Notifier<AuthState> {
  Timer? _resendTimer;

  @override
  AuthState build() {
    ref.onDispose(_cancelResendTimer);
    return const AuthState.initial();
  }

  void _cancelResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = null;
  }

  void _startResendCountdown(int seconds) {
    _cancelResendTimer();
    if (seconds <= 0) {
      state = state.copyWith(
        otpFlow: state.otpFlow.copyWith(
          status: OtpFlowStatus.codeSent,
          resendCountdownSeconds: 0,
          clearError: true,
        ),
      );
      return;
    }

    state = state.copyWith(
      otpFlow: OtpFlowState(
        status: OtpFlowStatus.codeSent,
        resendCountdownSeconds: seconds,
      ),
    );
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final remaining = state.otpFlow.resendCountdownSeconds - 1;
      if (remaining <= 0) {
        timer.cancel();
        _resendTimer = null;
        state = state.copyWith(
          otpFlow: state.otpFlow.copyWith(resendCountdownSeconds: 0),
        );
      } else {
        state = state.copyWith(
          otpFlow: state.otpFlow.copyWith(resendCountdownSeconds: remaining),
        );
      }
    });
  }

  void clearPendingChallenge() {
    _cancelResendTimer();
    state = state.copyWith(
      status: AuthLifecycleStatus.signedOut,
      clearChallenge: true,
      clearError: true,
      isSubmitting: false,
      otpFlow: const OtpFlowState(),
    );
  }

  Future<bool> requestOtp(String rawPhone) async {
    final normalized = PhoneNormalizer.normalizeIndianMobile(rawPhone);
    if (normalized == null) {
      state = state.copyWith(
        errorMessage: 'Enter a valid 10-digit mobile number.',
        otpFlow: state.otpFlow.copyWith(
          status: OtpFlowStatus.failure,
          errorMessage: 'Enter a valid 10-digit mobile number.',
        ),
      );
      return false;
    }

    final coordinator = ref.read(sessionCoordinatorProvider);
    final startGen = coordinator.sessionGeneration;

    state = state.copyWith(
      isSubmitting: true,
      clearError: true,
      otpFlow: state.otpFlow.copyWith(
        status: OtpFlowStatus.sending,
        clearError: true,
      ),
    );
    final result = await ref
        .read(authRepositoryProvider)
        .requestOtp(phoneNumber: normalized);

    if (coordinator.sessionGeneration != startGen) {
      return false;
    }

    return result.when(
      success: (challenge) {
        final now = DateTime.now().toUtc();
        final resendSeconds = challenge.resendAvailableAtUtc
            .difference(now)
            .inSeconds
            .clamp(0, 600);
        state = state.copyWith(
          status: AuthLifecycleStatus.challengePending,
          pendingChallenge: challenge,
          isSubmitting: false,
          clearError: true,
        );
        _startResendCountdown(resendSeconds);
        return true;
      },
      failure: (err) {
        final kind = OtpErrorMapper.mapException(err);
        final msg = OtpErrorMapper.messageFor(kind, fallback: err.userMessage);
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: msg,
          otpFlow: state.otpFlow.copyWith(
            status: _flowStatusForError(kind),
            errorMessage: msg,
          ),
        );
        return false;
      },
    );
  }

  Future<bool> verifyOtp(String otp) async {
    final challenge = state.pendingChallenge;
    if (challenge == null) {
      state = state.copyWith(errorMessage: 'Request an OTP before verifying.');
      return false;
    }

    final coordinator = ref.read(sessionCoordinatorProvider);
    final startGen = coordinator.sessionGeneration;

    state = state.copyWith(
      isSubmitting: true,
      clearError: true,
      otpFlow: state.otpFlow.copyWith(
        status: OtpFlowStatus.verifying,
        clearError: true,
      ),
    );
    final result = await ref
        .read(authRepositoryProvider)
        .verifyOtp(
          challengeId: challenge.challengeId,
          phoneNumber: challenge.normalizedPhone,
          otp: otp,
        );

    if (coordinator.sessionGeneration != startGen) {
      return false;
    }

    return result.when(
      success: (tokens) async {
        _cancelResendTimer();
        final config = ref.read(appConfigProvider);
        if (!config.apiMode.isRemote) {
          final storage = ref.read(secureStorageProvider);
          await storage.write(
            SecureStorageKeys.accessToken,
            tokens.accessToken,
          );
          await storage.write(
            SecureStorageKeys.refreshToken,
            tokens.refreshToken,
          );
        }

        final onboardingStatus = tokens.onboardingCompleted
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

        state = state.copyWith(
          status: tokens.onboardingCompleted
              ? AuthLifecycleStatus.ready
              : AuthLifecycleStatus.authenticatedIncompleteOnboarding,
          accountId: tokens.accountId,
          clearChallenge: true,
          isSubmitting: false,
          clearError: true,
          otpFlow: const OtpFlowState(),
        );
        return true;
      },
      failure: (err) {
        final kind = OtpErrorMapper.mapException(err);
        final msg = OtpErrorMapper.messageFor(kind, fallback: err.userMessage);
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: msg,
          otpFlow: state.otpFlow.copyWith(
            status: _flowStatusForError(kind),
            errorMessage: msg,
          ),
        );
        return false;
      },
    );
  }

  OtpFlowStatus _flowStatusForError(OtpErrorKind kind) {
    return switch (kind) {
      OtpErrorKind.wrongCode => OtpFlowStatus.wrongCode,
      OtpErrorKind.expired => OtpFlowStatus.expired,
      OtpErrorKind.locked => OtpFlowStatus.locked,
      OtpErrorKind.rateLimited => OtpFlowStatus.rateLimited,
      OtpErrorKind.offline => OtpFlowStatus.offline,
      OtpErrorKind.timeout ||
      OtpErrorKind.validation ||
      OtpErrorKind.failure => OtpFlowStatus.failure,
    };
  }

  Future<void> loadDevices() async {
    final coordinator = ref.read(sessionCoordinatorProvider);
    final startGen = coordinator.sessionGeneration;
    final result = await ref.read(authRepositoryProvider).fetchDevices();
    if (coordinator.sessionGeneration != startGen) return;

    result.when(
      success: (devices) {
        state = state.copyWith(devices: devices, clearError: true);
      },
      failure: (err) {
        state = state.copyWith(errorMessage: err.userMessage);
      },
    );
  }

  Future<void> revokeDevice(RegisteredDevice device) async {
    final result = await ref
        .read(authRepositoryProvider)
        .revokeDevice(deviceId: device.deviceId);

    await result.when(
      success: (_) async {
        if (device.isCurrentDevice) {
          await logout();
        } else {
          state = state.copyWith(
            devices: state.devices
                .where((d) => d.deviceId != device.deviceId)
                .toList(growable: false),
          );
        }
      },
      failure: (err) async {
        state = state.copyWith(errorMessage: err.userMessage);
      },
    );
  }

  Future<bool> submitAccountDeletion({
    required String reauthChallengeId,
    required String reauthOtp,
    required String idempotencyKey,
  }) async {
    final currentAccount = state.accountId;
    state = state.copyWith(isSubmitting: true, clearError: true);

    final result = await ref
        .read(authRepositoryProvider)
        .requestAccountDeletion(
          reauthChallengeId: reauthChallengeId,
          reauthOtp: reauthOtp,
          idempotencyKey: idempotencyKey,
        );

    return result.when(
      success: (receipt) async {
        await _clearLocalSessionAndAccountData(currentAccount);
        state = AuthState(
          status: AuthLifecycleStatus.signedOut,
          deletionReceipt: receipt,
        );
        return true;
      },
      failure: (err) {
        final message = err is NetworkException
            ? 'Unable to reach server. Deletion is NOT accepted while offline.'
            : err.userMessage;
        state = state.copyWith(isSubmitting: false, errorMessage: message);
        return false;
      },
    );
  }

  Future<void> logout() async {
    final currentAccount = state.accountId;
    _cancelResendTimer();
    state = state.copyWith(status: AuthLifecycleStatus.signingOut);
    try {
      // Send POST /auth/logout with Bearer header (no body) before clearing.
      await ref.read(authRepositoryProvider).logout();
    } catch (_) {
      // Always clear local session even if remote logout fails.
    } finally {
      await _clearLocalSessionAndAccountData(currentAccount);
      state = const AuthState.initial();
    }
  }

  Future<void> _clearLocalSessionAndAccountData(String? accountId) async {
    await ref.read(sessionCoordinatorProvider).invalidateSession();
    if (accountId != null) {
      await ref.read(localOutboxProvider).clearForAccount(accountId);
    }
    ref
        .read(routeGuardStateProvider.notifier)
        .setState(const RouteGuardState.initial());
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
