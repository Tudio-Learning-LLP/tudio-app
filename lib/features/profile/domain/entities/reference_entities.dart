import 'package:flutter/foundation.dart';

/// Reference syllabus entry from `GET /api/v1/reference/syllabi`.
@immutable
class ReferenceSyllabus {
  const ReferenceSyllabus({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameMl,
    this.classes = const <ReferenceClassLevel>[],
  });

  factory ReferenceSyllabus.fromJson(Object? json) {
    final map = json is Map ? json : const <Object?, Object?>{};
    final rawClasses = map['classes'];
    final classes = rawClasses is List
        ? rawClasses
              .whereType<Map<Object?, Object?>>()
              .map(ReferenceClassLevel.fromJson)
              .toList(growable: false)
        : const <ReferenceClassLevel>[];
    return ReferenceSyllabus(
      id: _str(map['id']),
      code: _str(map['code']),
      nameEn: _str(map['nameEn']),
      nameMl: _str(map['nameMl']),
      classes: classes,
    );
  }

  final String id;
  final String code;
  final String nameEn;
  final String nameMl;
  final List<ReferenceClassLevel> classes;

  Map<String, Object?> toJson() => {
    'id': id,
    'code': code,
    'nameEn': nameEn,
    'nameMl': nameMl,
    'classes': classes.map((c) => c.toJson()).toList(growable: false),
  };
}

/// Reference class level from `/reference/syllabi` or `/reference/classes`.
@immutable
class ReferenceClassLevel {
  const ReferenceClassLevel({
    required this.id,
    required this.code,
    required this.grade,
    required this.nameEn,
    required this.nameMl,
    required this.isLaunched,
    this.hasStreams = false,
    this.syllabusId,
  });

  factory ReferenceClassLevel.fromJson(Object? json) {
    final map = json is Map ? json : const <Object?, Object?>{};
    return ReferenceClassLevel(
      id: _str(map['id']),
      syllabusId: map['syllabusId'] is String
          ? map['syllabusId'] as String
          : null,
      code: _str(map['code']),
      grade: map['grade'] is int
          ? map['grade'] as int
          : (map['grade'] is num ? (map['grade'] as num).toInt() : 10),
      nameEn: _str(map['nameEn']),
      nameMl: _str(map['nameMl']),
      isLaunched: map['isLaunched'] == true,
      hasStreams: map['hasStreams'] == true,
    );
  }

  final String id;
  final String? syllabusId;
  final String code;
  final int grade;
  final String nameEn;
  final String nameMl;
  final bool isLaunched;
  final bool hasStreams;

  Map<String, Object?> toJson() => {
    'id': id,
    if (syllabusId != null) 'syllabusId': syllabusId,
    'code': code,
    'grade': grade,
    'nameEn': nameEn,
    'nameMl': nameMl,
    'isLaunched': isLaunched,
    'hasStreams': hasStreams,
  };
}

/// Reference district entry from `GET /api/v1/reference/districts`.
@immutable
class ReferenceDistrict {
  const ReferenceDistrict({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameMl,
  });

  factory ReferenceDistrict.fromJson(Object? json) {
    final map = json is Map ? json : const <Object?, Object?>{};
    return ReferenceDistrict(
      id: _str(map['id']),
      code: _str(map['code']),
      nameEn: _str(map['nameEn']),
      nameMl: _str(map['nameMl']),
    );
  }

  final String id;
  final String code;
  final String nameEn;
  final String nameMl;

  Map<String, Object?> toJson() => {
    'id': id,
    'code': code,
    'nameEn': nameEn,
    'nameMl': nameMl,
  };
}

@immutable
class ReferenceSchool {
  const ReferenceSchool({
    required this.id,
    required this.code,
    required this.name,
    required this.districtId,
  });

  factory ReferenceSchool.fromJson(Object? json) {
    final map = json is Map ? json : const <Object?, Object?>{};
    return ReferenceSchool(
      id: _str(map['id']),
      code: _str(map['code']),
      name: _str(map['name']),
      districtId: _str(map['districtId']),
    );
  }

  final String id;
  final String code;
  final String name;
  final String districtId;
}

@immutable
class ReferenceStream {
  const ReferenceStream({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameMl,
  });

  factory ReferenceStream.fromJson(Object? json) {
    final map = json is Map ? json : const <Object?, Object?>{};
    return ReferenceStream(
      id: _str(map['id']),
      code: _str(map['code']),
      nameEn: _str(map['nameEn']),
      nameMl: _str(map['nameMl']),
    );
  }

  final String id;
  final String code;
  final String nameEn;
  final String nameMl;
}

@immutable
class ReferenceAcademicYear {
  const ReferenceAcademicYear({
    required this.id,
    required this.code,
    required this.startDate,
    required this.endDate,
  });

  factory ReferenceAcademicYear.fromJson(Object? json) {
    final map = json is Map ? json : const <Object?, Object?>{};
    return ReferenceAcademicYear(
      id: _str(map['id']),
      code: _str(map['code']),
      startDate: _str(map['startDate']),
      endDate: _str(map['endDate']),
    );
  }

  final String id;
  final String code;
  final String startDate;
  final String endDate;
}

String _str(Object? v) => v is String ? v : '';
