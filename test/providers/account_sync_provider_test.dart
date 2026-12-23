import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bibliogenius/providers/account_sync_provider.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/src/rust/api/frb.dart' show FrbAccountLanPulledEvent;

// ---------------------------------------------------------------------------
// Fake FfiService: returns canned JSON strings, mirroring what the Rust
// account-sync FFI produces, so the provider's parsing and error routing can
// be tested without the native backend.
// ---------------------------------------------------------------------------

class _FakeFfiService extends FfiService {
  _FakeFfiService() : super.forTest();

  String statusJson = '{"signed_in":false,"email":"","account_id":"","device_id":""}';
  String? signupResult;
  Object? signupError;
  String enrollResult =
      '{"signed_in":true,"email":"a@b.co","account_id":"acc","device_id":"d1"}';
  String enrollSealedResult =
      '{"signed_in":true,"email":"a@b.co","account_id":"acc","device_id":"d2"}';
  String devicesJson = '{"devices":[]}';
  String checkJson =
      '{"score":4,"length":16,"acceptable":true,"warning":"","suggestions":[]}';
  String syncNowJson = '{"synced":true,"applied":0,"pushed":3}';
  int syncNowCalls = 0;
  Object? syncNowError;

  @override
  Future<String> accountStatus() async => statusJson;

  @override
  Future<String> accountCheckPassphrase(String passphrase) async => checkJson;

  @override
  Future<String> accountSignup({
    required String email,
    required String passphrase,
    required String deviceName,
  }) async {
    if (signupError != null) throw signupError!;
    return signupResult!;
  }

  @override
  Future<String> accountEnrollPassphrase({
    required String email,
    required String passphrase,
    required String deviceName,
  }) async => enrollResult;

  @override
  Future<String> accountEnrollFromSealed(String sealedQrPayload) async =>
      enrollSealedResult;

  @override
  Future<String> accountRefreshDevices() async => devicesJson;

  String removeDevicesJson = '{"devices":[]}';
  String? removedDeviceId;
  Object? removeError;

  bool? removeKeptItsData;

  @override
  Future<String> accountRemoveDevice(
    String deviceId, {
    bool keepItsData = true,
  }) async {
    removedDeviceId = deviceId;
    removeKeptItsData = keepItsData;
    if (removeError != null) throw removeError!;
    return removeDevicesJson;
  }

  @override
  Future<String> accountSyncNow() async {
    syncNowCalls++;
    if (syncNowError != null) throw syncNowError!;
    return syncNowJson;
  }

  String lanDevicesJson = '{"devices":[]}';
  Object? lanDevicesError;
  String lanSyncJson =
      '{"synced":true,"applied":0,"covers":0,"failed":0,"peer":{"pulled":true},"all_up_to_date":true}';
  Object? lanSyncError;
  final List<String> lanSyncedWith = [];

  @override
  Future<String> accountLanDevices() async {
    if (lanDevicesError != null) throw lanDevicesError!;
    return lanDevicesJson;
  }

  @override
  Future<String> accountLanSyncBoth(String peerDeviceId) async {
    lanSyncedWith.add(peerDeviceId);
    if (lanSyncError != null) throw lanSyncError!;
    return lanSyncJson;
  }

  final pulls = StreamController<FrbAccountLanPulledEvent>.broadcast();

  @override
  Stream<FrbAccountLanPulledEvent> accountLanPulls() => pulls.stream;

  @override
  Future<String> accountLogout() async => 'Signed out';

  final List<String> changedPassphrases = [];
  Object? changePassphraseError;

  @override
  Future<String> accountChangePassphrase(String newPassphrase) async {
    changedPassphrases.add(newPassphrase);
    if (changePassphraseError != null) throw changePassphraseError!;
    return '{"rotated":true}';
  }
}

void main() {
  late _FakeFfiService ffi;
  late AccountSyncProvider provider;

  setUp(() {
    ffi = _FakeFfiService();
    provider = AccountSyncProvider(ffi: ffi);
  });

  test('changePassphrase forwards the new passphrase and leaves status alone', () async {
    ffi.statusJson =
        '{"signed_in":true,"email":"me@lib.org","account_id":"acc-1","device_id":"dev-1"}';
    await provider.refreshStatus();

    await provider.changePassphrase('purple giraffe reading seven lanterns');

    expect(ffi.changedPassphrases, ['purple giraffe reading seven lanterns']);
    // Nothing changes locally on a rotation: same account, same device.
    expect(provider.signedIn, isTrue);
    expect(provider.status.accountId, 'acc-1');
    expect(provider.busy, isFalse);
    expect(provider.error, isNull);
  });

  test('changePassphrase routes the weak-passphrase backstop', () async {
    ffi.changePassphraseError = Exception('E_WEAK_PASSPHRASE: below the floor');

    await expectLater(
      provider.changePassphrase('weak'),
      throwsA(
        isA<AccountSignupException>().having(
          (e) => e.weakPassphrase,
          'weakPassphrase',
          isTrue,
        ),
      ),
    );
    expect(provider.busy, isFalse);
  });

  test('changePassphrase surfaces other failures as error and rethrows', () async {
    ffi.changePassphraseError = Exception('Hub error: 503');

    await expectLater(provider.changePassphrase('purple giraffe reading seven lanterns'), throwsException);
    expect(provider.error, contains('503'));
    expect(provider.busy, isFalse);
  });

  test('refreshStatus parses the signed-in metadata', () async {
    ffi.statusJson =
        '{"signed_in":true,"email":"me@lib.org","account_id":"acc-1","device_id":"dev-1"}';
    await provider.refreshStatus();

    expect(provider.signedIn, isTrue);
    expect(provider.status.email, 'me@lib.org');
    expect(provider.status.accountId, 'acc-1');
    expect(provider.status.deviceId, 'dev-1');
  });

  test('signup returns the one-time recovery phrase and sets status', () async {
    ffi.signupResult =
        '{"signed_in":true,"email":"me@lib.org","account_id":"acc-9",'
        '"device_id":"dev-9","recovery_phrase":"word1 word2 word3"}';

    final result = await provider.signup(
      email: 'me@lib.org',
      passphrase: 'a-strong-passphrase',
      deviceName: 'Mac',
    );

    expect(result.recoveryPhrase, 'word1 word2 word3');
    expect(result.status.accountId, 'acc-9');
    expect(provider.signedIn, isTrue);
  });

  test('signup surfaces the restart_required flag', () async {
    ffi.signupResult =
        '{"signed_in":true,"email":"me@lib.org","account_id":"acc-9",'
        '"device_id":"dev-9","recovery_phrase":"w1 w2","restart_required":true}';

    final result = await provider.signup(
      email: 'me@lib.org',
      passphrase: 'a-strong-passphrase',
      deviceName: 'Mac',
    );

    expect(result.restartRequired, isTrue);
  });

  test('joinWithPassphrase returns restart_required from the response',
      () async {
    ffi.enrollResult =
        '{"signed_in":true,"email":"a@b.co","account_id":"acc",'
        '"device_id":"d1","restart_required":true}';

    final restartRequired = await provider.joinWithPassphrase(
      email: 'a@b.co',
      passphrase: 'a-strong-passphrase',
      deviceName: 'Mac',
    );

    expect(restartRequired, isTrue);
    expect(provider.signedIn, isTrue);
  });

  test('joinWithPassphrase defaults restart_required to false when absent',
      () async {
    // enrollResult has no restart_required key (the default fixture).
    final restartRequired = await provider.joinWithPassphrase(
      email: 'a@b.co',
      passphrase: 'a-strong-passphrase',
      deviceName: 'Mac',
    );

    expect(restartRequired, isFalse);
  });

  test('enrollFromSealed returns restart_required from the response', () async {
    ffi.enrollSealedResult =
        '{"signed_in":true,"email":"a@b.co","account_id":"acc",'
        '"device_id":"d2","restart_required":true}';

    final restartRequired = await provider.enrollFromSealed('bg-sealed.payload');

    expect(restartRequired, isTrue);
    expect(provider.signedIn, isTrue);
  });

  test('signup routes E_ACCOUNT_EXISTS to a recoverable exception', () async {
    ffi.signupError = Exception('E_ACCOUNT_EXISTS: already registered');

    expect(
      () => provider.signup(
        email: 'taken@lib.org',
        passphrase: 'a-strong-passphrase',
        deviceName: 'Mac',
      ),
      throwsA(
        isA<AccountSignupException>()
            .having((e) => e.accountExists, 'accountExists', isTrue)
            .having((e) => e.weakPassphrase, 'weakPassphrase', isFalse),
      ),
    );
  });

  test('signup routes E_WEAK_PASSPHRASE to the weak-passphrase backstop',
      () async {
    ffi.signupError = Exception('E_WEAK_PASSPHRASE: too weak');

    expect(
      () => provider.signup(
        email: 'me@lib.org',
        passphrase: 'weak',
        deviceName: 'Mac',
      ),
      throwsA(
        isA<AccountSignupException>()
            .having((e) => e.weakPassphrase, 'weakPassphrase', isTrue)
            .having((e) => e.accountExists, 'accountExists', isFalse),
      ),
    );
  });

  test('refreshDevices parses the device list and the self flag', () async {
    ffi.devicesJson =
        '{"devices":[{"device_id":"d1","name":"Mac","is_self":true},'
        '{"device_id":"d2","name":"iPhone","is_self":false}]}';
    await provider.refreshDevices();

    expect(provider.devices.length, 2);
    expect(provider.devices.first.name, 'Mac');
    expect(provider.devices.first.isSelf, isTrue);
    expect(provider.devices[1].isSelf, isFalse);
  });

  test('removeDevice forwards the id and updates the list from the response',
      () async {
    ffi.devicesJson =
        '{"devices":[{"device_id":"d1","name":"Mac","is_self":true},'
        '{"device_id":"d2","name":"iPhone","is_self":false}]}';
    await provider.refreshDevices();
    expect(provider.devices.length, 2);

    // The FFI returns the shrunk list; the provider adopts it.
    ffi.removeDevicesJson =
        '{"devices":[{"device_id":"d1","name":"Mac","is_self":true}]}';
    await provider.removeDevice('d2');

    expect(ffi.removedDeviceId, 'd2');
    expect(provider.devices, hasLength(1));
    expect(provider.devices.single.deviceId, 'd1');
  });

  test('removeDevice rethrows and leaves the list unchanged on failure',
      () async {
    ffi.devicesJson =
        '{"devices":[{"device_id":"d1","name":"Mac","is_self":true},'
        '{"device_id":"d2","name":"iPhone","is_self":false}]}';
    await provider.refreshDevices();

    ffi.removeError = Exception('cannot remove the current device');
    await expectLater(provider.removeDevice('d1'), throwsA(isA<Exception>()));
    expect(provider.devices, hasLength(2));
  });

  test('checkPassphrase returns empty score for a blank input without FFI',
      () async {
    final s = await provider.checkPassphrase('');
    expect(s.score, 0);
    expect(s.acceptable, isFalse);
  });

  test('checkPassphrase parses the score and acceptability', () async {
    ffi.checkJson =
        '{"score":4,"length":18,"acceptable":true,"warning":"","suggestions":[]}';
    final s = await provider.checkPassphrase('a-strong-passphrase');
    expect(s.score, 4);
    expect(s.acceptable, isTrue);
  });

  test('syncNow returns the backend result and refreshes the device list',
      () async {
    ffi.syncNowJson = '{"synced":true,"applied":1,"pushed":2}';
    ffi.devicesJson =
        '{"devices":[{"device_id":"d1","name":"Mac","is_self":true}]}';

    final raw = await provider.syncNow();

    expect(raw, contains('"pushed":2'));
    // syncNow refreshes the registry-derived device list as part of the cycle.
    expect(provider.devices, hasLength(1));
    expect(provider.devices.first.name, 'Mac');
  });

  test('logout clears the session state', () async {
    ffi.statusJson =
        '{"signed_in":true,"email":"me@lib.org","account_id":"acc-1","device_id":"dev-1"}';
    await provider.refreshStatus();
    expect(provider.signedIn, isTrue);

    await provider.logout();
    expect(provider.signedIn, isFalse);
    expect(provider.devices, isEmpty);
  });

  test('autoSyncTick no-ops when signed out', () async {
    // Default status is signed-out.
    final ran = await provider.autoSyncTick();
    expect(ran, isFalse);
    expect(ffi.syncNowCalls, 0, reason: 'no sync attempted when signed out');
  });

  test('autoSyncTick runs a cycle when signed in, without touching busy/error',
      () async {
    ffi.statusJson =
        '{"signed_in":true,"email":"me@lib.org","account_id":"acc-1","device_id":"dev-1"}';
    await provider.refreshStatus();

    final ran = await provider.autoSyncTick();
    expect(ran, isTrue);
    expect(ffi.syncNowCalls, 1);
    // A background tick must stay invisible: no spinner, no surfaced error.
    expect(provider.busy, isFalse);
    expect(provider.error, isNull);
  });

  test('autoSyncTick swallows a network failure silently', () async {
    ffi.statusJson =
        '{"signed_in":true,"email":"me@lib.org","account_id":"acc-1","device_id":"dev-1"}';
    await provider.refreshStatus();
    ffi.syncNowError = Exception('hub unreachable');

    final ran = await provider.autoSyncTick();
    expect(ran, isFalse, reason: 'a failed cycle reports not-ran for backoff');
    expect(provider.error, isNull, reason: 'failure must not surface in the UI');
    expect(provider.busy, isFalse);
  });

  // ---------------------------------------------------------------------------
  // Skipped lanes (ADR-056). The engine skips a lane it cannot merge so one
  // unappliable entity cannot freeze the account's whole sync, which means the
  // cycle succeeds while this device stays behind. The count is the only thing
  // that says so, so it must reach the user on the manual path and the log on
  // the automatic one.
  // ---------------------------------------------------------------------------

  group('syncNowMessageKey', () {
    setUp(() async {
      ffi.statusJson =
          '{"signed_in":true,"email":"me@lib.org","account_id":"acc-1","device_id":"dev-1"}';
      await provider.refreshStatus();
    });

    test('a cycle that skipped lanes is reported as partial, never as done',
        () async {
      ffi.syncNowJson = '{"synced":true,"applied":12,"pushed":0,"failed":3}';

      expect(await provider.syncNowMessageKey(), 'account_sync_synced_partial');
    });

    test('skipped lanes outrank an otherwise idle cycle', () async {
      // The dangerous shape: nothing applied, nothing pushed, lanes dropped.
      // Read on `applied`/`pushed` alone this is "everything is up to date",
      // which is exactly the silent divergence ADR-056 exists to end.
      ffi.syncNowJson = '{"synced":true,"applied":0,"pushed":0,"failed":1}';

      expect(await provider.syncNowMessageKey(), 'account_sync_synced_partial');
    });

    test('a clean cycle that moved data reports done', () async {
      ffi.syncNowJson = '{"synced":true,"applied":2,"pushed":1,"failed":0}';

      expect(await provider.syncNowMessageKey(), 'account_sync_synced_done');
    });

    test('a clean cycle with nothing to do reports up to date', () async {
      // No `failed` key at all: the payload shape older builds produce.
      ffi.syncNowJson = '{"synced":true,"applied":0,"pushed":0}';

      expect(
        await provider.syncNowMessageKey(),
        'account_sync_synced_uptodate',
      );
    });

    test('a restart-gated cycle still wins over everything else', () async {
      ffi.syncNowJson = '{"synced":false,"reason":"restart_required"}';

      expect(
        await provider.syncNowMessageKey(),
        'account_sync_restart_required_body',
      );
    });
  });

  test('autoSyncTick logs the skipped lanes instead of dropping them', () async {
    ffi.statusJson =
        '{"signed_in":true,"email":"me@lib.org","account_id":"acc-1","device_id":"dev-1"}';
    await provider.refreshStatus();
    ffi.syncNowJson = '{"synced":true,"applied":5,"pushed":0,"failed":2}';

    final printed = <String>[];
    final original = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) printed.add(message);
    };
    final bool ran;
    try {
      ran = await provider.autoSyncTick();
    } finally {
      debugPrint = original;
    }

    expect(ran, isTrue);
    expect(
      printed.where((m) => m.contains('2 lane(s)')),
      hasLength(1),
      reason: 'an automatic cycle must not swallow the count: $printed',
    );
    // Still invisible in the UI, as an automatic tick must be.
    expect(provider.busy, isFalse);
    expect(provider.error, isNull);
  });

  test('failedLaneCount never turns an unreadable payload into a failure', () {
    // A build that cannot parse the payload must not claim lanes were dropped.
    for (final payload in ['', 'not json', '[]', '{}', '{"failed":null}']) {
      expect(
        AccountSyncProvider.failedLaneCount(payload),
        0,
        reason: 'payload: $payload',
      );
    }
    expect(AccountSyncProvider.failedLaneCount('{"failed":4}'), 4);
  });

  group('onLocalDataMayHaveChanged', () {
    late int calls;

    setUp(() {
      calls = 0;
      provider = AccountSyncProvider(
        ffi: ffi,
        onLocalDataMayHaveChanged: () => calls++,
      );
    });

    Future<void> signIn() async {
      ffi.statusJson =
          '{"signed_in":true,"email":"a@b.co","account_id":"acc","device_id":"d1"}';
      await provider.refreshStatus();
    }

    test('fires after a removal that synced first, failed or not', () async {
      await provider.removeDevice('d2');
      expect(ffi.removeKeptItsData, isTrue);
      expect(calls, 1);

      ffi.removeError = Exception('sync failed');
      await expectLater(provider.removeDevice('d2'), throwsA(isA<Exception>()));
      expect(calls, 2, reason: 'the cycle may have applied before failing');
    });

    test('a removal is over when the screens are told to reload', () async {
      bool? busyWhenTold;
      provider = AccountSyncProvider(
        ffi: ffi,
        onLocalDataMayHaveChanged: () => busyWhenTold = provider.busy,
      );
      await provider.removeDevice('d2');
      expect(busyWhenTold, isFalse);
    });

    test('a removal without the device\'s data runs no cycle', () async {
      await provider.removeDevice('d2', keepItsData: false);
      expect(ffi.removeKeptItsData, isFalse);
      expect(calls, 0);
    });

    test('fires when an automatic cycle brought other devices\' changes',
        () async {
      // A newly joined device: its first cycle brings the readers.
      await signIn();
      ffi.syncNowJson = '{"synced":true,"applied":5,"pushed":0}';

      await provider.autoSyncTick();

      expect(calls, 1);
    });

    test('fires on a manual cycle that applied changes', () async {
      ffi.syncNowJson = '{"synced":true,"applied":1,"pushed":0}';

      await provider.syncNow();

      expect(calls, 1);
    });

    test('stays quiet when nothing came in, even if this device pushed',
        () async {
      await signIn();
      ffi.syncNowJson = '{"synced":true,"applied":0,"pushed":3}';

      await provider.autoSyncTick();
      await provider.syncNow();

      expect(calls, 0);
    });

    test('fires when an automatic cycle failed: it may have applied first',
        () async {
      // The readers were pulled and committed, then the push dropped: the
      // count is lost and the next cycle has nothing new to apply.
      await signIn();
      ffi.syncNowError = Exception('push: connection reset');

      await provider.autoSyncTick();

      expect(calls, 1);
    });

    test('fires when a manual cycle failed, and still rethrows', () async {
      ffi.syncNowError = Exception('push: connection reset');

      await expectLater(provider.syncNow(), throwsException);

      expect(calls, 1);
    });

    test('stays quiet when signed out: no cycle ran', () async {
      ffi.syncNowJson = '{"synced":true,"applied":5,"pushed":0}';

      await provider.autoSyncTick();

      expect(calls, 0);
    });
  });

  group('devices on the local network', () {
    test('refreshLanDevices lists the devices seen, with their names', () async {
      ffi.lanDevicesJson =
          '{"devices":[{"device_id":"d2","name":"Kitchen tablet"}]}';

      await provider.refreshLanDevices();

      expect(provider.lanDevices, hasLength(1));
      expect(provider.lanDevices.single.deviceId, 'd2');
      expect(provider.lanDevices.single.name, 'Kitchen tablet');
    });

    test('a failed look leaves an empty list and no error on the screen', () async {
      ffi.lanDevicesJson = '{"devices":[{"device_id":"d2","name":"Tablet"}]}';
      await provider.refreshLanDevices();
      ffi.lanDevicesError = Exception('no session');

      await provider.refreshLanDevices();

      expect(provider.lanDevices, isEmpty);
      expect(provider.error, isNull);
    });

    test('signing out forgets the devices seen and the last exchanges', () async {
      ffi.lanDevicesJson = '{"devices":[{"device_id":"d2","name":"Tablet"}]}';
      await provider.refreshLanDevices();
      await provider.syncWithLanDevice('d2');

      await provider.logout();

      expect(provider.lanDevices, isEmpty);
      expect(provider.lastLanExchange('d2'), isNull);
    });

    test('syncWithLanDevice asks for the exchange both ways with the chosen device', () async {
      final key = await provider.syncWithLanDevice('d2');

      expect(ffi.lanSyncedWith, ['d2']);
      expect(key, 'account_lan_synced_all');
      expect(provider.busy, isFalse);
    });

    test('the last exchange is kept per device, with its time', () async {
      expect(provider.lastLanExchange('d2'), isNull);

      await provider.syncWithLanDevice('d2');

      expect(provider.lastLanExchange('d2'), isNotNull);
      expect(provider.lastLanExchange('d3'), isNull);
    });

    test('only this device is up to date when the other did not pull in turn', () async {
      for (final reason in ['busy', 'rate_limited', 'no_answer', 'peer_not_seen']) {
        ffi.lanSyncJson =
            '{"synced":true,"applied":2,"failed":0,"peer":{"pulled":false,"reason":"$reason"},"all_up_to_date":false}';
        expect(
          await provider.syncWithLanDevice('d2'),
          'account_lan_synced_here',
          reason: reason,
        );
      }
    });

    test('lanes that did not merge are never reported as up to date', () async {
      ffi.lanSyncJson =
          '{"synced":true,"applied":2,"failed":1,"peer":{"pulled":true},"all_up_to_date":false}';
      expect(
        await provider.syncWithLanDevice('d2'),
        'account_sync_synced_partial',
      );
    });

    test('a peer that pulled but could not merge lanes is not reported as failing to sync', () async {
      ffi.lanSyncJson =
          '{"synced":true,"applied":0,"failed":0,"peer":{"pulled":false,"reason":"lanes_failed"},"all_up_to_date":false}';
      expect(
        await provider.syncWithLanDevice('d2'),
        'account_sync_synced_partial',
      );
    });

    test('states the engine explains map to their own message', () async {
      final expected = {
        'restart_required': 'account_sync_restart_required_body',
        'peer_not_seen': 'account_lan_peer_not_seen',
        'peer_busy': 'account_lan_peer_busy',
        'signed_out': 'account_lan_signed_out',
        'data_engine_unavailable': 'account_sync_sync_failed',
      };
      for (final e in expected.entries) {
        ffi.lanSyncJson = '{"synced":false,"reason":"${e.key}"}';
        expect(await provider.syncWithLanDevice('d2'), e.value, reason: e.key);
      }
    });

    test('a failed call is a failure message, and a rejected exchange keeps no date', () async {
      ffi.lanSyncError = Exception('boom');
      expect(await provider.syncWithLanDevice('d2'), 'account_sync_sync_failed');
      expect(provider.lastLanExchange('d2'), isNull);
      expect(provider.busy, isFalse);

      ffi.lanSyncError = null;
      ffi.lanSyncJson = '{"synced":false,"reason":"peer_busy"}';
      await provider.syncWithLanDevice('d2');
      expect(provider.lastLanExchange('d2'), isNull);
    });

    test('changes written here call for a reload of the screens', () async {
      var reloads = 0;
      final p = AccountSyncProvider(
        ffi: ffi,
        onLocalDataMayHaveChanged: () => reloads++,
      );
      ffi.lanSyncJson =
          '{"synced":true,"applied":3,"failed":0,"peer":{"pulled":true},"all_up_to_date":true}';
      await p.syncWithLanDevice('d2');
      expect(reloads, 1);

      ffi.lanSyncJson =
          '{"synced":true,"applied":0,"failed":0,"peer":{"pulled":true},"all_up_to_date":true}';
      await p.syncWithLanDevice('d2');
      expect(reloads, 1);

      ffi.lanSyncError = Exception('boom');
      await p.syncWithLanDevice('d2');
      expect(reloads, 2, reason: 'a failed exchange may have applied before it failed');
    });
  });

  group('pulls another device asked this one to make', () {
    FrbAccountLanPulledEvent pulled(
      String device, {
      int applied = 0,
      int covers = 0,
      int failed = 0,
    }) => FrbAccountLanPulledEvent(
      peerDeviceId: device,
      applied: BigInt.from(applied),
      covers: BigInt.from(covers),
      failed: BigInt.from(failed),
    );

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('a pull that brought changes is shown, dated and reloads the screens', () async {
      var reloads = 0;
      final p = AccountSyncProvider(
        ffi: ffi,
        onLocalDataMayHaveChanged: () => reloads++,
      );
      ffi.devicesJson =
          '{"devices":[{"device_id":"d2","name":"Kitchen iPad","is_self":false}]}';
      await p.refreshDevices();
      final notices = <AccountLanPullNotice>[];
      p.lanPullNotices.listen(notices.add);
      p.listenToLanPulls();

      ffi.pulls.add(pulled('d2', applied: 12));
      await settle();

      expect(reloads, 1);
      expect(p.lastLanExchange('d2'), isNotNull);
      expect(notices.single.messageKey, 'account_lan_pulled_from');
      expect(notices.single.deviceName, 'Kitchen iPad');
    });

    test('a pull that changed nothing is dated but stays quiet', () async {
      var reloads = 0;
      final p = AccountSyncProvider(
        ffi: ffi,
        onLocalDataMayHaveChanged: () => reloads++,
      );
      final notices = <AccountLanPullNotice>[];
      p.lanPullNotices.listen(notices.add);
      p.listenToLanPulls();

      ffi.pulls.add(pulled('d2'));
      await settle();

      expect(p.lastLanExchange('d2'), isNotNull);
      expect(notices, isEmpty);
      expect(reloads, 0);
    });

    test('lanes that did not merge are reported as partial', () async {
      final p = AccountSyncProvider(ffi: ffi);
      final notices = <AccountLanPullNotice>[];
      p.lanPullNotices.listen(notices.add);
      p.listenToLanPulls();

      ffi.pulls.add(pulled('d2', applied: 3, failed: 1));
      await settle();

      expect(notices.single.messageKey, 'account_sync_synced_partial');
    });

    test('a device the list does not know is still reported, without a name', () async {
      final p = AccountSyncProvider(ffi: ffi);
      final notices = <AccountLanPullNotice>[];
      p.lanPullNotices.listen(notices.add);
      p.listenToLanPulls();

      ffi.pulls.add(pulled('unknown', covers: 2));
      await settle();

      expect(notices.single.messageKey, 'account_lan_pulled_other');
      expect(notices.single.deviceName, isNull);
    });

    test('listening twice does not report a pull twice, and disposing stops it', () async {
      final p = AccountSyncProvider(ffi: ffi);
      final notices = <AccountLanPullNotice>[];
      p.lanPullNotices.listen(notices.add);
      p.listenToLanPulls();
      p.listenToLanPulls();

      ffi.pulls.add(pulled('d2', applied: 1));
      await settle();
      expect(notices, hasLength(1));

      p.dispose();
      ffi.pulls.add(pulled('d2', applied: 1));
      await settle();
      expect(notices, hasLength(1));
    });
  });
}
