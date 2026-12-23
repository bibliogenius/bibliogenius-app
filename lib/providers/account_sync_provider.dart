import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../services/ffi_service.dart';

/// Signed-in status of the multi-device account on THIS device. Plaintext
/// metadata only (the trousseau is never exposed to Dart).
@immutable
class AccountStatus {
  final bool signedIn;
  final String email;
  final String accountId;
  final String deviceId;

  const AccountStatus({
    required this.signedIn,
    required this.email,
    required this.accountId,
    required this.deviceId,
  });

  const AccountStatus.signedOut()
    : signedIn = false,
      email = '',
      accountId = '',
      deviceId = '';

  factory AccountStatus.fromJson(Map<String, dynamic> j) => AccountStatus(
    signedIn: j['signed_in'] == true,
    email: (j['email'] as String?) ?? '',
    accountId: (j['account_id'] as String?) ?? '',
    deviceId: (j['device_id'] as String?) ?? '',
  );
}

/// Result of the local passphrase strength check (zxcvbn). `acceptable` is the
/// hard gate the signup button enforces (zxcvbn 4/4 AND length >= 12).
@immutable
class PassphraseStrength {
  final int score; // 0..4
  final int length;
  final bool acceptable;
  final String? warning;
  final List<String> suggestions;

  const PassphraseStrength({
    required this.score,
    required this.length,
    required this.acceptable,
    required this.warning,
    required this.suggestions,
  });

  const PassphraseStrength.empty()
    : score = 0,
      length = 0,
      acceptable = false,
      warning = null,
      suggestions = const [];

  factory PassphraseStrength.fromJson(Map<String, dynamic> j) =>
      PassphraseStrength(
        score: (j['score'] as num?)?.toInt() ?? 0,
        length: (j['length'] as num?)?.toInt() ?? 0,
        acceptable: j['acceptable'] == true,
        warning: (j['warning'] as String?)?.isEmpty ?? true
            ? null
            : j['warning'] as String,
        suggestions:
            (j['suggestions'] as List?)?.map((e) => e.toString()).toList() ??
            const [],
      );
}

/// One device of the account, as one row: the backend merges the registry
/// entries left by the same device signing in again (same key and name).
@immutable
class AccountDevice {
  final String deviceId;
  final String name;
  final bool isSelf;

  /// How many registry entries this row stands for (1 unless the device signed
  /// in again, e.g. after a restore). Removing the row removes all of them.
  final int connectionCount;

  const AccountDevice({
    required this.deviceId,
    required this.name,
    required this.isSelf,
    this.connectionCount = 1,
  });

  factory AccountDevice.fromJson(Map<String, dynamic> j) => AccountDevice(
    deviceId: (j['device_id'] as String?) ?? '',
    name: (j['name'] as String?) ?? '',
    isSelf: j['is_self'] == true,
    connectionCount: (j['connection_count'] as num?)?.toInt() ?? 1,
  );
}

/// A device of the account that announces itself on the local network now. Its
/// address stays in the backend: the app picks it by id (ADR-075, D5).
@immutable
class AccountLanDevice {
  final String deviceId;
  final String name;

  const AccountLanDevice({required this.deviceId, required this.name});

  factory AccountLanDevice.fromJson(Map<String, dynamic> j) => AccountLanDevice(
    deviceId: (j['device_id'] as String?) ?? '',
    name: (j['name'] as String?) ?? '',
  );
}

/// A pull another device of the account asked this one to make over the local
/// network, once it brought something: what the screen says about it.
@immutable
class AccountLanPullNotice {
  /// i18n key of the message. `account_lan_pulled_from` carries `{name}`.
  final String messageKey;

  /// The device's name, null when the registry list does not know it.
  final String? deviceName;

  const AccountLanPullNotice(this.messageKey, {this.deviceName});
}

/// Outcome of a successful signup: the new status plus the one-time BIP39
/// recovery phrase to display ONCE (never persisted, never re-fetchable).
@immutable
class AccountSignupResult {
  final AccountStatus status;
  final String recoveryPhrase;

  /// Data sync activates only after an app restart (the backend CRR-ifies the
  /// database on the next launch, see `account_sync_restart_dialog`).
  final bool restartRequired;

  const AccountSignupResult({
    required this.status,
    required this.recoveryPhrase,
    required this.restartRequired,
  });
}

/// Raised when signup or a passphrase change fails in a way the UI can recover
/// from. `accountExists` means the email is already registered (offer "sign in"
/// / join-with-passphrase); `weakPassphrase` is a backstop for the local
/// strength gate being bypassed (signup and passphrase change alike).
class AccountSignupException implements Exception {
  final bool accountExists;
  final bool weakPassphrase;
  final String message;

  const AccountSignupException(
    this.message, {
    this.accountExists = false,
    this.weakPassphrase = false,
  });

  @override
  String toString() => message;
}

/// State manager for the multi-device account sync feature.
///
/// Centralizes every account FFI call (via [FfiService]) and the JSON parsing,
/// exposing typed state to the UI. The unlocked trousseau lives only in Rust;
/// this layer sees plaintext metadata, the live strength meter, the device
/// list, and the one-time recovery phrase.
class AccountSyncProvider extends ChangeNotifier {
  AccountSyncProvider({FfiService? ffi, this.onLocalDataMayHaveChanged})
    : _ffi = ffi ?? FfiService();

  final FfiService _ffi;

  /// Called after a cycle, manual or automatic, that wrote other devices'
  /// changes into this device's database, or may have: a cycle that fails
  /// does so after pulling, so what it applied is committed and its count is
  /// lost (the push dropped mid-way, a later pull page timed out). The next
  /// cycle has nothing new to apply, so this is the only chance to show it.
  /// Screens that loaded their state once (the household readers, read at
  /// start before the first cycle of a newly joined device brought them)
  /// reload it from here.
  final VoidCallback? onLocalDataMayHaveChanged;

  AccountStatus _status = const AccountStatus.signedOut();
  List<AccountDevice> _devices = const [];
  List<AccountLanDevice> _lanDevices = const [];
  bool _lanRefreshing = false;
  final Map<String, DateTime> _lastLanExchange = {};
  final StreamController<AccountLanPullNotice> _lanPullNotices =
      StreamController<AccountLanPullNotice>.broadcast();
  StreamSubscription<dynamic>? _lanPullSubscription;
  bool _busy = false;
  String? _error;
  bool _autoSyncInFlight = false;

  AccountStatus get status => _status;
  bool get signedIn => _status.signedIn;
  List<AccountDevice> get devices => List.unmodifiable(_devices);
  bool get busy => _busy;

  /// Devices of the account seen on the local network at the last look.
  List<AccountLanDevice> get lanDevices => List.unmodifiable(_lanDevices);

  /// Whether a look at the local network is under way. The engine waits for the
  /// account session, held for a whole hub cycle, so a look can take a while.
  bool get lanRefreshing => _lanRefreshing;

  /// When this device last completed an exchange with [deviceId] over the local
  /// network, since the app was opened. Null if none did.
  DateTime? lastLanExchange(String deviceId) => _lastLanExchange[deviceId];
  String? get error => _error;

  /// Refresh the cheap signed-in status (no decrypt, no network).
  Future<void> refreshStatus() async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _status = AccountStatus.fromJson(
        jsonDecode(await _ffi.accountStatus()) as Map<String, dynamic>,
      );
      if (!_status.signedIn) _devices = const [];
    } catch (e) {
      _error = e.toString();
      debugPrint('AccountSyncProvider.refreshStatus error: $e');
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Score a candidate passphrase for the live signup meter. Pure: no state
  /// mutation, debounce on the caller side. Returns an empty score for blanks.
  Future<PassphraseStrength> checkPassphrase(String passphrase) async {
    if (passphrase.isEmpty) return const PassphraseStrength.empty();
    final json = await _ffi.accountCheckPassphrase(passphrase);
    return PassphraseStrength.fromJson(
      jsonDecode(json) as Map<String, dynamic>,
    );
  }

  /// Create a NEW account on this device. On success updates [status] and
  /// returns the one-time recovery phrase. Throws [AccountSignupException] with
  /// `accountExists` when the email is already taken so the UI can offer to
  /// sign in instead.
  Future<AccountSignupResult> signup({
    required String email,
    required String passphrase,
    required String deviceName,
  }) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final json = await _ffi.accountSignup(
        email: email,
        passphrase: passphrase,
        deviceName: deviceName,
      );
      final map = jsonDecode(json) as Map<String, dynamic>;
      _status = AccountStatus.fromJson(map);
      return AccountSignupResult(
        status: _status,
        recoveryPhrase: (map['recovery_phrase'] as String?) ?? '',
        restartRequired: map['restart_required'] == true,
      );
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('E_ACCOUNT_EXISTS')) {
        throw AccountSignupException(msg, accountExists: true);
      }
      if (msg.contains('E_WEAK_PASSPHRASE')) {
        throw AccountSignupException(msg, weakPassphrase: true);
      }
      _error = msg;
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Join an EXISTING account on this device with its passphrase (Path A).
  /// Returns whether an app restart is required to activate data sync.
  Future<bool> joinWithPassphrase({
    required String email,
    required String passphrase,
    required String deviceName,
  }) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final map =
          jsonDecode(
                await _ffi.accountEnrollPassphrase(
                  email: email,
                  passphrase: passphrase,
                  deviceName: deviceName,
                ),
              )
              as Map<String, dynamic>;
      _status = AccountStatus.fromJson(map);
      return map['restart_required'] == true;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// NEW device, step 1: this device's `bg-pair` QR payload (carries no secret).
  Future<String> getDevicePairingQr(String deviceName) =>
      _ffi.accountGetDevicePairingQr(deviceName);

  /// AUTHORIZED device: seal the trousseau to a scanned `bg-pair` payload and
  /// register the device. Returns the `bg-sealed` payload to show back as a QR.
  /// Refreshes the device list afterwards so the new device appears.
  Future<String> authorizeDevice(String pairingQrPayload) async {
    final sealed = await _ffi.accountAuthorizeDevice(pairingQrPayload);
    await refreshDevices();
    return sealed;
  }

  /// NEW device, step 2: open a scanned `bg-sealed` payload and persist the
  /// session on this device. Returns whether an app restart is required to
  /// activate data sync.
  Future<bool> enrollFromSealed(String sealedQrPayload) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final map =
          jsonDecode(await _ffi.accountEnrollFromSealed(sealedQrPayload))
              as Map<String, dynamic>;
      _status = AccountStatus.fromJson(map);
      return map['restart_required'] == true;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Parse the `{devices:[…]}` JSON returned by the refresh / remove FFIs into
  /// [_devices]. Shared by [refreshDevices] and [removeDevice].
  void _adoptDeviceList(String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    final list = (map['devices'] as List?) ?? const [];
    _devices = list
        .map((e) => AccountDevice.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  /// Fetch and adopt the signed device registry (H3), updating [devices].
  Future<void> refreshDevices() async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _adoptDeviceList(await _ffi.accountRefreshDevices());
    } catch (e) {
      _error = e.toString();
      debugPrint('AccountSyncProvider.refreshDevices error: $e');
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Remove another device from the account (soft revocation): it stops syncing
  /// with this library once the other devices adopt the shrunk registry. Updates
  /// [devices] from the FFI's refreshed list. Rethrows so the UI can report it
  /// (e.g. the backend refusing to remove the current device).
  ///
  /// With [keepItsData] the backend runs a sync cycle before removing, so that
  /// this device takes over what the removed one had sent; a failed cycle fails
  /// the removal. The caller may then ask again without it.
  Future<void> removeDevice(String deviceId, {bool keepItsData = true}) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _adoptDeviceList(
        await _ffi.accountRemoveDevice(deviceId, keepItsData: keepItsData),
      );
    } catch (e) {
      _error = e.toString();
      debugPrint('AccountSyncProvider.removeDevice error: $e');
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
      // The cycle run before the removal may have applied what it pulled, even
      // when the removal then failed: the backend does not report the count.
      if (keepItsData) onLocalDataMayHaveChanged?.call();
    }
  }

  /// Run one sync cycle now (manual trigger). Returns the raw status JSON from
  /// the backend so the caller can surface a summary; refreshes the device list
  /// afterwards. On default (non-account-sync) builds the data leg is a no-op.
  Future<String> syncNow() async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _ffi.accountSyncNow();
      _notifyIfApplied(result);
      await refreshDevices();
      return result;
    } catch (e) {
      onLocalDataMayHaveChanged?.call();
      _error = e.toString();
      debugPrint('AccountSyncProvider.syncNow error: $e');
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Lanes this device is still behind on when a cycle ends, read from a
  /// sync-status payload. The engine skips a lane it cannot merge so one
  /// unappliable entity cannot freeze the whole account (ADR-056) and queues it
  /// for a bounded number of retries on later cycles (ADR-058), which means the
  /// cycle reports success while this device stays behind on those entities:
  /// the count is the only thing that says so.
  ///
  /// Never throws and never rethrows. A payload this build cannot parse must not
  /// turn a successful cycle into a reported failure, so an absent, non-numeric
  /// or malformed `failed` reads as zero.
  @visibleForTesting
  static int failedLaneCount(String statusJson) =>
      _countIn(statusJson, 'failed');

  /// Changes from other devices a cycle wrote locally, read from a sync-status
  /// payload. Same tolerance as [failedLaneCount]: unreadable reads as zero.
  @visibleForTesting
  static int appliedCount(String statusJson) => _countIn(statusJson, 'applied');

  static int _countIn(String statusJson, String key) {
    try {
      final json = jsonDecode(statusJson);
      if (json is Map<String, dynamic>) {
        return (json[key] as num?)?.toInt() ?? 0;
      }
    } catch (_) {
      // Fall through: an unreadable payload is not evidence of anything.
    }
    return 0;
  }

  void _notifyIfApplied(String statusJson) {
    if (appliedCount(statusJson) > 0) onLocalDataMayHaveChanged?.call();
  }

  /// Runs one manual sync cycle and maps the backend's raw JSON to the i18n
  /// key of the human confirmation message. Shared by the account screen and
  /// the springboard summary sheet so the JSON contract (`{synced, applied?,
  /// pushed?, failed?, reason?}`) is interpreted in exactly one place.
  Future<String> syncNowMessageKey() async {
    try {
      final result = await syncNow();
      final json = jsonDecode(result) as Map<String, dynamic>;
      if (json['reason'] == 'restart_required') {
        // Enrolled but not yet restarted: sync activates on the next launch.
        return 'account_sync_restart_required_body';
      }
      final applied = (json['applied'] as num?)?.toInt() ?? 0;
      final pushed = (json['pushed'] as num?)?.toInt() ?? 0;
      // Reporting a cycle that skipped lanes as "up to date" would repeat the
      // silent divergence ADR-056 exists to end.
      if (failedLaneCount(result) > 0) {
        return 'account_sync_synced_partial';
      }
      return (applied == 0 && pushed == 0)
          ? 'account_sync_synced_uptodate'
          : 'account_sync_synced_done';
    } catch (e) {
      // The hub answers 404 "Account not found" when the account was deleted
      // server-side while this device still holds a session: surface an
      // actionable message (sign out, then create/join) instead of a generic
      // failure the user cannot act on.
      final msg = e.toString();
      if (msg.contains('404') && msg.contains('Account not found')) {
        return 'account_sync_account_gone';
      }
      return 'account_sync_sync_failed';
    }
  }

  /// Look for the other devices of the account on the local network. Quiet: no
  /// busy spinner, and a failure (no session yet, no network) reads as "none
  /// seen", never as an error of the screen. No call to the hub.
  Future<void> refreshLanDevices() async {
    if (_lanRefreshing) return;
    _lanRefreshing = true;
    notifyListeners();
    try {
      final map = jsonDecode(await _ffi.accountLanDevices()) as Map<String, dynamic>;
      _lanDevices = ((map['devices'] as List?) ?? const [])
          .map((e) => AccountLanDevice.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    } catch (e) {
      _lanDevices = const [];
      debugPrint('AccountSyncProvider.refreshLanDevices (quiet) error: $e');
    } finally {
      _lanRefreshing = false;
    }
    notifyListeners();
  }

  /// Sync with one device of the account over the local network, in both
  /// directions, and return the i18n key of the message to show. Never throws:
  /// like [syncNowMessageKey], the screen only needs the message.
  ///
  /// "Both devices are up to date" is claimed only when the other device
  /// confirmed that it pulled in turn; otherwise only this one is (ADR-075, D5).
  Future<String> syncWithLanDevice(String deviceId) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _ffi.accountLanSyncBoth(deviceId);
      _notifyIfApplied(result);
      final json = jsonDecode(result) as Map<String, dynamic>;
      if (json['synced'] != true) {
        return switch (json['reason']) {
          'restart_required' => 'account_sync_restart_required_body',
          'peer_not_seen' => 'account_lan_peer_not_seen',
          'peer_busy' => 'account_lan_peer_busy',
          'signed_out' => 'account_lan_signed_out',
          _ => 'account_sync_sync_failed',
        };
      }
      _lastLanExchange[deviceId] = DateTime.now();
      // The other device pulled but skipped lanes it could not merge: it is not
      // a device that failed to sync, and syncing from there would not help.
      final peer = json['peer'];
      final peerSkippedLanes = peer is Map && peer['reason'] == 'lanes_failed';
      if (failedLaneCount(result) > 0 || peerSkippedLanes) {
        return 'account_sync_synced_partial';
      }
      return json['all_up_to_date'] == true
          ? 'account_lan_synced_all'
          : 'account_lan_synced_here';
    } catch (e) {
      // A failure comes after the pull started, so what it applied is committed.
      onLocalDataMayHaveChanged?.call();
      debugPrint('AccountSyncProvider.syncWithLanDevice error: $e');
      return 'account_sync_sync_failed';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// What to tell the person about a pull another device asked this one to make.
  Stream<AccountLanPullNotice> get lanPullNotices => _lanPullNotices.stream;

  /// Start hearing of the pulls other devices of the account ask this one to
  /// make over the local network (ADR-075): nobody taps here, so without this
  /// the screens keep showing the library from before. Safe to call twice.
  void listenToLanPulls() {
    if (_lanPullSubscription != null) return;
    _lanPullSubscription = _ffi.accountLanPulls().listen(
      (event) {
        _lastLanExchange[event.peerDeviceId] = DateTime.now();
        final applied = event.applied > BigInt.zero;
        final covers = event.covers > BigInt.zero;
        final failed = event.failed > BigInt.zero;
        if (applied || covers) onLocalDataMayHaveChanged?.call();
        if (applied || covers || failed) {
          final name = _nameOfDevice(event.peerDeviceId);
          _lanPullNotices.add(
            failed
                ? const AccountLanPullNotice('account_sync_synced_partial')
                : name == null
                ? const AccountLanPullNotice('account_lan_pulled_other')
                : AccountLanPullNotice(
                    'account_lan_pulled_from',
                    deviceName: name,
                  ),
          );
        }
        notifyListeners();
      },
      onError: (Object e) =>
          debugPrint('AccountSyncProvider.listenToLanPulls error: $e'),
    );
  }

  String? _nameOfDevice(String deviceId) {
    for (final d in _devices) {
      if (d.deviceId == deviceId) return d.name;
    }
    for (final d in _lanDevices) {
      if (d.deviceId == deviceId) return d.name;
    }
    return null;
  }

  @override
  void dispose() {
    unawaited(_lanPullSubscription?.cancel());
    unawaited(_lanPullNotices.close());
    super.dispose();
  }

  /// Whether this build can converge data across devices (the `account_sync`
  /// Cargo feature is compiled in). Used by the auto-sync scheduler to stay
  /// inert on default builds, where the data leg is a no-op.
  Future<bool> accountSyncCapable() => _ffi.accountSyncCapable();

  /// Quiet auto-sync tick driven by the background scheduler (periodic / on
  /// resume). Unlike [syncNow] it deliberately does NOT flip the [busy] spinner
  /// or surface failures to [error]: an automatic sync must be invisible, and a
  /// network failure (e.g. the hub is down) must stay silent. Re-entrant calls
  /// are coalesced so two triggers cannot run a cycle on the single-connection
  /// pool at once. No-ops when not signed in. Returns true if a cycle ran (the
  /// hub was reachable), false if it was skipped or failed silently.
  Future<bool> autoSyncTick() async {
    if (_autoSyncInFlight || !signedIn) return false;
    _autoSyncInFlight = true;
    try {
      final result = await _ffi.accountSyncNow();
      _notifyIfApplied(result);
      // Silent in the UI, never in the log. A cycle can succeed while lanes were
      // skipped (ADR-056), and auto-sync is the dominant path: without this the
      // count would only ever surface on a manual sync. The engine already warns
      // per lane; this ties those warnings to a cycle.
      final failed = failedLaneCount(result);
      if (failed > 0) {
        debugPrint(
          'AccountSyncProvider.autoSyncTick: $failed lane(s) not merged on this '
          'device; they are retried on the next cycles, and stay behind until '
          'they merge or their sender pushes them again',
        );
      }
      return true;
    } catch (e) {
      onLocalDataMayHaveChanged?.call();
      // Silent by design: do not set _error or notify; just trace it.
      debugPrint('AccountSyncProvider.autoSyncTick (silent) error: $e');
      return false;
    } finally {
      _autoSyncInFlight = false;
    }
  }

  /// Change the account passphrase from this device (ADR-042 lot B). The old
  /// passphrase is never asked for: the device already holds the account keys
  /// and the hub authenticates the change with them. Nothing changes locally,
  /// so [status] and [devices] are left as they are. Throws
  /// [AccountSignupException] with `weakPassphrase` when the backend refuses
  /// the new passphrase (backstop to the live meter); rethrows anything else.
  Future<void> changePassphrase(String newPassphrase) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await _ffi.accountChangePassphrase(newPassphrase);
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('E_WEAK_PASSPHRASE')) {
        throw AccountSignupException(msg, weakPassphrase: true);
      }
      _error = msg;
      // The screen shows a generic message; the hub status and body only
      // reach the console, where a 400 on the challenge means the hub does
      // not know the rotate purpose yet (not deployed).
      debugPrint('AccountSyncProvider.changePassphrase error: $e');
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Sign out on this device: drop the session and clear local state.
  Future<void> logout() async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await _ffi.accountLogout();
      _status = const AccountStatus.signedOut();
      _devices = const [];
      _lanDevices = const [];
      _lastLanExchange.clear();
    } catch (e) {
      _error = e.toString();
      debugPrint('AccountSyncProvider.logout error: $e');
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
