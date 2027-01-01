import 'package:flutter/foundation.dart';

/// Server-driven remote feature flags from `GET /api/v1/app/config`.
@immutable
class RemoteFeatureFlags {
  const RemoteFeatureFlags({
    this.gkEnabled = true,
    this.feedbackEnabled = true,
    this.sharingEnabled = true,
    this.billingEnabled = false,
    this.fcmEnabled = false,
    this.offlineProtectedIssuanceEnabled = false,
  });

  factory RemoteFeatureFlags.fromJson(Object? json) {
    final map = json is Map ? json : const <Object?, Object?>{};
    return RemoteFeatureFlags(
      gkEnabled: _readBool(map['gkEnabled'], fallback: true),
      feedbackEnabled: _readBool(map['feedbackEnabled'], fallback: true),
      sharingEnabled: _readBool(map['sharingEnabled'], fallback: true),
      billingEnabled: _readBool(map['billingEnabled'], fallback: false),
      fcmEnabled: _readBool(map['fcmEnabled'], fallback: false),
      offlineProtectedIssuanceEnabled: _readBool(
        map['offlineProtectedIssuanceEnabled'],
        fallback: false,
      ),
    );
  }

  final bool gkEnabled;
  final bool feedbackEnabled;
  final bool sharingEnabled;
  final bool billingEnabled;
  final bool fcmEnabled;
  final bool offlineProtectedIssuanceEnabled;

  Map<String, Object?> toJson() => {
    'gkEnabled': gkEnabled,
    'feedbackEnabled': feedbackEnabled,
    'sharingEnabled': sharingEnabled,
    'billingEnabled': billingEnabled,
    'fcmEnabled': fcmEnabled,
    'offlineProtectedIssuanceEnabled': offlineProtectedIssuanceEnabled,
  };
}

/// Legal links from `GET /api/v1/app/config`.
@immutable
class AppLegalLinks {
  const AppLegalLinks({
    this.privacyPolicyUrl = '',
    this.termsUrl = '',
    this.supportUrl = '',
    this.accountDeletionUrl = '',
    this.supportEmail = '',
  });

  factory AppLegalLinks.fromJson(Object? json) {
    final map = json is Map ? json : const <Object?, Object?>{};
    return AppLegalLinks(
      privacyPolicyUrl: _readString(map['privacyPolicyUrl']),
      termsUrl: _readString(map['termsUrl']),
      supportUrl: _readString(map['supportUrl']),
      accountDeletionUrl: _readString(map['accountDeletionUrl']),
      supportEmail: _readString(map['supportEmail']),
    );
  }

  final String privacyPolicyUrl;
  final String termsUrl;
  final String supportUrl;
  final String accountDeletionUrl;
  final String supportEmail;

  Map<String, Object?> toJson() => {
    'privacyPolicyUrl': privacyPolicyUrl,
    'termsUrl': termsUrl,
    'supportUrl': supportUrl,
    'accountDeletionUrl': accountDeletionUrl,
    'supportEmail': supportEmail,
  };
}

/// Bootstrap config payload returned by `GET /api/v1/app/config`.
@immutable
class AppBootstrapConfig {
  const AppBootstrapConfig({
    this.environment = 'staging',
    this.releaseId = '',
    this.timezone = 'Asia/Kolkata',
    this.minSupportedVersion = '1.0.0',
    this.latestVersion = '1.0.0',
    this.maintenanceMode = false,
    this.forceUpdate = false,
    this.policyVersion = 'v1',
    this.featureFlags = const RemoteFeatureFlags(),
    this.legal = const AppLegalLinks(),
  });

  factory AppBootstrapConfig.fromJson(Object? json) {
    final map = json is Map ? json : const <Object?, Object?>{};
    return AppBootstrapConfig(
      environment: _readString(map['environment'], fallback: 'staging'),
      releaseId: _readString(map['releaseId']),
      timezone: _readString(map['timezone'], fallback: 'Asia/Kolkata'),
      minSupportedVersion: _readString(
        map['minSupportedVersion'],
        fallback: '1.0.0',
      ),
      latestVersion: _readString(map['latestVersion'], fallback: '1.0.0'),
      maintenanceMode: _readBool(map['maintenanceMode'], fallback: false),
      forceUpdate: _readBool(map['forceUpdate'], fallback: false),
      policyVersion: _readString(map['policyVersion'], fallback: 'v1'),
      featureFlags: RemoteFeatureFlags.fromJson(map['featureFlags']),
      legal: AppLegalLinks.fromJson(map['legal']),
    );
  }

  final String environment;
  final String releaseId;
  final String timezone;
  final String minSupportedVersion;
  final String latestVersion;
  final bool maintenanceMode;
  final bool forceUpdate;
  final String policyVersion;
  final RemoteFeatureFlags featureFlags;
  final AppLegalLinks legal;

  Map<String, Object?> toJson() => {
    'environment': environment,
    'releaseId': releaseId,
    'timezone': timezone,
    'minSupportedVersion': minSupportedVersion,
    'latestVersion': latestVersion,
    'maintenanceMode': maintenanceMode,
    'forceUpdate': forceUpdate,
    'policyVersion': policyVersion,
    'featureFlags': featureFlags.toJson(),
    'legal': legal.toJson(),
  };
}

String _readString(Object? value, {String fallback = ''}) =>
    value is String ? value : fallback;

bool _readBool(Object? value, {required bool fallback}) =>
    value is bool ? value : fallback;
