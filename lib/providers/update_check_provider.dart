import 'dart:convert';
import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_update.dart';

/// What the user answered when asked whether the app may look for updates.
enum UpdateCheckChoice {
  /// Never answered: nothing is fetched.
  unset,
  enabled,
  disabled,
}

/// The platform name the version file knows this device by, null where
/// there is nothing to update (the web build).
String? defaultAppUpdatePlatform() {
  if (kIsWeb) return null;
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
      return 'ios';
    case TargetPlatform.android:
      return 'android';
    case TargetPlatform.macOS:
      return 'macos';
    case TargetPlatform.windows:
      return 'windows';
    case TargetPlatform.linux:
      return 'linux';
    case TargetPlatform.fuchsia:
      return null;
  }
}

/// Downloads and decodes the public version file. A plain GET: no
/// parameter, no header of ours, no identifier. Reads at most [maxBytes],
/// and throws on any failure (the caller keeps what it knew).
Future<Object?> fetchAppUpdateManifest({
  Dio? dio,
  int maxBytes = 16 * 1024,
}) async {
  final ownsClient = dio == null;
  final client =
      dio ??
      Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );
  try {
    final response = await client.get<ResponseBody>(
      kAppUpdateManifestUrl,
      options: Options(responseType: ResponseType.stream),
    );
    final stream = response.data?.stream;
    if (stream == null) throw StateError('empty response');
    final bytes = <int>[];
    await for (final chunk in stream) {
      bytes.addAll(chunk);
      if (bytes.length > maxBytes) throw StateError('version file too large');
    }
    return jsonDecode(utf8.decode(bytes));
  } finally {
    if (ownsClient) client.close();
  }
}

/// The update notice: whether the user allowed the check, what the last
/// check found, and whether the banner is to be shown.
///
/// The check is opt-in and per device. While the choice is unset or
/// disabled, no request goes out. Once enabled, the public version file is
/// read at most once a day, at launch or when the app comes back to the
/// front. The app is never blocked, whatever the file says.
class UpdateCheckProvider extends ChangeNotifier {
  UpdateCheckProvider({
    Future<Object?> Function()? fetchManifest,
    Future<String> Function()? readCurrentVersion,
    String? Function()? platform,
    Map<String, String>? environment,
    DateTime Function()? now,
  }) : _environment = environment ?? (kIsWeb ? const {} : Platform.environment),
       _fetchManifest = fetchManifest ?? fetchAppUpdateManifest,
       _readCurrentVersion =
           readCurrentVersion ??
           (() async => (await PackageInfo.fromPlatform()).version),
       _platform = (platform ?? defaultAppUpdatePlatform)(),
       _now = now ?? DateTime.now;

  static const choicePrefKey = 'update_check_choice';
  static const lastCheckedPrefKey = 'update_check_last_at';
  static const latestPrefKey = 'update_check_latest';
  static const minSupportedPrefKey = 'update_check_min_supported';
  static const dismissedVersionPrefKey = 'update_check_dismissed_version';

  /// How often the version file is read.
  static const checkInterval = Duration(hours: 24);

  /// How long to wait after a failed attempt (offline, site down).
  static const retryInterval = Duration(hours: 1);

  static const _enabled = 'enabled';
  static const _disabled = 'disabled';

  final Future<Object?> Function() _fetchManifest;
  final Future<String> Function() _readCurrentVersion;
  final String? _platform;

  /// The process environment, which tells a Linux snap from an AppImage.
  final Map<String, String> _environment;
  final DateTime Function() _now;

  bool _loaded = false;
  UpdateCheckChoice _choice = UpdateCheckChoice.unset;
  String? _currentVersion;
  String? _latest;
  String? _minSupported;
  String? _dismissedVersion;
  DateTime? _lastChecked;
  DateTime? _lastAttempt;
  bool _checking = false;

  UpdateCheckChoice get choice => _choice;
  bool get isEnabled => _choice == UpdateCheckChoice.enabled;

  /// The latest published version the last check found, if any.
  String? get latestVersion => _latest;

  /// Whether the question is still to be asked on this device.
  bool get shouldAsk =>
      _loaded && _platform != null && _choice == UpdateCheckChoice.unset;

  AppUpdateStatus get status {
    final current = _currentVersion;
    if (!isEnabled || current == null) return AppUpdateStatus.upToDate;
    return appUpdateStatus(
      current: current,
      latest: _latest,
      minSupported: _minSupported,
    );
  }

  /// Whether the banner is to be shown. An available update the user
  /// closed stays closed until a newer version is published; an
  /// unsupported version is said again at each launch.
  bool get noticeVisible {
    switch (status) {
      case AppUpdateStatus.upToDate:
        return false;
      case AppUpdateStatus.unsupported:
        return true;
      case AppUpdateStatus.updateAvailable:
        return _dismissedVersion != _latest;
    }
  }

  /// The page where the update is found, for this platform.
  Uri get updatePage =>
      appUpdatePageUri(_platform ?? '', environment: _environment);

  /// Reads what this device already knows. No request goes out.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    switch (prefs.getString(choicePrefKey)) {
      case _enabled:
        _choice = UpdateCheckChoice.enabled;
      case _disabled:
        _choice = UpdateCheckChoice.disabled;
      default:
        _choice = UpdateCheckChoice.unset;
    }
    _latest = prefs.getString(latestPrefKey);
    _minSupported = prefs.getString(minSupportedPrefKey);
    _dismissedVersion = prefs.getString(dismissedVersionPrefKey);
    final lastMs = prefs.getInt(lastCheckedPrefKey);
    _lastChecked = lastMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(lastMs);
    try {
      _currentVersion = await _readCurrentVersion();
    } catch (e) {
      debugPrint('UpdateCheckProvider: version unreadable: $e');
    }
    _loaded = true;
    notifyListeners();
  }

  /// Records the answer to the question, or the settings switch. Turning
  /// the check off forgets what it had found; turning it on checks now.
  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    _choice = enabled ? UpdateCheckChoice.enabled : UpdateCheckChoice.disabled;
    await prefs.setString(choicePrefKey, enabled ? _enabled : _disabled);
    if (!enabled) {
      _latest = null;
      _minSupported = null;
      _lastChecked = null;
      _lastAttempt = null;
      await prefs.remove(latestPrefKey);
      await prefs.remove(minSupportedPrefKey);
      await prefs.remove(lastCheckedPrefKey);
    }
    notifyListeners();
    if (enabled) await checkIfDue();
  }

  /// Reads the version file when the user allowed it and the last read is
  /// older than [checkInterval]. Silent on failure: what was known stays.
  Future<void> checkIfDue() async {
    final platform = _platform;
    if (!_loaded || !isEnabled || platform == null || _checking) return;
    final now = _now();
    // A date in the future (the clock was set back) counts as due, or the
    // checks would stop until the clock catches up.
    bool within(DateTime? since, Duration interval) {
      if (since == null) return false;
      final elapsed = now.difference(since);
      return !elapsed.isNegative && elapsed < interval;
    }

    if (within(_lastChecked, checkInterval)) return;
    if (within(_lastAttempt, retryInterval)) return;
    _checking = true;
    _lastAttempt = now;
    try {
      final manifest = AppUpdateManifest.forPlatform(
        await _fetchManifest(),
        platform,
      );
      // The switch may have been turned off while the request was out.
      if (manifest == null || !isEnabled) return;
      await _remember(manifest, now);
    } catch (e) {
      debugPrint('UpdateCheckProvider: check failed: $e');
    } finally {
      _checking = false;
    }
  }

  /// Reads the version file once because the user asked for it, whatever
  /// the automatic check is set to: the tap is the permission for this one
  /// request. Null when nothing could be told (offline, unusable file).
  ///
  /// With the automatic check on, what is found also refreshes the banner.
  /// With it off, nothing is kept: the answer is only returned.
  Future<({AppUpdateStatus status, String latest})?> checkNow() async {
    final platform = _platform;
    final current = _currentVersion;
    if (!_loaded || platform == null || current == null || _checking) {
      return null;
    }
    _checking = true;
    try {
      final manifest = AppUpdateManifest.forPlatform(
        await _fetchManifest(),
        platform,
      );
      if (manifest == null) return null;
      if (isEnabled) await _remember(manifest, _now());
      return (
        status: appUpdateStatus(
          current: current,
          latest: manifest.latest,
          minSupported: manifest.minSupported,
        ),
        latest: manifest.latest,
      );
    } catch (e) {
      debugPrint('UpdateCheckProvider: check failed: $e');
      return null;
    } finally {
      _checking = false;
    }
  }

  Future<void> _remember(AppUpdateManifest manifest, DateTime now) async {
    _latest = manifest.latest;
    _minSupported = manifest.minSupported;
    _lastChecked = now;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(latestPrefKey, manifest.latest);
    final min = manifest.minSupported;
    if (min == null) {
      await prefs.remove(minSupportedPrefKey);
    } else {
      await prefs.setString(minSupportedPrefKey, min);
    }
    await prefs.setInt(lastCheckedPrefKey, now.millisecondsSinceEpoch);
    notifyListeners();
  }

  /// The user closed the banner: the version it announced is not announced
  /// again.
  Future<void> dismissNotice() async {
    final latest = _latest;
    if (latest == null) return;
    _dismissedVersion = latest;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(dismissedVersionPrefKey, latest);
  }
}
