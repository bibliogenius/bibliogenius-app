import 'package:bibliogenius/utils/app_update.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('compareAppVersions', () {
    test('compares each number, not the text', () {
      expect(compareAppVersions('1.10.0', '1.9.3'), greaterThan(0));
      expect(compareAppVersions('1.5.1', '1.5.1'), 0);
      expect(compareAppVersions('1.4.9', '1.5.0'), lessThan(0));
    });

    test('a missing number counts as zero', () {
      expect(compareAppVersions('1.5', '1.5.0'), 0);
      expect(compareAppVersions('2', '1.9.9'), greaterThan(0));
    });

    test('the build number and a pre-release suffix are left out', () {
      expect(compareAppVersions('1.5.1+508', '1.5.1'), 0);
      expect(compareAppVersions('1.5.1-beta.2', '1.5.1'), 0);
    });

    test('an unreadable version compares as null', () {
      expect(compareAppVersions('dev', '1.5.1'), isNull);
      expect(compareAppVersions('1.5.1', ''), isNull);
      expect(compareAppVersions('1..2', '1.5.1'), isNull);
    });
  });

  group('AppUpdateManifest.forPlatform', () {
    const body = {
      'latest': '1.5.1',
      'min_supported': '1.3.0',
      'platforms': {
        'windows': {'latest': '1.5.0'},
        'linux': {'min_supported': '1.2.0'},
      },
    };

    test('a platform without an entry gets the shared values', () {
      final manifest = AppUpdateManifest.forPlatform(body, 'ios');
      expect(manifest?.latest, '1.5.1');
      expect(manifest?.minSupported, '1.3.0');
    });

    test('a platform entry replaces only what it names', () {
      final windows = AppUpdateManifest.forPlatform(body, 'windows');
      expect(windows?.latest, '1.5.0');
      expect(windows?.minSupported, '1.3.0');
      final linux = AppUpdateManifest.forPlatform(body, 'linux');
      expect(linux?.latest, '1.5.1');
      expect(linux?.minSupported, '1.2.0');
    });

    test('min_supported is optional', () {
      final manifest = AppUpdateManifest.forPlatform({
        'latest': '1.5.1',
      }, 'ios');
      expect(manifest?.latest, '1.5.1');
      expect(manifest?.minSupported, isNull);
    });

    test('anything that is not a plain version is refused', () {
      expect(AppUpdateManifest.forPlatform({'latest': 'soon'}, 'ios'), isNull);
      expect(AppUpdateManifest.forPlatform({'latest': 15}, 'ios'), isNull);
      expect(AppUpdateManifest.forPlatform('1.5.1', 'ios'), isNull);
      expect(AppUpdateManifest.forPlatform(null, 'ios'), isNull);
      expect(
        AppUpdateManifest.forPlatform({
          'latest': '1.5.1',
          'min_supported': '<script>',
        }, 'ios')?.minSupported,
        isNull,
      );
    });
  });

  group('appUpdateStatus', () {
    test('up to date when the installed version is the latest or newer', () {
      expect(
        appUpdateStatus(current: '1.5.1', latest: '1.5.1'),
        AppUpdateStatus.upToDate,
      );
      // A store can serve a build before the site announces it.
      expect(
        appUpdateStatus(current: '1.6.0', latest: '1.5.1'),
        AppUpdateStatus.upToDate,
      );
    });

    test('an older version has an update available', () {
      expect(
        appUpdateStatus(
          current: '1.5.0',
          latest: '1.5.1',
          minSupported: '1.3.0',
        ),
        AppUpdateStatus.updateAvailable,
      );
    });

    test('a version under the minimum is unsupported', () {
      expect(
        appUpdateStatus(
          current: '1.2.9',
          latest: '1.5.1',
          minSupported: '1.3.0',
        ),
        AppUpdateStatus.unsupported,
      );
    });

    test('the minimum never flags a version that is the latest', () {
      expect(
        appUpdateStatus(
          current: '1.5.1',
          latest: '1.5.1',
          minSupported: '1.6.0',
        ),
        AppUpdateStatus.upToDate,
      );
    });

    test('nothing is claimed about a version that cannot be read', () {
      expect(
        appUpdateStatus(current: 'dev', latest: '1.5.1'),
        AppUpdateStatus.upToDate,
      );
      expect(
        appUpdateStatus(current: '1.5.0', latest: null),
        AppUpdateStatus.upToDate,
      );
    });
  });

  group('appUpdatePageUri', () {
    test('each store platform opens its own listing', () {
      expect(appUpdatePageUri('ios').host, 'apps.apple.com');
      expect(appUpdatePageUri('macos').host, 'apps.apple.com');
      expect(appUpdatePageUri('android').host, 'play.google.com');
    });

    test('windows opens the Microsoft Store listing', () {
      expect(
        appUpdatePageUri('windows').toString(),
        'https://apps.microsoft.com/detail/9nfz8glkd3hh',
      );
    });

    test('a snap opens its Snap Store page', () {
      expect(
        appUpdatePageUri(
          'linux',
          environment: const {'SNAP': '/snap/bibliogenius/42'},
        ).toString(),
        'https://snapcraft.io/bibliogenius',
      );
    });

    test('an AppImage downloads the new AppImage', () {
      expect(
        appUpdatePageUri(
          'linux',
          environment: const {'APPIMAGE': '/home/me/BiblioGenius.AppImage'},
        ).toString(),
        'https://bibliogenius.org/downloads/BiblioGenius-Linux-x64.AppImage',
      );
    });

    test('a snap wins over an AppImage variable left in the environment', () {
      expect(
        appUpdatePageUri(
          'linux',
          environment: const {'SNAP': '/snap/x', 'APPIMAGE': '/tmp/a'},
        ).host,
        'snapcraft.io',
      );
    });

    test('other installs open the site', () {
      expect(appUpdatePageUri('linux').host, 'bibliogenius.org');
      expect(
        appUpdatePageUri('linux', environment: const {'SNAP': ''}).path,
        '/',
      );
      expect(appUpdatePageUri('').host, 'bibliogenius.org');
    });
  });
}
