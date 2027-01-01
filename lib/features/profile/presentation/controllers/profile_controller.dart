import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/router/route_guards.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/network/dio_client.dart';
import '../../../authentication/presentation/controllers/auth_controller.dart';
import '../../data/mappers/onboarding_payload_mapper.dart';
import '../../data/repositories/draft_profile_repository.dart';
import '../../data/repositories/remote_profile_repository.dart';
import '../../domain/entities/profile_entities.dart';
import '../../domain/repositories/profile_repository.dart';
import 'personal_setup_controller.dart';

@immutable
class ProfileState {
  const ProfileState({
    this.profile,
    this.consent,
    this.entitlement,
    this.isLoading = false,
    this.errorMessage,
  });

  final StudentProfile? profile;
  final GuardianConsentState? consent;
  final AcademicEntitlement? entitlement;
  final bool isLoading;
  final String? errorMessage;

  ProfileState copyWith({
    StudentProfile? profile,
    GuardianConsentState? consent,
    AcademicEntitlement? entitlement,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      consent: consent ?? this.consent,
      entitlement: entitlement ?? this.entitlement,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.apiMode.isRemote) {
    return RemoteProfileRepository(ref.watch(apiClientProvider));
  }
  if (config.environment.isProduction) {
    throw StateError(
      'DraftProfileRepository must not be used in production builds.',
    );
  }
  return DraftProfileRepository();
});

class ProfileController extends Notifier<ProfileState> {
  @override
  ProfileState build() {
    // Reset profile/entitlement state whenever auth account changes or logs out.
    ref.watch(authControllerProvider.select((s) => s.accountId));
    return const ProfileState();
  }

  /// Loads `GET /api/v1/me` (or fake profile in `API_MODE=fake`) and updates
  /// local profile state.
  Future<bool> loadMe() async {
    final coordinator = ref.read(sessionCoordinatorProvider);
    final startGen = coordinator.sessionGeneration;

    state = state.copyWith(isLoading: true, clearError: true);
    final repo = ref.read(profileRepositoryProvider);
    if (repo is RemoteProfileRepository) {
      final result = await repo.fetchMe();
      if (coordinator.sessionGeneration != startGen) return false;
      return result.when(
        success: (me) {
          state = state.copyWith(
            profile: me.profile,
            isLoading: false,
            clearError: true,
          );
          final currentGuard = ref.read(routeGuardStateProvider);
          ref
              .read(routeGuardStateProvider.notifier)
              .setState(
                RouteGuardState(
                  authStatus: currentGuard.authStatus,
                  onboardingStatus: me.onboardingCompleted
                      ? OnboardingStatus.completed
                      : OnboardingStatus.incomplete,
                  entitlementStatus: currentGuard.entitlementStatus,
                ),
              );
          return true;
        },
        failure: (err) {
          state = state.copyWith(
            isLoading: false,
            errorMessage: err.userMessage,
          );
          return false;
        },
      );
    }

    final result = await repo.fetchProfile();
    if (coordinator.sessionGeneration != startGen) return false;
    return result.when(
      success: (profile) {
        state = state.copyWith(
          profile: profile,
          isLoading: false,
          clearError: true,
        );
        return true;
      },
      failure: (err) {
        state = state.copyWith(isLoading: false, errorMessage: err.userMessage);
        return false;
      },
    );
  }

  /// Submits ONE `PATCH /api/v1/me` request after Step 2 completes.
  ///
  /// Does not collect or send school fields. Maps backend validation
  /// `details[]` into a readable message when available.
  Future<bool> submitOnboarding({
    required PersonalSetupState setup,
    required String classLevelId,
    DateTime? today,
  }) async {
    final gender = setup.gender;
    if (setup.name.trim().isEmpty || gender == null || classLevelId.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Please complete all required profile details.',
      );
      return false;
    }

    final coordinator = ref.read(sessionCoordinatorProvider);
    final startGen = coordinator.sessionGeneration;
    final repo = ref.read(profileRepositoryProvider);

    state = state.copyWith(isLoading: true, clearError: true);
    if (repo is RemoteProfileRepository) {
      final body = OnboardingPayloadMapper.buildPatchMeBody(
        fullName: setup.name,
        classLevelId: classLevelId,
        age: setup.age,
        gender: gender,
        today: today ?? DateTime.now(),
        districtId: setup.districtId,
        preferredLanguage: setup.preferredLanguage,
        interests: setup.interests,
      );
      final result = await repo.patchMe(body);
      if (coordinator.sessionGeneration != startGen) return false;

      return result.when(
        success: (me) {
          state = state.copyWith(
            profile: me.profile,
            isLoading: false,
            clearError: true,
          );
          final currentGuard = ref.read(routeGuardStateProvider);
          ref
              .read(routeGuardStateProvider.notifier)
              .setState(
                RouteGuardState(
                  authStatus: currentGuard.authStatus,
                  onboardingStatus: me.onboardingCompleted
                      ? OnboardingStatus.completed
                      : currentGuard.onboardingStatus,
                  entitlementStatus: currentGuard.entitlementStatus,
                ),
              );
          return true;
        },
        failure: (err) {
          String message = err.userMessage;
          final cause = err.cause;
          if (cause is AppFailure && cause.details.isNotEmpty) {
            final joined = cause.details
                .map((d) => d is Map ? d['message'] ?? d.toString() : '$d')
                .where((s) => s.toString().trim().isNotEmpty)
                .join('\n');
            if (joined.isNotEmpty) message = joined;
          }
          state = state.copyWith(isLoading: false, errorMessage: message);
          return false;
        },
      );
    }

    final dob = OnboardingPayloadMapper.dateOfBirthFromAge(
      setup.age,
      today ?? DateTime.now(),
    );
    final fallbackResult = await repo.saveProfile(
      name: setup.name,
      district: setup.district ?? '',
      school: '',
      classLevel: setup.classLevel ?? 10,
      dateOfBirthIso: dob,
      gender: OnboardingPayloadMapper.mapGender(gender),
    );
    if (coordinator.sessionGeneration != startGen) return false;
    return fallbackResult.when(
      success: (profile) {
        state = state.copyWith(
          profile: profile,
          isLoading: false,
          clearError: true,
        );
        return true;
      },
      failure: (err) {
        state = state.copyWith(isLoading: false, errorMessage: err.userMessage);
        return false;
      },
    );
  }

  /// Flag-gated hook to record login terms consent (`POST /api/v1/me/consents`).
  /// Disabled by default until backend confirms exact `displayedScope` wording.
  Future<void> recordTermsConsent({required String displayedScope}) async {
    final config = ref.read(appConfigProvider);
    if (!config.enableLoginTermsConsent || !config.apiMode.isRemote) return;
    final repo = ref.read(profileRepositoryProvider);
    if (repo is RemoteProfileRepository) {
      await repo.recordConsent(displayedScope: displayedScope);
    }
  }

  Future<bool> saveOnboardingProfile({
    required String name,
    required String district,
    required String school,
    required int classLevel,
    required String dateOfBirthIso,
    required String gender,
  }) async {
    final coordinator = ref.read(sessionCoordinatorProvider);
    final startGen = coordinator.sessionGeneration;

    state = state.copyWith(isLoading: true, clearError: true);
    final result = await ref
        .read(profileRepositoryProvider)
        .saveProfile(
          name: name,
          district: district,
          school: school,
          classLevel: classLevel,
          dateOfBirthIso: dateOfBirthIso,
          gender: gender,
        );

    if (coordinator.sessionGeneration != startGen) {
      return false;
    }

    return result.when(
      success: (profile) {
        state = state.copyWith(
          profile: profile,
          isLoading: false,
          clearError: true,
        );
        return true;
      },
      failure: (err) {
        state = state.copyWith(isLoading: false, errorMessage: err.userMessage);
        return false;
      },
    );
  }

  Future<bool> requestConsent({
    required String guardianPhone,
    required String policyVersion,
  }) async {
    final coordinator = ref.read(sessionCoordinatorProvider);
    final startGen = coordinator.sessionGeneration;

    state = state.copyWith(isLoading: true, clearError: true);
    final result = await ref
        .read(profileRepositoryProvider)
        .requestGuardianConsent(
          guardianPhone: guardianPhone,
          policyVersion: policyVersion,
        );

    if (coordinator.sessionGeneration != startGen) return false;

    return result.when(
      success: (consent) {
        state = state.copyWith(consent: consent, isLoading: false);
        return true;
      },
      failure: (err) {
        state = state.copyWith(isLoading: false, errorMessage: err.userMessage);
        return false;
      },
    );
  }

  Future<bool> verifyConsent(String otp) async {
    final challengeId = state.consent?.challengeId;
    if (challengeId == null) {
      state = state.copyWith(errorMessage: 'Request guardian consent first.');
      return false;
    }

    final coordinator = ref.read(sessionCoordinatorProvider);
    final startGen = coordinator.sessionGeneration;

    state = state.copyWith(isLoading: true, clearError: true);
    final result = await ref
        .read(profileRepositoryProvider)
        .verifyGuardianConsent(challengeId: challengeId, otp: otp);

    if (coordinator.sessionGeneration != startGen) return false;

    return result.when(
      success: (consent) async {
        state = state.copyWith(consent: consent, isLoading: false);
        await refreshEntitlement();
        return true;
      },
      failure: (err) {
        state = state.copyWith(
          consent: GuardianConsentState(
            status: GuardianConsentStatus.denied,
            policyVersion: state.consent?.policyVersion ?? '2027-02-v1',
          ),
          isLoading: false,
          errorMessage: err.userMessage,
        );
        return false;
      },
    );
  }

  Future<void> refreshEntitlement() async {
    final coordinator = ref.read(sessionCoordinatorProvider);
    final startGen = coordinator.sessionGeneration;

    final result = await ref.read(profileRepositoryProvider).fetchEntitlement();
    if (coordinator.sessionGeneration != startGen) return;

    result.when(
      success: (entitlement) {
        state = state.copyWith(entitlement: entitlement, clearError: true);
        final currentGuard = ref.read(routeGuardStateProvider);
        ref
            .read(routeGuardStateProvider.notifier)
            .setState(
              RouteGuardState(
                authStatus: currentGuard.authStatus,
                onboardingStatus:
                    state.consent?.status == GuardianConsentStatus.granted
                    ? OnboardingStatus.completed
                    : currentGuard.onboardingStatus,
                entitlementStatus: entitlement.status,
              ),
            );
      },
      failure: (err) {
        state = state.copyWith(errorMessage: err.userMessage);
      },
    );
  }
}

final profileControllerProvider =
    NotifierProvider<ProfileController, ProfileState>(ProfileController.new);
