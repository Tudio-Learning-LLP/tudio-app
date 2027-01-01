import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tudio_app/app/config/app_config.dart';
import 'package:tudio_app/app/config/environment.dart';
import 'package:tudio_app/core/config/app_bootstrap_config.dart';
import 'package:tudio_app/core/config/semver.dart';

void main() {
  group('AppConfig & ApiMode', () {
    test('defaults match Phase 1 decisions', () {
      final config = AppConfig.fromEnvironment();
      expect(config.apiBaseUrl, AppConfig.stagingBaseUrl);
      expect(config.connectTimeout, const Duration(seconds: 10));
      expect(config.receiveTimeout, const Duration(seconds: 30));
      expect(config.enableLoginTermsConsent, isFalse);
      expect(config.apiMode, ApiMode.fake);
    });

    test('ApiMode.fromString defaults fake in dev and remote in stg/prod', () {
      expect(
        ApiMode.fromString('', env: AppEnvironment.development),
        ApiMode.fake,
      );
      expect(
        ApiMode.fromString('', env: AppEnvironment.staging),
        ApiMode.remote,
      );
      expect(
        ApiMode.fromString('', env: AppEnvironment.production),
        ApiMode.remote,
      );
      expect(
        ApiMode.fromString('remote', env: AppEnvironment.development),
        ApiMode.remote,
      );
      expect(
        ApiMode.fromString('fake', env: AppEnvironment.staging),
        ApiMode.fake,
      );
    });
  });

  group('AppBootstrapConfig', () {
    test('parses verbatim staging app_config.json fixture', () {
      final raw = File('test/fixtures/api/app_config.json').readAsStringSync();
      final cfg = AppBootstrapConfig.fromJson(jsonDecode(raw));

      expect(cfg.environment, 'staging');
      expect(cfg.releaseId, '2026.12.31');
      expect(cfg.timezone, 'Asia/Kolkata');
      expect(cfg.minSupportedVersion, '1.0.0');
      expect(cfg.latestVersion, '1.0.0');
      expect(cfg.maintenanceMode, isFalse);
      expect(cfg.forceUpdate, isFalse);
      expect(cfg.policyVersion, 'v1');
      expect(cfg.featureFlags.gkEnabled, isTrue);
      expect(cfg.featureFlags.fcmEnabled, isFalse);
      expect(
        cfg.legal.privacyPolicyUrl,
        'https://admin-stg.tudiolearning.com/privacy',
      );
      expect(cfg.legal.termsUrl, 'https://admin-stg.tudiolearning.com/terms');
    });

    test('falls back safely when payload is empty or malformed', () {
      final cfg = AppBootstrapConfig.fromJson('not-a-map');
      expect(cfg.maintenanceMode, isFalse);
      expect(cfg.forceUpdate, isFalse);
      expect(cfg.minSupportedVersion, '1.0.0');
    });
  });

  group('semver helpers', () {
    test('compares major, minor, patch and ignores suffixes', () {
      expect(compareSemanticVersions('1.0.0', '1.0.0'), 0);
      expect(compareSemanticVersions('1.0.0', '1.0.1'), lessThan(0));
      expect(compareSemanticVersions('1.2.0', '1.1.9'), greaterThan(0));
      expect(compareSemanticVersions('2.0.0+15', '1.9.9'), greaterThan(0));
      expect(compareSemanticVersions('1.0.0-beta.1', '1.0.0'), 0);
      expect(isVersionBelow('0.9.9', '1.0.0'), isTrue);
      expect(isVersionBelow('1.0.0', '1.0.0'), isFalse);
      expect(isVersionBelow('1.1.0', '1.0.5'), isFalse);
    });
  });
}
