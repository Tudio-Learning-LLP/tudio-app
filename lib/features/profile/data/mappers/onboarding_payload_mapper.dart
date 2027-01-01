import '../../presentation/controllers/personal_setup_controller.dart';

/// Maps local onboarding UI selections into `PATCH /api/v1/me` payloads.
abstract final class OnboardingPayloadMapper {
  /// Exact 9 GK interest strings accepted verbatim by the backend.
  static const List<String> canonicalGkInterests = [
    'Sports',
    'Games',
    'Science',
    'Technology',
    'Nature',
    'Space',
    'History',
    'Animals',
    'Entertainment',
  ];

  /// Converts an age integer into a `YYYY-MM-DD` date of birth string.
  ///
  /// DERIVED: `DateTime(today.year - age, today.month, today.day)` — note that
  /// in Dart, leap-day input `(2026-02-29)` or target non-leap year `(2011-02-29)`
  /// rolls forward to `March 1`.
  /// TODO(backend-q4): Remove derivation once backend confirms whether
  /// `PATCH /api/v1/me` can accept `ageYears` or birth year directly.
  static String dateOfBirthFromAge(int age, DateTime today) {
    final dob = DateTime(today.year - age, today.month, today.day);
    final yyyy = dob.year.toString().padLeft(4, '0');
    final mm = dob.month.toString().padLeft(2, '0');
    final dd = dob.day.toString().padLeft(2, '0');
    return '$yyyy-$mm-$dd';
  }

  /// Maps UI gender enum to backend enum string (`MALE|FEMALE|OTHER|PREFER_NOT_TO_SAY`).
  static String mapGender(PersonalGender gender) {
    return switch (gender) {
      PersonalGender.male => 'MALE',
      PersonalGender.female => 'FEMALE',
      PersonalGender.other => 'OTHER',
    };
  }

  /// Safely parses a backend gender string with fallback to `PREFER_NOT_TO_SAY`.
  static String normalizeGender(Object? raw) {
    if (raw is! String) return 'PREFER_NOT_TO_SAY';
    switch (raw.trim().toUpperCase()) {
      case 'MALE':
      case 'FEMALE':
      case 'OTHER':
      case 'PREFER_NOT_TO_SAY':
        return raw.trim().toUpperCase();
      default:
        return 'PREFER_NOT_TO_SAY';
    }
  }

  /// Safely parses a backend language string (`ML` | `EN`) with fallback `'ML'`.
  static String normalizeLanguageCode(Object? raw) {
    if (raw is! String) return 'ML';
    switch (raw.trim().toUpperCase()) {
      case 'EN':
        return 'EN';
      case 'ML':
      default:
        return 'ML';
    }
  }

  /// Builds the `PATCH /api/v1/me` request body.
  /// Intentionally omits `schoolId` / `schoolNameFreeText` (not collected).
  static Map<String, Object?> buildPatchMeBody({
    required String fullName,
    required String classLevelId,
    required int age,
    required PersonalGender gender,
    required DateTime today,
    String? districtId,
    String? preferredLanguage,
    List<String>? interests,
  }) {
    final validInterests = interests
        ?.where(canonicalGkInterests.contains)
        .toList(growable: false);
    return <String, Object?>{
      'fullName': fullName.trim(),
      'classLevelId': classLevelId,
      'dateOfBirth': dateOfBirthFromAge(age, today),
      'gender': mapGender(gender),
      if (districtId != null && districtId.isNotEmpty) 'districtId': districtId,
      if (preferredLanguage != null && preferredLanguage.isNotEmpty)
        'preferredLanguage': normalizeLanguageCode(preferredLanguage),
      if (validInterests != null && validInterests.isNotEmpty)
        'interests': validInterests,
    };
  }
}
