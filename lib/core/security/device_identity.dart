import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, immutable, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

import '../storage/secure_storage.dart';

/// App-scoped device identity (persisted random UUID v4 — never hardware IDs).
@immutable
class DeviceIdentityInfo {
  const DeviceIdentityInfo({
    required this.deviceIdentifier,
    required this.deviceName,
    required this.platform,
    required this.appVersion,
  });

  final String deviceIdentifier;
  final String deviceName;
  final String platform;
  final String appVersion;
}

class DeviceIdentityService {
  DeviceIdentityService(this._storage, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  static const String _deviceIdKey = 'tudio_device_identifier_uuid';

  final SecureStorageService _storage;
  final Uuid _uuid;
  DeviceIdentityInfo? _cached;

  Future<String> getOrCreateDeviceId() async {
    final existing = await _storage.read(_deviceIdKey);
    if (existing != null && existing.trim().length >= 4) {
      return existing.trim();
    }
    final generated = _uuid.v4();
    await _storage.write(_deviceIdKey, generated);
    return generated;
  }

  Future<DeviceIdentityInfo> readInfo() async {
    final cached = _cached;
    if (cached != null) return cached;

    final deviceId = await getOrCreateDeviceId();
    final platform = _resolvePlatform();
    var deviceName = platform == 'ios' ? 'iPhone' : 'Android Device';
    var appVersion = '1.0.0';

    if (!kIsWeb) {
      try {
        final plugin = DeviceInfoPlugin();
        if (defaultTargetPlatform == TargetPlatform.android) {
          final android = await plugin.androidInfo;
          final raw = '${android.brand} ${android.model}'.trim();
          if (raw.isNotEmpty) deviceName = raw;
        } else if (defaultTargetPlatform == TargetPlatform.iOS) {
          final ios = await plugin.iosInfo;
          final raw = ios.name.trim().isNotEmpty
              ? ios.name.trim()
              : ios.utsname.machine.trim();
          if (raw.isNotEmpty) deviceName = raw;
        }
      } catch (_) {
        // Keep safe default in tests or restricted environments.
      }
    }

    try {
      final pkg = await PackageInfo.fromPlatform();
      if (pkg.version.trim().isNotEmpty) appVersion = pkg.version.trim();
    } catch (_) {
      // Keep safe default in tests or restricted environments.
    }

    final info = DeviceIdentityInfo(
      deviceIdentifier: deviceId,
      deviceName: deviceName.length > 128
          ? deviceName.substring(0, 128)
          : deviceName,
      platform: platform,
      appVersion: appVersion.length > 32
          ? appVersion.substring(0, 32)
          : appVersion,
    );
    _cached = info;
    return info;
  }

  String _resolvePlatform() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      return 'ios';
    }
    return 'android';
  }
}

final deviceIdentityServiceProvider = Provider<DeviceIdentityService>((ref) {
  return DeviceIdentityService(ref.watch(secureStorageProvider));
});
