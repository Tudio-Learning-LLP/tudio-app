import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/app_config.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/preferences.dart';
import '../../domain/entities/reference_entities.dart';
import '../../domain/repositories/reference_repository.dart';
import '../../presentation/controllers/personal_setup_controller.dart';

/// Live reference data repository with memory + disk cache and bundled
/// Kerala district fallback (names only; UUIDs require API fetch).
class RemoteReferenceRepository implements ReferenceRepository {
  RemoteReferenceRepository(this._apiClient, this._preferences);

  static const String _districtsCacheKey = 'cached_reference_districts_json';
  static const String _syllabiCacheKey = 'cached_reference_syllabi_json';
  static const String _classesCacheKey = 'cached_reference_classes_json';

  final ApiClient _apiClient;
  final PreferencesService _preferences;

  List<ReferenceDistrict>? _memDistricts;
  List<ReferenceSyllabus>? _memSyllabi;
  List<ReferenceClassLevel>? _memClasses;

  @override
  Future<ApiResult<List<ReferenceSyllabus>>> fetchSyllabi() async {
    if (_memSyllabi != null) return ApiSuccess(_memSyllabi!);
    final res = await _apiClient.get<List<ReferenceSyllabus>>(
      '/reference/syllabi',
      skipAuth: true,
      parser: (json) {
        if (json is! List) return const <ReferenceSyllabus>[];
        return json
            .whereType<Map<Object?, Object?>>()
            .map(ReferenceSyllabus.fromJson)
            .toList(growable: false);
      },
    );
    if (res is ApiSuccess<List<ReferenceSyllabus>>) {
      _memSyllabi = res.data;
      await _preferences.setString(
        _syllabiCacheKey,
        jsonEncode(res.data.map((s) => s.toJson()).toList(growable: false)),
      );
      return res;
    }
    final cached = await _readCachedList(
      _syllabiCacheKey,
      ReferenceSyllabus.fromJson,
    );
    if (cached != null) {
      _memSyllabi = cached;
      return ApiSuccess(cached);
    }
    return res;
  }

  @override
  Future<ApiResult<List<ReferenceClassLevel>>> fetchClasses() async {
    if (_memClasses != null) return ApiSuccess(_memClasses!);
    final res = await _apiClient.get<List<ReferenceClassLevel>>(
      '/reference/classes',
      skipAuth: true,
      parser: (json) {
        if (json is! List) return const <ReferenceClassLevel>[];
        return json
            .whereType<Map<Object?, Object?>>()
            .map(ReferenceClassLevel.fromJson)
            .where((c) => c.isLaunched)
            .toList(growable: false);
      },
    );
    if (res is ApiSuccess<List<ReferenceClassLevel>>) {
      _memClasses = res.data;
      await _preferences.setString(
        _classesCacheKey,
        jsonEncode(res.data.map((c) => c.toJson()).toList(growable: false)),
      );
      return res;
    }
    final cached = await _readCachedList(
      _classesCacheKey,
      ReferenceClassLevel.fromJson,
    );
    if (cached != null) {
      _memClasses = cached.where((c) => c.isLaunched).toList(growable: false);
      return ApiSuccess(_memClasses!);
    }
    return res;
  }

  @override
  Future<ApiResult<List<ReferenceDistrict>>> fetchDistricts() async {
    if (_memDistricts != null) return ApiSuccess(_memDistricts!);
    final res = await _apiClient.get<List<ReferenceDistrict>>(
      '/reference/districts',
      skipAuth: true,
      parser: (json) {
        if (json is! List) return const <ReferenceDistrict>[];
        return json
            .whereType<Map<Object?, Object?>>()
            .map(ReferenceDistrict.fromJson)
            .toList(growable: false);
      },
    );
    if (res is ApiSuccess<List<ReferenceDistrict>>) {
      _memDistricts = res.data;
      await _preferences.setString(
        _districtsCacheKey,
        jsonEncode(res.data.map((d) => d.toJson()).toList(growable: false)),
      );
      return res;
    }
    final cached = await _readCachedList(
      _districtsCacheKey,
      ReferenceDistrict.fromJson,
    );
    if (cached != null) {
      _memDistricts = cached;
      return ApiSuccess(cached);
    }
    return ApiSuccess(
      keralaDistricts
          .map(
            (name) => ReferenceDistrict(
              id: '',
              code: name.substring(0, 3).toUpperCase(),
              nameEn: name,
              nameMl: name,
            ),
          )
          .toList(growable: false),
    );
  }

  @override
  Future<ApiResult<List<ReferenceSchool>>> fetchSchools(
    String districtId,
  ) async {
    return _apiClient.get<List<ReferenceSchool>>(
      '/reference/districts/$districtId/schools',
      skipAuth: true,
      parser: (json) {
        if (json is! List) return const <ReferenceSchool>[];
        return json
            .whereType<Map<Object?, Object?>>()
            .map(ReferenceSchool.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<ApiResult<List<ReferenceStream>>> fetchStreams() async {
    return _apiClient.get<List<ReferenceStream>>(
      '/reference/streams',
      skipAuth: true,
      parser: (json) {
        if (json is! List) return const <ReferenceStream>[];
        return json
            .whereType<Map<Object?, Object?>>()
            .map(ReferenceStream.fromJson)
            .toList(growable: false);
      },
    );
  }

  @override
  Future<ApiResult<List<ReferenceAcademicYear>>> fetchAcademicYears() async {
    return _apiClient.get<List<ReferenceAcademicYear>>(
      '/reference/academic-years',
      skipAuth: true,
      parser: (json) {
        if (json is! List) return const <ReferenceAcademicYear>[];
        return json
            .whereType<Map<Object?, Object?>>()
            .map(ReferenceAcademicYear.fromJson)
            .toList(growable: false);
      },
    );
  }

  Future<List<T>?> _readCachedList<T>(
    String key,
    T Function(Object?) parser,
  ) async {
    final raw = await _preferences.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .whereType<Map<Object?, Object?>>()
          .map(parser)
          .toList(growable: false);
    } catch (_) {
      return null;
    }
  }
}

/// Fake implementation for `API_MODE=fake` and unit/widget tests.
class FakeReferenceRepository implements ReferenceRepository {
  @override
  Future<ApiResult<List<ReferenceSyllabus>>> fetchSyllabi() async {
    return const ApiSuccess([
      ReferenceSyllabus(
        id: 'fake-syllabus-kerala',
        code: 'KERALA_SCERT',
        nameEn: 'Kerala State Syllabus (SCERT)',
        nameMl: 'കേരള സ്റ്റേറ്റ് സിലബസ്',
        classes: [
          ReferenceClassLevel(
            id: 'fake-class-10',
            code: 'CLASS_10',
            grade: 10,
            nameEn: 'Class 10 (SSLC)',
            nameMl: 'ക്ലാസ് 10',
            isLaunched: true,
          ),
        ],
      ),
    ]);
  }

  @override
  Future<ApiResult<List<ReferenceClassLevel>>> fetchClasses() async {
    return const ApiSuccess([
      ReferenceClassLevel(
        id: 'fake-class-10',
        syllabusId: 'fake-syllabus-kerala',
        code: 'CLASS_10',
        grade: 10,
        nameEn: 'Class 10 (SSLC)',
        nameMl: 'ക്ലാസ് 10',
        isLaunched: true,
      ),
    ]);
  }

  @override
  Future<ApiResult<List<ReferenceDistrict>>> fetchDistricts() async {
    return ApiSuccess([
      for (var i = 0; i < keralaDistricts.length; i++)
        ReferenceDistrict(
          id: 'fake-dist-${i + 1}',
          code: keralaDistricts[i].substring(0, 3).toUpperCase(),
          nameEn: keralaDistricts[i],
          nameMl: keralaDistricts[i],
        ),
    ]);
  }

  @override
  Future<ApiResult<List<ReferenceSchool>>> fetchSchools(
    String districtId,
  ) async {
    return ApiSuccess([
      ReferenceSchool(
        id: 'fake-school-1',
        code: 'SCH001',
        name: 'Govt HSS Kochi',
        districtId: districtId,
      ),
    ]);
  }

  @override
  Future<ApiResult<List<ReferenceStream>>> fetchStreams() async {
    return const ApiSuccess([
      ReferenceStream(
        id: 'fake-stream-sci',
        code: 'SCIENCE',
        nameEn: 'Science',
        nameMl: 'സയൻസ്',
      ),
    ]);
  }

  @override
  Future<ApiResult<List<ReferenceAcademicYear>>> fetchAcademicYears() async {
    return const ApiSuccess([
      ReferenceAcademicYear(
        id: 'fake-ay-2026-27',
        code: '2026-27',
        startDate: '2026-06-01T00:00:00.000Z',
        endDate: '2027-03-31T00:00:00.000Z',
      ),
    ]);
  }
}

final referenceRepositoryProvider = Provider<ReferenceRepository>((ref) {
  final mode = ref.watch(apiModeProvider);
  if (mode.isRemote) {
    return RemoteReferenceRepository(
      ref.watch(apiClientProvider),
      ref.watch(preferencesProvider),
    );
  }
  return FakeReferenceRepository();
});
