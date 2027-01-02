import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authentication/domain/entities/auth_entities.dart';
import '../../../authentication/presentation/controllers/auth_controller.dart';

enum PersonalGender { male, female, other }

/// Canonical ordered list of the 14 districts of Kerala.
const List<String> keralaDistricts = [
  'Thiruvananthapuram',
  'Kollam',
  'Pathanamthitta',
  'Alappuzha',
  'Kottayam',
  'Idukki',
  'Ernakulam',
  'Thrissur',
  'Palakkad',
  'Malappuram',
  'Kozhikode',
  'Wayanad',
  'Kannur',
  'Kasaragod',
];

const int _minAge = 11;
const int _maxAge = 20;
const int _defaultAge = 15;

const String syllabusKerala = 'kerala_scert';
const String syllabusTamilNadu = 'tamil_nadu_scert';
const List<int> availableClasses = [8, 9, 10, 11, 12];

@immutable
class PersonalSetupState {
  const PersonalSetupState({
    this.name = '',
    this.gender,
    this.age = _defaultAge,
    this.district,
    this.districtId,
    this.syllabus,
    this.syllabusId,
    this.classLevel,
    this.classLevelId,
    this.preferredLanguage = 'ML',
    this.interests = const <String>[],
  });

  final String name;
  final PersonalGender? gender;
  final int age;
  final String? district;
  final String? districtId;
  final String? syllabus;
  final String? syllabusId;
  final int? classLevel;
  final String? classLevelId;
  final String preferredLanguage;
  final List<String> interests;

  bool get isValid =>
      name.trim().isNotEmpty && gender != null && district != null;

  bool get isAcademicValid => syllabus != null && classLevel != null;

  PersonalSetupState copyWith({
    String? name,
    PersonalGender? gender,
    int? age,
    String? district,
    String? districtId,
    bool clearDistrictId = false,
    String? syllabus,
    String? syllabusId,
    int? classLevel,
    String? classLevelId,
    String? preferredLanguage,
    List<String>? interests,
  }) {
    return PersonalSetupState(
      name: name ?? this.name,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      district: district ?? this.district,
      districtId: clearDistrictId ? null : (districtId ?? this.districtId),
      syllabus: syllabus ?? this.syllabus,
      syllabusId: syllabusId ?? this.syllabusId,
      classLevel: classLevel ?? this.classLevel,
      classLevelId: classLevelId ?? this.classLevelId,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      interests: interests ?? this.interests,
    );
  }
}

/// In-memory form-state notifier for "03 · Personal setup".
///
/// Resets whenever the authenticated account or signed-out state changes.
/// Step 1 data is intentionally NEVER persisted to disk.
class PersonalSetupNotifier extends Notifier<PersonalSetupState> {
  @override
  PersonalSetupState build() {
    ref.watch(authControllerProvider.select((s) => s.accountId));
    ref.watch(
      authControllerProvider.select(
        (s) => s.status == AuthLifecycleStatus.signedOut,
      ),
    );
    return const PersonalSetupState();
  }

  void setName(String value) {
    state = state.copyWith(name: value);
  }

  void setGender(PersonalGender value) {
    state = state.copyWith(gender: value);
  }

  void setAge(int value) {
    state = state.copyWith(age: value.clamp(_minAge, _maxAge));
  }

  void setDistrict(String? value, {String? districtId}) {
    state = state.copyWith(
      district: value,
      districtId: districtId,
      clearDistrictId: districtId == null || districtId.isEmpty,
    );
  }

  void setSyllabus(String value, {String? syllabusId}) {
    state = state.copyWith(syllabus: value, syllabusId: syllabusId);
  }

  void setClassLevel(int value, {String? classLevelId}) {
    state = state.copyWith(classLevel: value, classLevelId: classLevelId);
  }

  void setPreferredLanguage(String value) {
    state = state.copyWith(preferredLanguage: value);
  }

  void setInterests(List<String> value) {
    state = state.copyWith(interests: List<String>.unmodifiable(value));
  }
}

final personalSetupProvider =
    NotifierProvider<PersonalSetupNotifier, PersonalSetupState>(
      PersonalSetupNotifier.new,
    );
