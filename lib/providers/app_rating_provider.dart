import 'dart:io' show File, Platform;

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../services/ffi_service.dart';
import '../utils/app_rating.dart';
import '../utils/support_mail.dart';
import 'update_check_provider.dart';

/// What the system knows of how the app was installed.
typedef InstallSource = ({String? installerStore, DateTime? installTime});

Future<InstallSource> _readInstallSource() async {
  final info = await PackageInfo.fromPlatform();
  return (installerStore: info.installerStore, installTime: info.installTime);
}

bool _hasMacAppStoreReceipt() {
  if (kIsWeb) return false;
  return File(macAppStoreReceiptPath(Platform.resolvedExecutable)).existsSync();
}

/// The "rate the app" link: the store page this install can be rated on, if
/// any, and whether the one-time card is due.
///
/// Everything is read from the device: the installer and the install date
/// from the system, the number of books from the local library. No request
/// goes out; the link only opens the store page when the user taps it.
class AppRatingProvider extends ChangeNotifier {
  AppRatingProvider({
    String? Function()? platform,
    Future<InstallSource> Function()? readInstallSource,
    bool Function()? hasMacAppStoreReceipt,
    Future<int> Function()? countBooks,
    UriLauncher? launcher,
    DateTime Function()? now,
  }) : _platform = (platform ?? defaultAppUpdatePlatform)(),
       _readSource = readInstallSource ?? _readInstallSource,
       _hasReceipt = hasMacAppStoreReceipt ?? _hasMacAppStoreReceipt,
       _countBooks = countBooks ?? (() => FfiService().countBooks()),
       _launcher = launcher ?? launchExternalUri,
       _now = now ?? DateTime.now;

  final String? _platform;
  final Future<InstallSource> Function() _readSource;
  final bool Function() _hasReceipt;
  final Future<int> Function() _countBooks;
  final UriLauncher _launcher;
  final DateTime Function() _now;

  Uri? _ratingPage;
  bool _cardDue = false;

  /// The store page to rate the app on. Null when the app did not come from
  /// a store that takes ratings, or before [load].
  Uri? get ratingPage => _ratingPage;

  /// The name of that store, null when there is no page.
  String? get storeName =>
      _ratingPage == null ? null : appRatingStoreName(_platform);

  /// Whether the one-time card is due: Google Play installs only, once the
  /// library has seen real use. Whether it was already closed is kept by
  /// the flash that shows it.
  bool get cardDue => _cardDue;

  /// Reads the install source, then, where the card exists, the size of the
  /// library. Leaves everything off when the system cannot be read.
  Future<void> load() async {
    final platform = _platform;
    try {
      // The receipt is the only signal on macOS; the installer name is the
      // only one on Android and iOS.
      final receipt = platform == 'macos' && _hasReceipt();
      final source = platform == 'android' || platform == 'ios'
          ? await _readSource()
          : null;
      _ratingPage = appRatingPageUri(
        platform,
        installerStore: source?.installerStore,
        hasMacAppStoreReceipt: receipt,
      );
      _cardDue =
          platform == 'android' &&
          _ratingPage != null &&
          appRatingCardDue(
            bookCount: await _countBooks(),
            installTime: source?.installTime,
            now: _now(),
          );
    } catch (e) {
      debugPrint('AppRatingProvider: install source unreadable: $e');
      _ratingPage = null;
      _cardDue = false;
    }
    notifyListeners();
  }

  /// Opens the store page in the store app or the browser. False when there
  /// is no page or nothing opened.
  Future<bool> openRatingPage() async {
    final page = _ratingPage;
    if (page == null) return false;
    return _launcher(page);
  }
}
