import 'package:bibliogenius/providers/update_check_provider.dart';
import 'package:bibliogenius/services/backup_prefs_whitelist.dart';
import 'package:bibliogenius/utils/app_update.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Harness {
  _Harness({
    this.current = '1.5.0',
    this.platform = 'ios',
    Object? manifest = const {'latest': '1.5.1', 'min_supported': '1.3.0'},
  }) : _manifest = manifest;

  final String current;
  final String? platform;
  Object? _manifest;
  bool failing = false;
  int fetches = 0;
  DateTime now = DateTime(2026, 12, 8, 9);

  set manifest(Object? value) => _manifest = value;

  late final UpdateCheckProvider provider = UpdateCheckProvider(
    fetchManifest: () async {
      fetches++;
      if (failing) throw StateError('offline');
      return _manifest;
    },
    readCurrentVersion: () async => current,
    platform: () => platform,
    now: () => now,
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nothing is fetched before the user answered', () async {
    final h = _Harness();
    await h.provider.load();
    await h.provider.checkIfDue();

    expect(h.provider.shouldAsk, isTrue);
    expect(h.fetches, 0);
    expect(h.provider.noticeVisible, isFalse);
  });

  test('a refusal is kept, fetches nothing and is not asked again', () async {
    final h = _Harness();
    await h.provider.load();
    await h.provider.setEnabled(false);
    await h.provider.checkIfDue();

    expect(h.fetches, 0);
    expect(h.provider.shouldAsk, isFalse);

    final again = _Harness();
    await again.provider.load();
    expect(again.provider.choice, UpdateCheckChoice.disabled);
    expect(again.provider.shouldAsk, isFalse);
  });

  test('accepting checks at once and shows the available update', () async {
    final h = _Harness();
    await h.provider.load();
    await h.provider.setEnabled(true);

    expect(h.fetches, 1);
    expect(h.provider.status, AppUpdateStatus.updateAvailable);
    expect(h.provider.latestVersion, '1.5.1');
    expect(h.provider.noticeVisible, isTrue);
  });

  test('the file is read at most once a day', () async {
    final h = _Harness();
    await h.provider.load();
    await h.provider.setEnabled(true);

    h.now = h.now.add(const Duration(hours: 23));
    await h.provider.checkIfDue();
    expect(h.fetches, 1);

    h.now = h.now.add(const Duration(hours: 2));
    await h.provider.checkIfDue();
    expect(h.fetches, 2);
  });

  test('the last result survives a restart without a new request', () async {
    final h = _Harness();
    await h.provider.load();
    await h.provider.setEnabled(true);

    final next = _Harness()..now = h.now.add(const Duration(hours: 1));
    await next.provider.load();
    await next.provider.checkIfDue();

    expect(next.fetches, 0);
    expect(next.provider.noticeVisible, isTrue);
  });

  test(
    'a failed check keeps what was known and waits before retrying',
    () async {
      final h = _Harness()..failing = true;
      await h.provider.load();
      await h.provider.setEnabled(true);
      expect(h.fetches, 1);
      expect(h.provider.noticeVisible, isFalse);

      await h.provider.checkIfDue();
      expect(h.fetches, 1);

      h
        ..failing = false
        ..now = h.now.add(const Duration(hours: 2));
      await h.provider.checkIfDue();
      expect(h.fetches, 2);
      expect(h.provider.noticeVisible, isTrue);
    },
  );

  test('an unusable file changes nothing', () async {
    final h = _Harness(manifest: const {'latest': 'soon'});
    await h.provider.load();
    await h.provider.setEnabled(true);

    expect(h.provider.latestVersion, isNull);
    expect(h.provider.noticeVisible, isFalse);
  });

  test('a closed notice stays closed until a newer version', () async {
    final h = _Harness();
    await h.provider.load();
    await h.provider.setEnabled(true);
    await h.provider.dismissNotice();
    expect(h.provider.noticeVisible, isFalse);

    final next = _Harness(manifest: const {'latest': '1.6.0'})
      ..now = h.now.add(const Duration(days: 2));
    await next.provider.load();
    expect(next.provider.noticeVisible, isFalse);
    await next.provider.checkIfDue();
    expect(next.provider.noticeVisible, isTrue);
  });

  test(
    'an unsupported version is said even after the notice was closed',
    () async {
      final h = _Harness(current: '1.2.0');
      await h.provider.load();
      await h.provider.setEnabled(true);
      expect(h.provider.status, AppUpdateStatus.unsupported);

      await h.provider.dismissNotice();
      expect(h.provider.noticeVisible, isTrue);
    },
  );

  test('turning the check off forgets what it found', () async {
    final h = _Harness();
    await h.provider.load();
    await h.provider.setEnabled(true);
    await h.provider.setEnabled(false);

    expect(h.provider.noticeVisible, isFalse);
    expect(h.provider.latestVersion, isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(UpdateCheckProvider.latestPrefKey), isNull);
    expect(prefs.getInt(UpdateCheckProvider.lastCheckedPrefKey), isNull);
  });

  test('a clock set back does not stop the checks', () async {
    final h = _Harness();
    await h.provider.load();
    await h.provider.setEnabled(true);
    expect(h.fetches, 1);

    // The last read is now dated in the future.
    h.now = h.now.subtract(const Duration(days: 3));
    await h.provider.checkIfDue();
    expect(h.fetches, 2);
  });

  test('an app reset forgets the choice and asks again', () async {
    final h = _Harness();
    await h.provider.load();
    await h.provider.setEnabled(true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await h.provider.load();

    expect(h.provider.choice, UpdateCheckChoice.unset);
    expect(h.provider.shouldAsk, isTrue);
    expect(h.provider.noticeVisible, isFalse);
    h.now = h.now.add(const Duration(days: 2));
    await h.provider.checkIfDue();
    expect(h.fetches, 1);
  });

  test(
    'a check asked by hand works with the switch off and keeps nothing',
    () async {
      final h = _Harness();
      await h.provider.load();
      await h.provider.setEnabled(false);

      final found = await h.provider.checkNow();

      expect(h.fetches, 1);
      expect(found?.status, AppUpdateStatus.updateAvailable);
      expect(found?.latest, '1.5.1');
      // The automatic check stays off: no banner, nothing remembered.
      expect(h.provider.latestVersion, isNull);
      expect(h.provider.noticeVisible, isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(UpdateCheckProvider.latestPrefKey), isNull);
      expect(prefs.getInt(UpdateCheckProvider.lastCheckedPrefKey), isNull);
      expect(h.provider.choice, UpdateCheckChoice.disabled);
    },
  );

  test(
    'a check asked by hand refreshes the notice when the switch is on',
    () async {
      final h = _Harness();
      await h.provider.load();
      await h.provider.setEnabled(true);
      await h.provider.dismissNotice();

      h.manifest = const {'latest': '1.6.0'};
      final found = await h.provider.checkNow();

      expect(found?.latest, '1.6.0');
      expect(h.provider.latestVersion, '1.6.0');
      expect(h.provider.noticeVisible, isTrue);
    },
  );

  test(
    'a check asked by hand that fails says so and changes nothing',
    () async {
      final h = _Harness();
      await h.provider.load();
      await h.provider.setEnabled(true);

      h.failing = true;
      expect(await h.provider.checkNow(), isNull);
      expect(h.provider.latestVersion, '1.5.1');

      h
        ..failing = false
        ..manifest = const {'latest': 'soon'};
      expect(await h.provider.checkNow(), isNull);
    },
  );

  test('a platform with nothing to update is never asked', () async {
    final h = _Harness(platform: null);
    await h.provider.load();
    expect(h.provider.shouldAsk, isFalse);
    await h.provider.setEnabled(true);
    expect(h.fetches, 0);
  });

  test('the update page follows how a Linux build was installed', () {
    UpdateCheckProvider forEnvironment(Map<String, String> environment) =>
        UpdateCheckProvider(
          fetchManifest: () async => null,
          readCurrentVersion: () async => '1.7.0',
          platform: () => 'linux',
          environment: environment,
        );

    expect(
      forEnvironment(const {'SNAP': '/snap/bibliogenius/42'}).updatePage.host,
      'snapcraft.io',
    );
    expect(
      forEnvironment(const {'APPIMAGE': '/tmp/a.AppImage'}).updatePage.path,
      '/downloads/BiblioGenius-Linux-x64.AppImage',
    );
    expect(forEnvironment(const {}).updatePage.path, '/');
  });

  test('the choice and its state stay on the device, out of the backup', () {
    for (final key in [
      UpdateCheckProvider.choicePrefKey,
      UpdateCheckProvider.lastCheckedPrefKey,
      UpdateCheckProvider.latestPrefKey,
      UpdateCheckProvider.minSupportedPrefKey,
      UpdateCheckProvider.dismissedVersionPrefKey,
    ]) {
      expect(kBackupPrefsBlacklist, contains(key), reason: key);
      expect(kBackupPrefsWhitelist, isNot(contains(key)), reason: key);
    }
  });
}
