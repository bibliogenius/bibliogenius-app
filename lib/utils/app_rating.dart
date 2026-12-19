/// Pure rules of the "rate the app" link: whether this install came from a
/// store that takes ratings, which page to open, and when the one-time card
/// is due. Nothing here touches the device or the network.
library;

import 'app_update.dart';

/// The installer Android reports for an app installed from Google Play.
const kPlayStoreInstaller = 'com.android.vending';

/// The installer reported on iOS for an App Store install. TestFlight and
/// the simulator report other names.
const kAppStoreInstaller = 'com.apple';

/// How many books the library holds before the card is shown.
const kRatingCardMinBooks = 10;

/// How long the app has been installed before the card is shown.
const kRatingCardMinAge = Duration(days: 7);

/// The store page where this install can be rated, or null when the app
/// cannot tell that it came from a store: a rating link leads nowhere
/// useful for an APK installed by hand, a TestFlight build or a development
/// build.
///
/// [installerStore] is what the system reports on Android and iOS. On
/// macOS only the receipt the Mac App Store leaves in the bundle tells.
/// The addresses themselves stay in [appUpdatePageUri].
Uri? appRatingPageUri(
  String? platform, {
  String? installerStore,
  bool hasMacAppStoreReceipt = false,
}) {
  final fromStore = switch (platform) {
    'android' => installerStore == kPlayStoreInstaller,
    'ios' => installerStore == kAppStoreInstaller,
    'macos' => hasMacAppStoreReceipt,
    _ => false,
  };
  return fromStore ? appUpdatePageUri(platform!) : null;
}

/// The name of the store [appRatingPageUri] leads to on [platform]. A
/// product name: it is shown as is in every language.
String? appRatingStoreName(String? platform) {
  return switch (platform) {
    'android' => 'Google Play',
    'ios' || 'macos' => 'App Store',
    _ => null,
  };
}

/// Where the Mac App Store leaves its receipt, from the path of the running
/// executable (`<bundle>/Contents/MacOS/<name>`).
String macAppStoreReceiptPath(String resolvedExecutable) {
  final segments = resolvedExecutable.split('/');
  final contents = segments.take(segments.length - 2).join('/');
  return '$contents/_MASReceipt/receipt';
}

/// Whether the library has seen enough use for the one-time card: at least
/// [kRatingCardMinBooks] books, in an app installed for [kRatingCardMinAge].
/// The rule measures use only, never what the reader thinks of the app.
///
/// Without an install date the books alone decide.
bool appRatingCardDue({
  required int bookCount,
  required DateTime? installTime,
  required DateTime now,
}) {
  if (bookCount < kRatingCardMinBooks) return false;
  if (installTime == null) return true;
  return now.difference(installTime) >= kRatingCardMinAge;
}
