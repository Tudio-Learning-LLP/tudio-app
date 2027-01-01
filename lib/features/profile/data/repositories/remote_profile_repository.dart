import 'package:flutter/foundation.dart';

import '../../../../app/router/route_guards.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/profile_entities.dart';
import '../../domain/repositories/profile_repository.dart';
import '../mappers/onboarding_payload_mapper.dart';

/// Tolerant parser for UNKNOWN `ConsentRecord` shape from `/api/v1/me/consents`.
@immutable
class RemoteConsentRecord {
  const RemoteConsentRecord({
    this.id = '',
    this.displayedScope = '',
    this.status = '',
    this.raw = const <String, Object?>{},
  });

  factory RemoteConsentRecord.fromJson(Object? json) {
    final map = json is Map
        ? json.map((k, v) => MapEntry(k.toString(), v))
        : const <String, Object?>{};
    return RemoteConsentRecord(
      id: map['id'] is String ? map['id'] as String : '',
      displayedScope: map['displayedScope'] is String
          ? map['displayedScope'] as String
          : '',
      status: map['status'] is String ? map['status'] as String : '',
      raw: Map<String, Object?>.unmodifiable(map),
    );
  }

  final String id;
  final String displayedScope;
  final String status;

  /// UNKNOWN exact backend shape — preserved raw without crashing.
  final Map<String, Object?> raw;
}

/// Parsed response for `GET /api/v1/me` and `PATCH /api/v1/me`.
@immutable
class RemoteMePayload {
  const RemoteMePayload({
    required this.profile,
    required this.onboardingCompleted,
    required this.rawEntitlements,
    this.preferredLanguage = 'ML',
    this.classLevelId,
    this.districtId,
    this.interests = const <String>[],
  });

  factory RemoteMePayload.fromJson(Object? json) {
    final root = json is Map ? json : const <Object?, Object?>{};
    final prof = root['profile'] is Map
        ? root['profile'] as Map
        : const <Object?, Object?>{};
    final cls = prof['classLevel'] is Map
        ? prof['classLevel'] as Map
        : const <Object?, Object?>{};
    final rawInterests = prof['interests'];
    final interests = rawInterests is List
        ? rawInterests.whereType<String>().toList(growable: false)
        : const <String>[];
    final rawEnt = root['entitlements'];
    final entitlements = rawEnt is List
        ? List<Object?>.unmodifiable(rawEnt)
        : const <Object?>[];

    return RemoteMePayload(
      profile: StudentProfile(
        accountId: _str(root['id']),
        name: _str(prof['fullName']),
        district: _str(prof['districtId']),
        school: _str(prof['schoolNameFreeText']),
        classLevel: cls['grade'] is int
            ? cls['grade'] as int
            : (cls['grade'] is num ? (cls['grade'] as num).toInt() : 10),
        dateOfBirthIso: _str(prof['dateOfBirth']),
        gender: OnboardingPayloadMapper.normalizeGender(prof['gender']),
        academicYear: _str(root['academicYear']),
      ),
      onboardingCompleted: prof['onboardingCompleted'] == true,
      rawEntitlements: entitlements,
      preferredLanguage: OnboardingPayloadMapper.normalizeLanguageCode(
        prof['preferredLanguage'],
      ),
      classLevelId: prof['classLevelId'] is String
          ? prof['classLevelId'] as String
          : null,
      districtId: prof['districtId'] is String
          ? prof['districtId'] as String
          : null,
      interests: interests,
    );
  }

  final StudentProfile profile;
  final bool onboardingCompleted;

  /// UNKNOWN exact entitlement element shape — parsed tolerantly.
  final List<Object?> rawEntitlements;
  final String preferredLanguage;
  final String? classLevelId;
  final String? districtId;
  final List<String> interests;
}

/// Live staging/production implementation of [ProfileRepository].
class RemoteProfileRepository implements ProfileRepository {
  RemoteProfileRepository(this._apiClient);

  final ApiClient _apiClient;

  RemoteMePayload? _lastMe;
  RemoteMePayload? get lastMe => _lastMe;

  Future<ApiResult<RemoteMePayload>> fetchMe() async {
    final result = await _apiClient.get<RemoteMePayload>(
      '/me',
      parser: RemoteMePayload.fromJson,
    );
    if (result is ApiSuccess<RemoteMePayload>) {
      _lastMe = result.data;
    }
    return result;
  }

  Future<ApiResult<RemoteMePayload>> patchMe(Map<String, Object?> body) async {
    final result = await _apiClient.patch<RemoteMePayload>(
      '/me',
      data: body,
      parser: RemoteMePayload.fromJson,
    );
    if (result is ApiSuccess<RemoteMePayload>) {
      _lastMe = result.data;
    }
    return result;
  }

  /// Plumbing for `POST /api/v1/me/consents` (terms or guardian consent).
  Future<ApiResult<RemoteConsentRecord>> recordConsent({
    required String displayedScope,
    String? guardianName,
    String? guardianPhone,
    String? relationshipType,
    String? otpChallengeId,
    String? otpCode,
  }) async {
    return _apiClient.post<RemoteConsentRecord>(
      '/me/consents',
      data: <String, Object?>{
        'displayedScope': displayedScope,
        if (guardianName != null && guardianName.isNotEmpty)
          'guardianName': guardianName,
        if (guardianPhone != null && guardianPhone.isNotEmpty)
          'guardianPhone': guardianPhone,
        if (relationshipType != null && relationshipType.isNotEmpty)
          'relationshipType': relationshipType,
        if (otpChallengeId != null && otpChallengeId.isNotEmpty)
          'otpChallengeId': otpChallengeId,
        if (otpCode != null && otpCode.isNotEmpty) 'otpCode': otpCode,
      },
      parser: RemoteConsentRecord.fromJson,
    );
  }

  /// Plumbing for `GET /api/v1/me/consents`.
  Future<ApiResult<List<RemoteConsentRecord>>> fetchConsents() async {
    return _apiClient.get<List<RemoteConsentRecord>>(
      '/me/consents',
      parser: (json) {
        if (json is! List) return const <RemoteConsentRecord>[];
        return json
            .whereType<Map<Object?, Object?>>()
            .map(RemoteConsentRecord.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<ApiResult<StudentProfile>> fetchProfile() async {
    final res = await fetchMe();
    return res.map((me) => me.profile);
  }

  @override
  Future<ApiResult<StudentProfile>> saveProfile({
    required String name,
    required String district,
    required String school,
    required int classLevel,
    required String dateOfBirthIso,
    required String gender,
  }) async {
    final body = <String, Object?>{
      'fullName': name.trim(),
      'classLevelId': _lastMe?.classLevelId ?? '',
      'dateOfBirth': dateOfBirthIso,
      'gender': OnboardingPayloadMapper.normalizeGender(gender),
      if (district.isNotEmpty) 'districtId': district,
    };
    final res = await patchMe(body);
    return res.map((me) => me.profile);
  }

  @override
  Future<ApiResult<GuardianConsentState>> requestGuardianConsent({
    required String guardianPhone,
    required String policyVersion,
  }) async {
    return _apiClient.post<GuardianConsentState>(
      '/me/consents/guardian-otp',
      data: <String, Object?>{'guardianPhone': guardianPhone},
      parser: (json) {
        final map = json is Map ? json : const <Object?, Object?>{};
        return GuardianConsentState(
          status: GuardianConsentStatus.pending,
          policyVersion: policyVersion,
          challengeId: map['challengeId'] is String
              ? map['challengeId'] as String
              : null,
        );
      },
    );
  }

  @override
  Future<ApiResult<GuardianConsentState>> verifyGuardianConsent({
    required String challengeId,
    required String otp,
  }) async {
    final res = await recordConsent(
      displayedScope: 'Guardian consent verification',
      otpChallengeId: challengeId,
      otpCode: otp,
    );
    return res.map(
      (_) => const GuardianConsentState(
        status: GuardianConsentStatus.granted,
        policyVersion: 'v1',
      ),
    );
  }

  @override
  Future<ApiResult<AcademicEntitlement>> fetchEntitlement() async {
    return _apiClient.get<AcademicEntitlement>(
      '/me/entitlements',
      parser: (json) {
        // UNKNOWN exact shape: accept list or map tolerantly.
        final list = json is List ? json : const <Object?>[];
        final hasActive = list.any((item) {
          if (item is! Map) return false;
          final st = item['status'];
          return st is String && st.toUpperCase() == 'ACTIVE';
        });
        return AcademicEntitlement(
          accountId: _lastMe?.profile.accountId ?? '',
          status: hasActive
              ? EntitlementStatus.granted
              : EntitlementStatus.unavailable,
          classLevel: _lastMe?.profile.classLevel ?? 10,
          academicYear: _lastMe?.profile.academicYear ?? '',
          isFreeLaunchAccess: hasActive,
        );
      },
    );
  }
}

String _str(Object? v) => v is String ? v : '';
