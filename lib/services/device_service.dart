import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Encapsulates device identification logic for hub directory profiles.
///
/// - [deviceModel]: human-readable hardware model (all platforms)
/// - [deviceFingerprint]: SHA-256 hash of a platform-stable ID (Android/Linux/Windows only)
///
/// On iOS/macOS the keychain persists `library_uuid` across reinstalls,
/// so no fingerprint is needed.
class DeviceService {
  static const _channel = MethodChannel('com.bibliogenius.app/device');

  final _deviceInfo = DeviceInfoPlugin();

  /// Whether Google Play services are installed and usable (Android only;
  /// the platform side answers through [_channel]). False on any error.
  static Future<bool> isGooglePlayServicesAvailable() async {
    try {
      return await _channel.invokeMethod<bool>(
            'isGooglePlayServicesAvailable',
          ) ??
          false;
    } catch (e) {
      debugPrint('DeviceService.isGooglePlayServicesAvailable error: $e');
      return false;
    }
  }

  /// Returns a human-readable device model string.
  Future<String?> getDeviceModel() async {
    try {
      if (Platform.isAndroid) {
        final info = await _deviceInfo.androidInfo;
        return info.model; // e.g. "SM-A405FN"
      } else if (Platform.isIOS) {
        final info = await _deviceInfo.iosInfo;
        return info.utsname.machine; // e.g. "iPhone14,2"
      } else if (Platform.isMacOS) {
        final info = await _deviceInfo.macOsInfo;
        return info.model; // e.g. "MacBook Pro"
      } else if (Platform.isLinux) {
        return linuxDeviceName(); // e.g. "Ubuntu 22.04", "Linux" in a snap
      } else if (Platform.isWindows) {
        final info = await _deviceInfo.windowsInfo;
        return info.productName; // e.g. "Windows 11"
      }
    } catch (e) {
      debugPrint('DeviceService.getDeviceModel error: $e');
    }
    return null;
  }

  /// Human-readable name of a Linux machine, shared by the default library
  /// name and [getDeviceModel].
  ///
  /// Inside a snap (the `SNAP` variable is set), /etc/os-release is the one
  /// of the snap's base, so its pretty name would read "Ubuntu Core 22" on
  /// every machine. The host's os-release is not readable without the broad
  /// system-observe plug, and the hostname often carries the user's first
  /// name, so a generic "Linux" is reported instead. Outside a snap
  /// (AppImage, dev build), the os-release pretty name is kept.
  ///
  /// [environment] and [loadPrettyName] are injectable for tests.
  static Future<String?> linuxDeviceName({
    Map<String, String>? environment,
    Future<String?> Function()? loadPrettyName,
  }) async {
    final env = environment ?? Platform.environment;
    if ((env['SNAP'] ?? '').isNotEmpty) return 'Linux';
    final load =
        loadPrettyName ??
        () async => (await DeviceInfoPlugin().linuxInfo).prettyName;
    return load();
  }

  /// Salt mixed into the fingerprint of non-release builds (`flutter run`,
  /// profile builds) so a development build never shares its hub
  /// `device_fingerprint` with the store build installed on the same machine.
  ///
  /// The platform IDs below identify the hardware (or the vendor on iOS), not
  /// the app, so two builds running side by side on one device used to report
  /// the same fingerprint. The hub deduplicates new registrations by that
  /// fingerprint and deletes the other profile (follows, cached catalog, relay
  /// mailbox), and each build then recreated itself on its next heartbeat:
  /// an endless ping-pong. Release builds keep the unsalted hash so profiles
  /// published by shipped versions are untouched.
  static const String _devFingerprintSalt = 'bibliogenius-dev';

  /// Returns a SHA-256 fingerprint for hub profile deduplication.
  ///
  /// - Android: `sha256(ANDROID_ID)` via MethodChannel (survives reinstall)
  /// - iOS: `sha256(identifierForVendor)` (stable per install, resets on reinstall)
  /// - macOS: `sha256(systemGUID)` (stable hardware ID)
  /// - Linux: `sha256(machineId)`
  /// - Windows: `sha256(deviceId)`
  ///
  /// Non-release builds hash the platform ID together with
  /// [_devFingerprintSalt], see [fingerprintFor].
  Future<String?> getDeviceFingerprint() async {
    try {
      if (Platform.isAndroid) {
        final androidId = await _channel.invokeMethod<String>('getAndroidId');
        if (androidId != null && androidId.isNotEmpty) {
          return fingerprintFor(androidId);
        }
      } else if (Platform.isIOS) {
        final info = await _deviceInfo.iosInfo;
        final vendorId = info.identifierForVendor;
        if (vendorId != null && vendorId.isNotEmpty) {
          return fingerprintFor(vendorId);
        }
      } else if (Platform.isMacOS) {
        final info = await _deviceInfo.macOsInfo;
        final guid = info.systemGUID;
        if (guid != null && guid.isNotEmpty) {
          return fingerprintFor(guid);
        }
      } else if (Platform.isLinux) {
        final info = await _deviceInfo.linuxInfo;
        if (info.machineId != null && info.machineId!.isNotEmpty) {
          return fingerprintFor(info.machineId!);
        }
      } else if (Platform.isWindows) {
        final info = await _deviceInfo.windowsInfo;
        return fingerprintFor(info.deviceId);
      }
    } catch (e) {
      debugPrint('DeviceService.getDeviceFingerprint error: $e');
    }
    return null;
  }

  /// Derives the hub fingerprint from a platform-stable [platformId].
  ///
  /// Release builds return `sha256(platformId)`, exactly what every shipped
  /// version reports. Non-release builds salt the input with
  /// [_devFingerprintSalt] so they get their own, still stable, fingerprint.
  /// [releaseBuild] defaults to [kReleaseMode] and exists for tests only.
  static String fingerprintFor(
    String platformId, {
    bool releaseBuild = kReleaseMode,
  }) {
    if (releaseBuild) return _sha256(platformId);
    return _sha256('$_devFingerprintSalt:$platformId');
  }

  /// Returns the client app version reported to the hub (e.g. "0.9.0+422").
  /// Capped at 32 chars to match the hub column width.
  Future<String?> getAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final v = info.buildNumber.isNotEmpty
          ? '${info.version}+${info.buildNumber}'
          : info.version;
      if (v.isEmpty) return null;
      return v.length > 32 ? v.substring(0, 32) : v;
    } catch (e) {
      debugPrint('DeviceService.getAppVersion error: $e');
      return null;
    }
  }

  static String _sha256(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }
}
