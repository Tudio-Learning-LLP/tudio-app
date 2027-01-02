import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tudio_app/app/config/app_config.dart';
import 'package:tudio_app/app/config/environment.dart';
import 'package:tudio_app/app/config/feature_flags.dart';
import 'package:tudio_app/core/network/api_result.dart';
import 'package:tudio_app/core/network/dio_client.dart';
import 'package:tudio_app/core/storage/preferences.dart';
import 'package:tudio_app/features/profile/data/mappers/onboarding_payload_mapper.dart';
import 'package:tudio_app/features/profile/data/repositories/remote_profile_repository.dart';
import 'package:tudio_app/features/profile/data/repositories/remote_reference_repository.dart';
import 'package:tudio_app/features/profile/domain/entities/reference_entities.dart';
import 'package:tudio_app/features/profile/presentation/controllers/personal_setup_controller.dart';

class _InMemoryPrefs implements PreferencesService {
  final Map<String, Object> _map = {};

  @override
  Future<bool?> getBool(String key) async => _map[key] as bool?;

  @override
  Future<String?> getString(String key) async => _map[key] as String?;

  @override
  Future<void> remove(String key) async => _map.remove(key);

  @override
  Future<void> setBool(String key, {required bool value}) async =>
      _map[key] = value;

  @override
  Future<void> setString(String key, String value) async => _map[key] = value;
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _handler(options);
}

ResponseBody _json(String raw, int status) => ResponseBody.fromString(
  raw,
  status,
  headers: const {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

AppConfig _stagingConfig() => AppConfig(
  environment: AppEnvironment.staging,
  apiBaseUrl: AppConfig.stagingBaseUrl,
  apiVersionPrefix: '/api/v1',
  featureFlags: FeatureFlags.february2027Defaults(),
  enableVerboseLogging: false,
  connectTimeout: AppConfig.defaultConnectTimeout,
  receiveTimeout: AppConfig.defaultReceiveTimeout,
  apiMode: ApiMode.remote,
);

void main() {
  group('OnboardingPayloadMapper', () {
    test('dateOfBirthFromAge handles regular dates, Feb 29, and age 18', () {
      expect(
        OnboardingPayloadMapper.dateOfBirthFromAge(15, DateTime(2026, 5, 14)),
        '2011-05-14',
      );
      // Leap day input into non-leap target year rolls to March 1 (DERIVED).
      expect(
        OnboardingPayloadMapper.dateOfBirthFromAge(15, DateTime(2024, 2, 29)),
        '2009-03-01',
      );
      // Leap day input into leap target year stays Feb 29.
      expect(
        OnboardingPayloadMapper.dateOfBirthFromAge(16, DateTime(2024, 2, 29)),
        '2008-02-29',
      );
      // Age-18 boundary.
      expect(
        OnboardingPayloadMapper.dateOfBirthFromAge(18, DateTime(2026, 12, 31)),
        '2008-12-31',
      );
    });

    test('unknown enums fall back safely', () {
      expect(
        OnboardingPayloadMapper.normalizeGender('UNKNOWN'),
        'PREFER_NOT_TO_SAY',
      );
      expect(
        OnboardingPayloadMapper.normalizeGender(null),
        'PREFER_NOT_TO_SAY',
      );
      expect(OnboardingPayloadMapper.normalizeLanguageCode('FR'), 'ML');
      expect(OnboardingPayloadMapper.normalizeLanguageCode('en'), 'EN');
    });

    test('buildPatchMeBody omits school fields and filters interests', () {
      final body = OnboardingPayloadMapper.buildPatchMeBody(
        fullName: ' Ananya ',
        classLevelId: 'class-uuid',
        age: 15,
        gender: PersonalGender.female,
        today: DateTime(2026, 5, 14),
        districtId: 'dist-uuid',
        preferredLanguage: 'ML',
        interests: ['Science', 'InvalidInterest', 'Space'],
      );
      expect(body['fullName'], 'Ananya');
      expect(body['dateOfBirth'], '2011-05-14');
      expect(body['gender'], 'FEMALE');
      expect(body['interests'], ['Science', 'Space']);
      expect(body.containsKey('schoolId'), isFalse);
      expect(body.containsKey('schoolNameFreeText'), isFalse);
    });
  });

  group('RemoteReferenceRepository', () {
    test('filters non-launched classes and caches reference data', () async {
      final prefs = _InMemoryPrefs();
      final syllabiRaw = File('test/fixtures/api/reference_syllabi.json')
          .readAsStringSync();
      final districtsRaw = File('test/fixtures/api/reference_districts.json')
          .readAsStringSync();

      final dio =
          Dio(BaseOptions(baseUrl: 'https://api-stg.tudiolearning.com/api/v1'))
            ..httpClientAdapter = _FakeAdapter((options) async {
              switch (options.path) {
                case '/reference/syllabi':
                  return _json(syllabiRaw, 200);
                case '/reference/classes':
                  return _json(
                    jsonEncode([
                      {
                        'id': 'c10',
                        'code': 'CLASS_10',
                        'grade': 10,
                        'nameEn': 'Class 10',
                        'nameMl': 'ക്ലാസ് 10',
                        'isLaunched': true,
                      },
                      {
                        'id': 'c11',
                        'code': 'CLASS_11',
                        'grade': 11,
                        'nameEn': 'Class 11',
                        'nameMl': 'ക്ലാസ് 11',
                        'isLaunched': false,
                      },
                    ]),
                    200,
                  );
                case '/reference/districts':
                  return _json(districtsRaw, 200);
                default:
                  return _json('[]', 200);
              }
            });

      final repo = RemoteReferenceRepository(
        DioApiClient(config: _stagingConfig(), dio: dio),
        prefs,
      );

      final classes = await repo.fetchClasses();
      expect(classes, isA<ApiSuccess<List<ReferenceClassLevel>>>());
      final list = (classes as ApiSuccess<List<ReferenceClassLevel>>).data;
      expect(list.map((c) => c.grade), [10]);

      final districts = await repo.fetchDistricts();
      expect(
        (districts as ApiSuccess<List<ReferenceDistrict>>).data.first.nameEn,
        'Ernakulam',
      );
      expect(
        await prefs.getString('cached_reference_districts_json'),
        isNotNull,
      );

      final syllabi = await repo.fetchSyllabi();
      expect(
        (syllabi as ApiSuccess<List<ReferenceSyllabus>>).data.first.code,
        'KERALA_SCERT',
      );
    });
  });

  group('RemoteProfileRepository & tolerant UNKNOWN parsers', () {
    test('parses verbatim me.json fixture', () async {
      final meRaw = File('test/fixtures/api/me.json').readAsStringSync();
      final dio =
          Dio(BaseOptions(baseUrl: 'https://api-stg.tudiolearning.com/api/v1'))
            ..httpClientAdapter = _FakeAdapter((options) async {
              expect(options.path, '/me');
              return _json(meRaw, 200);
            });

      final repo = RemoteProfileRepository(
        DioApiClient(config: _stagingConfig(), dio: dio),
      );

      final res = await repo.fetchMe();
      expect(res, isA<ApiSuccess<RemoteMePayload>>());
      final me = (res as ApiSuccess<RemoteMePayload>).data;
      expect(me.profile.name, 'Ananya Nair');
      expect(me.profile.classLevel, 10);
      expect(me.profile.gender, 'FEMALE');
      expect(me.onboardingCompleted, isTrue);
      expect(me.interests, ['Science', 'Space', 'Sports']);
    });

    test('ConsentRecord tolerates unknown keys without crashing', () {
      final record = RemoteConsentRecord.fromJson(const {
        'id': 'consent-1',
        'displayedScope': 'Terms v1',
        'unexpectedNested': {'a': 1},
      });
      expect(record.id, 'consent-1');
      expect(record.displayedScope, 'Terms v1');
      expect(record.raw.containsKey('unexpectedNested'), isTrue);
    });
  });
}
