/// Pure rules of the update notice: reading the public version file,
/// comparing versions, and naming the page where the update is found.
/// Nothing here touches the network or the preferences.
library;

/// The public file that names the published versions. Static, the same for
/// everyone: the request carries no parameter and no identifier.
const kAppUpdateManifestUrl = 'https://bibliogenius.org/app-version.json';

/// What the installed version is, against the published ones.
enum AppUpdateStatus {
  /// The latest version, a newer one, or nothing could be told.
  upToDate,

  /// A newer version is published for this platform.
  updateAvailable,

  /// Older than the oldest version still supported (security fixes, or
  /// compatibility with the other devices and libraries).
  unsupported,
}

final _plainVersion = RegExp(r'^\d{1,5}(\.\d{1,5}){0,3}$');

/// The numbers of a version, without its build number (`+508`) or its
/// pre-release suffix (`-beta.2`). Null when it is not a dotted number.
List<int>? _versionNumbers(String version) {
  final core = version.split('+').first.split('-').first.trim();
  if (!_plainVersion.hasMatch(core)) return null;
  return core.split('.').map(int.parse).toList();
}

/// Negative when [a] is older than [b], zero when they are the same
/// version, positive when newer. Null when either cannot be read.
int? compareAppVersions(String a, String b) {
  final left = _versionNumbers(a);
  final right = _versionNumbers(b);
  if (left == null || right == null) return null;
  final length = left.length > right.length ? left.length : right.length;
  for (var i = 0; i < length; i++) {
    final l = i < left.length ? left[i] : 0;
    final r = i < right.length ? right[i] : 0;
    if (l != r) return l < r ? -1 : 1;
  }
  return 0;
}

/// The versions published for one platform.
class AppUpdateManifest {
  const AppUpdateManifest({required this.latest, this.minSupported});

  /// The version the stores (or the download page) serve today.
  final String latest;

  /// The oldest version still supported, when the file names one.
  final String? minSupported;

  /// Reads the decoded file for [platform] (`ios`, `macos`, `android`,
  /// `windows`, `linux`). The shared `latest` and `min_supported` apply
  /// unless `platforms.<platform>` replaces them: the stores do not serve
  /// the same version at the same time.
  ///
  /// The file comes from the network: a value that is not a plain dotted
  /// version is dropped, and a file without a usable `latest` gives null.
  static AppUpdateManifest? forPlatform(Object? body, String platform) {
    if (body is! Map) return null;
    final platforms = body['platforms'];
    final own = platforms is Map ? platforms[platform] : null;
    String? read(String key) {
      final value = (own is Map ? own[key] : null) ?? body[key];
      if (value is! String || !_plainVersion.hasMatch(value)) return null;
      return value;
    }

    final latest = read('latest');
    if (latest == null) return null;
    return AppUpdateManifest(
      latest: latest,
      minSupported: read('min_supported'),
    );
  }
}

/// The status of [current] against the published versions. A version that
/// cannot be compared is never reported as outdated.
AppUpdateStatus appUpdateStatus({
  required String current,
  required String? latest,
  String? minSupported,
}) {
  if (latest == null) return AppUpdateStatus.upToDate;
  final againstLatest = compareAppVersions(current, latest);
  if (againstLatest == null || againstLatest >= 0) {
    return AppUpdateStatus.upToDate;
  }
  if (minSupported != null) {
    final againstMin = compareAppVersions(current, minSupported);
    if (againstMin != null && againstMin < 0) {
      return AppUpdateStatus.unsupported;
    }
  }
  return AppUpdateStatus.updateAvailable;
}

/// Where the update is found. Fixed in the app on purpose: the address a
/// button opens never comes from the downloaded file.
///
/// On Linux, [environment] (the process environment) tells the install
/// apart: snapd sets `SNAP` inside a snap, the AppImage runtime sets
/// `APPIMAGE`. Any other install opens the site.
Uri appUpdatePageUri(
  String platform, {
  Map<String, String> environment = const {},
}) {
  switch (platform) {
    case 'ios':
    case 'macos':
      return Uri.parse('https://apps.apple.com/app/bibliogenius/id6757465461');
    case 'android':
      return Uri.parse(
        'https://play.google.com/store/apps/details?id=com.bibliogenius.app',
      );
    case 'windows':
      return Uri.parse('https://apps.microsoft.com/detail/9nfz8glkd3hh');
    case 'linux':
      if ((environment['SNAP'] ?? '').isNotEmpty) {
        return Uri.parse('https://snapcraft.io/bibliogenius');
      }
      if ((environment['APPIMAGE'] ?? '').isNotEmpty) {
        return Uri.parse(
          'https://bibliogenius.org/downloads/BiblioGenius-Linux-x64.AppImage',
        );
      }
      return Uri.parse('https://bibliogenius.org/');
    default:
      return Uri.parse('https://bibliogenius.org/');
  }
}
