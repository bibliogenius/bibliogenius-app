import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/avatar_config.dart';
import '../models/contact_audience.dart';
import '../models/contact_card.dart';
import '../models/catalog_push_mode.dart';
import '../models/hub_directory.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/city_repository.dart';
import '../services/device_service.dart';
import '../services/ffi_service.dart';
import '../services/network_use_signals_reader.dart';
import '../services/online_services_consent.dart';
import '../services/translation_service.dart';
import '../src/rust/api/frb.dart' as frb;
import '../src/rust/api/frb.dart' show FrbNudgeEvent, subscribeRelayNudges;

/// Page size for directory listing.
const int _kPageSize = 20;

/// Visible cap for the "libraries in your city" banner. The probe fetches
/// `cap + 1` so the UI can switch from a precise count ("7 libraries") to a
/// saturated label ("10+ libraries") without paying for a second request.
/// Bounded payload keeps the per-app-start cost tiny on slow networks
/// (perf policy: low-end devices, intermittent connectivity).
const int _kSameCityCap = 10;

/// Max retry attempts for relay credential publishing.
const int _kRelayPublishMaxAttempts = 3;

/// Delay between relay publish retries.
const Duration _kRelayPublishRetryDelay = Duration(seconds: 5);

/// Cooldown before retrying relay publish from periodic sync (avoids hammering
/// the hub when the network is persistently down).
const Duration _kRelayPublishCooldown = Duration(seconds: 90);

/// SharedPreferences key: epoch milliseconds of the last successful catalog
/// push to the hub. Drives the keep-alive re-push (see
/// [_kCatalogKeepAliveInterval]) so a static catalog never silently expires
/// under the hub's TTL.
const String _kLastCatalogPushKey = 'hub_last_catalog_push_ms';

/// Set once this installation has registered on the hub. The preferences
/// go away with a reinstall, the Keychain does not: a write token restored
/// from the Keychain without this mark comes from a previous installation,
/// one restored with it follows a purge on this installation.
const String _kRegisteredOnThisInstallKey = 'hub_registered_on_this_install';

/// A write token restored from the Keychain after a reinstall, whose
/// visibility flags are still to be taken from the hub: the local row the
/// import writes is a default (unlisted, approval required), the hub holds
/// what the owner chose on the previous installation. The first
/// registration that succeeds without a visibility flag takes the hub's
/// flags as the local copy, then clears this key.
const String _kAdoptHubVisibilityPendingKey = 'hub_adopt_visibility_pending';

/// Re-push the catalog when the last push is older than this, even if nothing
/// changed locally. Kept well under the hub's 7-day catalog TTL so a stable
/// library is refreshed before its hub copy is pruned (otherwise the directory
/// fallback goes empty for peers that cannot reach us live). The hub dedupes
/// by hash, so an unchanged re-push is near-free.
const Duration _kCatalogKeepAliveInterval = Duration(days: 4);

/// State manager for the public hub directory feature (ADR-015).
///
/// Responsibilities:
/// - Local config (is_listed, requires_approval, accept_from)
/// - Directory browsing with pagination
/// - Follow/unfollow actions
/// - Incoming follow request management (approve / reject / block)
/// - Pending request count for badge display
/// - Hub-mediated borrow requests (ADR-018)
/// SharedPreferences key for the hub directory toggle.
const String _kHubEnabledKey = 'hub_directory_enabled';

/// How long a pairing gesture waits for the hub before going on (ADR-073):
/// the handshake on the local network must not hang on it.
const kPairingConsentMaxWait = Duration(seconds: 4);

/// How long creating an invitation waits for the hub: the link carries the
/// relay mailbox, which the hub has to create first.
const kInvitationConsentMaxWait = Duration(seconds: 15);

/// SharedPreferences key: set to true once the user has dismissed the
/// first-time explanation banner in the Discover tab.
const String _kDirectoryOnboardingSeenKey = 'hub_directory_onboarding_seen';

/// SharedPreferences key for the local contact info (plaintext, never sent to hub).
const String _kContactInfoKey = 'hub_contact_info';

/// Who receives the contact card, as encoded by [ContactAudience.encode].
/// Absent until the first load, which persists the default.
const String _kContactAudienceKey = 'hub_contact_audience';

/// SharedPreferences key for the local website URL (sent plaintext to hub profile).
const String _kWebsiteKey = 'hub_website';

/// SharedPreferences key for user-defined follow display names (JSON map).
const String _kFollowNamesKey = 'hub_follow_custom_names';

/// SharedPreferences key: last name learned from the hub for each followed
/// library (JSON map node id -> name).
const String _kFollowKnownNamesKey = 'hub_follow_known_names';

/// SharedPreferences key: display_name the user picked while the hub config
/// was not yet loaded (or the hub push failed). Consumed on the next
/// successful [initAndSyncCatalog] so the hub profile catches up.
const String _kPendingDisplayNameKey = 'hub_pending_display_name';

/// SharedPreferences key: location_country the user picked while the hub
/// config was not yet loaded (or the hub push failed). Consumed on the next
/// successful [initAndSyncCatalog] so the hub profile catches up.
const String _kPendingLocationCountryKey = 'hub_pending_location_country';

/// SharedPreferences key: pending location_city_id update (ADR-035 Phase 1).
/// Empty string means the user requested a clear (push NULL), a non-empty
/// integer string means the user picked that GeoNames id. Missing key means
/// no pending action. Replayed by [initAndSyncCatalog] on the next
/// successful sync, exactly like [_kPendingLocationCountryKey].
const String _kPendingLocationCityIdKey = 'hub_pending_location_city_id';

/// SharedPreferences key: opt-in toggle "Partager ma ville" (ADR-035 §3).
/// Distinct from [_kHubEnabledKey] and from `_config.isListed`: a user can
/// be listed in the directory by country only, without sharing their city.
/// Default OFF, including for users already listed.
const String _kShareCityKey = 'hub_share_city';

/// SharedPreferences key: GeoNames id the user picked locally. This is the
/// app's display truth ("your current city: Paris") and what is sent on the
/// next [syncLocationCityId]. The hub mirror lives in `library_profiles.
/// location_city_id`. We do NOT re-fetch it from the hub at app start -
/// the picker writes here and the network is updated as a side effect.
const String _kLocalLocationCityIdKey = 'hub_local_location_city_id';

/// SharedPreferences key: alpha-2 country code that the picker resolved for
/// [_kLocalLocationCityIdKey]. Denormalized on purpose: the country is a
/// property of the city, but storing it locally lets the cold-start
/// remediation pass derive the (city, country) pair without requiring the
/// CityRepository to have already loaded the right country file. Cleared
/// in lockstep with the city id so the two never drift.
const String _kLocalLocationCityCountryKey = 'hub_local_location_city_country';

/// SharedPreferences key: country code (alpha-2) the user implicitly selected
/// by picking their city. Stored alongside [_kPendingLocationCityIdKey] so
/// [_consumePendingLocationCityId] can replay both fields in the same hub
/// register call. Distinct from [_kPendingLocationCountryKey] which is the
/// independent country picker pending state. Empty / absent: replay falls
/// back to a CityRepository lookup.
const String _kPendingLocationCityCountryKey =
    'hub_pending_location_city_country';

/// SharedPreferences key: set once the hub profile has been probed for a city
/// to recover into [_kLocalLocationCityIdKey]. The probe answers "nothing to
/// adopt" for every user who never picked a city, which is most of them since
/// sharing is opt-in and off by default: without this flag they would each pay
/// a hub round-trip on every cold start, exactly the users who benefit least.
const String _kCityBackfillProbedKey = 'hub_city_backfill_probed';

/// Strict ISO 3166-1 alpha-2 shape, mirroring `CityRepository._kIso2Country`.
/// Applied to any country code arriving from the hub before it is persisted:
/// the value ends up in a pref that is exported into `.bgbackup` archives and
/// re-applied on restore, and country codes become path and URL segments
/// downstream.
final RegExp _kIso2CountryCode = RegExp(r'^[A-Z]{2}$');

/// SharedPreferences keys: snapshot of the last successful (cityId, country)
/// pair pushed to the hub. Used by the init-time remediation pass to detect
/// drift (e.g. legacy installs that registered city without country) and
/// re-push exactly once until the hub state matches the local intent.
const String _kLastPushedLocationCityIdKey = 'hub_last_pushed_location_city_id';
const String _kLastPushedLocationCityCountryKey =
    'hub_last_pushed_location_city_country';

/// Pluggable city lookup so tests can stub the resolution without bringing
/// the full [CityRepository] (which depends on disk + network). Production
/// uses [CityRepository.shared().lookupById].
typedef CityLookup = Future<CityRecord?> Function(int id, {String? country});

/// Outcome of [HubDirectoryProvider.withdrawOnlineServices].
enum HubWithdrawal {
  /// This device is silent and the hub holds nothing of it any more.
  done,

  /// This device is silent; the hub could not be asked to delete, and will
  /// be asked again.
  pending,

  /// This device is silent and holds nothing any more, but the hub refused
  /// its credentials: whether it still holds the profile cannot be told,
  /// and nothing more can be tried from here.
  unconfirmed,

  /// Refused: an encrypted account is on this device. Nothing changed.
  accountSignedIn,

  /// The device could not be read. Nothing changed.
  failed,
}

/// What accepting a hub borrow request did (ADR-078 D2, D3).
enum HubAcceptance {
  /// Accepted, and a copy was lent to the requester's contact.
  loanRecorded,

  /// Accepted, and only the status changed: the request came without
  /// encryption, so the lender notes the loan by hand.
  statusOnly,

  /// Not accepted: the reason is in the provider's action error.
  failed,
}

class HubDirectoryProvider extends ChangeNotifier {
  final FfiService _ffi;
  final DeviceService _deviceService;
  final AuthService _authService;
  final CityLookup _lookupCity;
  // Optional: when present, ensureRelayPublished will fall back to creating
  // a local relay mailbox if none exists yet. Production wires it via
  // main.dart; tests can leave it null.
  final ApiService? _apiService;

  /// Retry delay between relay publish attempts. Override in tests.
  @visibleForTesting
  Duration relayRetryDelay = _kRelayPublishRetryDelay;

  /// Cooldown between periodic relay publish retry cycles. Override in tests.
  @visibleForTesting
  Duration relayCooldown = _kRelayPublishCooldown;

  /// Keep-alive threshold for re-pushing an unchanged catalog. Override in
  /// tests to avoid waiting days of wall-clock time.
  @visibleForTesting
  Duration catalogKeepAliveInterval = _kCatalogKeepAliveInterval;

  HubDirectoryProvider({
    FfiService? ffi,
    DeviceService? deviceService,
    AuthService? authService,
    CityLookup? lookupCity,
    ApiService? apiService,
    OnlineServicesConsent? onlineServices,
  }) : _ffi = ffi ?? FfiService(),
       _deviceService = deviceService ?? DeviceService(),
       _authService = authService ?? AuthService(),
       _lookupCity = lookupCity ?? CityRepository.shared().lookupById,
       _apiService = apiService {
    _onlineServices =
        onlineServices ??
        OnlineServicesConsent(
          readSignals: deviceNetworkUseReader(
            getPeers: apiService?.getPeersStrict,
            ffi: _ffi,
          ),
        );
  }

  // ── Online services consent (ADR-073) ───────────────────────────────────

  late final OnlineServicesConsent _onlineServices;

  /// Whether this installation may register on the hub and send it library
  /// data (ADR-073 D1). Every call the app makes on its own (startup,
  /// timers, opening a screen) checks this first; a gesture of the user
  /// asks the question when this is false, then goes through
  /// [startOnlineServices].
  Future<bool> onlineServicesAllowed() async {
    final decision = await _decideOnlineServices();
    final allowed = decision == OnlineServicesDecision.allowed;
    _onlineServicesUnreadable = decision == OnlineServicesDecision.unknown;
    final inferred = allowed && await _onlineServices.isInferred();
    if (inferred != _onlineServicesInferred ||
        allowed != _onlineServicesKnownAllowed) {
      _onlineServicesInferred = inferred;
      _onlineServicesKnownAllowed = allowed;
      notifyListeners();
    }
    return allowed;
  }

  /// Reads the consent and hands the answer to the Rust core, the one
  /// place where the provider reads it. The core sends to the hub on its
  /// own (relay deposits when a book changes, relay poller, nudge
  /// listener): its gate follows every answer read here. When the device
  /// could not be read the gate is left as it is: closed at launch, and
  /// never closed on a consenting user by a database that was busy.
  ///
  /// Reading the device takes time (the peers come from the local server):
  /// a "no" that started before the user accepted the dialog must not close
  /// the gate the yes just opened, so the written choice is read again
  /// before closing.
  Future<OnlineServicesDecision> _decideOnlineServices() async {
    final decision = await _onlineServices.decide();
    if (decision == OnlineServicesDecision.unknown) return decision;
    var open = decision == OnlineServicesDecision.allowed;
    if (!open) {
      final written = await _onlineServices.choice();
      open = written == OnlineServicesChoice.granted;
      _withdrawn = written == OnlineServicesChoice.withdrawn;
    } else {
      _withdrawn = false;
    }
    _hubContactDecided = open;
    _ffi.setHubContactAllowed(open || _holdsGateForOwnerSetting);
    return decision;
  }

  /// What the last readable consent said about the core's gate. False
  /// until the device was read: the gate is closed at launch.
  bool _hubContactDecided = false;

  /// Owner settings on their way to the hub (see [_sendOwnerSetting]).
  int _ownerSettingCalls = 0;

  /// The last readable consent was a withdrawal (ADR-073 D4). Nothing
  /// holds the gate open then, a setting of the owner on its way included.
  bool _withdrawn = false;

  bool get _holdsGateForOwnerSetting => !_withdrawn && _ownerSettingCalls > 0;

  /// Sends a visibility setting the owner just changed. Such a call always
  /// goes through (leaving the directory must never be held back), even
  /// without a consent: the core's gate is held open for the time of the
  /// call, then set back to what the consent says.
  ///
  /// The gate is one for the whole core: while it is held, the core's own
  /// senders may run too. In practice the hold changes nothing: these
  /// settings are only shown with the directory switch on, which stands
  /// for the consent, and an inferred consent holds until the next launch
  /// even when the switch is turned off meanwhile.
  Future<T> _sendOwnerSetting<T>(Future<T> Function() send) async {
    _ownerSettingCalls++;
    // Not after a withdrawal: the core then refuses the call, which is
    // what a withdrawn installation wants.
    if (!_withdrawn) _ffi.setHubContactAllowed(true);
    try {
      return await send();
    } finally {
      _ownerSettingCalls--;
      // Back to what the consent says. First to the last answer known, so
      // the gate never stays open because the device could not be read
      // just now (or the read failed); then the fresh answer, if any.
      _ffi.setHubContactAllowed(
        _hubContactDecided || _holdsGateForOwnerSetting,
      );
      try {
        await onlineServicesAllowed();
      } catch (e) {
        debugPrint('HubDirectory: consent not re-read after a setting: $e');
      }
    }
  }

  /// Whether the last [onlineServicesAllowed] answered false because the
  /// device could not be read (a database still busy at startup), so that
  /// neither a yes nor a no could be told.
  bool get onlineServicesUnreadable => _onlineServicesUnreadable;
  bool _onlineServicesUnreadable = false;

  /// The last answer of [onlineServicesAllowed], for a widget that shows
  /// a state depending on it: false until the device was read. Listeners
  /// are notified when it changes, a yes given to the dialog included.
  bool get onlineServicesKnownAllowed => _onlineServicesKnownAllowed;
  bool _onlineServicesKnownAllowed = false;

  /// True when this installation uses the hub without ever having been
  /// asked: its consent is inferred from what it already does on the
  /// network (ADR-073 D3). Such an installation is told once, with nothing
  /// to do. False until the device was read, and once a yes is written.
  bool get onlineServicesInferred => _onlineServicesInferred;
  bool _onlineServicesInferred = false;

  /// Does what startup would have done for a network action the user just
  /// made: registration, relay mailbox, catalog push.
  ///
  /// Records nothing and asks nothing. The question of ADR-073 D2 is asked
  /// before the action, by the shared dialog (`confirmOnlineServices`),
  /// which is the only place where a yes is written. Without a consent
  /// this returns at once and nothing is sent: a caller that forgot the
  /// dialog fails closed.
  ///
  /// An installation that already consents and is registered returns at
  /// once: an invitation must not wait on the hub, nor replay the startup
  /// calls, each time its screen opens.
  ///
  /// [maxWait] bounds how long the gesture waits for the hub: the calls go
  /// on in the background. A pairing on the local network must not hang on
  /// a hub that does not answer.
  Future<void> startOnlineServices({Duration? maxWait}) async {
    if (!await onlineServicesAllowed()) return;
    Future<void> Function() startup;
    if (isRegistered) {
      // Registered, but the relay mailbox the gesture needs may be
      // missing: the startup run is still creating it, or its creation
      // failed then. Only then is there something to wait for.
      if ((await _getRelayCredentials()).relayUrl != null) return;
      final running = _initRun;
      startup = running != null ? () => running : ensureRelayPublished;
    } else {
      startup = () async {
        final joined = _initRun != null;
        await initAndSyncCatalog();
        // A run joined above may have started before the consent was
        // recorded and concluded "no": once more, now that it is.
        if (joined && !isRegistered) await initAndSyncCatalog();
      };
    }

    if (maxWait == null) return startup();
    await startup().timeout(maxWait, onTimeout: () {});
  }

  /// Writes the yes. Two callers only: the shared dialog, when the user
  /// accepts it, and the approval of a follower by an owner who already
  /// consents (see [resolveFollow]).
  Future<void> recordOnlineServicesGrant() => _exclusively(_recordGrant);

  /// Runs in turn with the removals ([_exclusively]): a removal in
  /// progress finishes first, and none starts while the yes is being
  /// written. Written in the middle of one, the yes would be followed by
  /// the deletion it had just cancelled.
  Future<void> _recordGrant() async {
    await _onlineServices.grant();
    _hubRemovalPending = false;
    _hubRemovalUnconfirmed = false;
    _tokenRemovalAskedWith = null;
    // What the next registration pushes: everything, at once.
    _catalogDirty = true;
    // Refreshes what the widgets read ([onlineServicesKnownAllowed]).
    await onlineServicesAllowed();
  }

  /// An installation whose user never chose the online services goes
  /// silent (ADR-073 D3, D4): the relay poller works from the stored relay
  /// configuration, so that row is forgotten, on this device only. Only on
  /// a real "no": when the device could not be read, nothing is removed.
  Future<void> _goSilent() async {
    final api = _apiService;
    if (api == null) return;
    try {
      final relay = await _getRelayCredentials();
      if (relay.relayUrl == null) return;
      // A gesture may have said yes, and created this mailbox, since the
      // "no" was read.
      if (await _onlineServices.choice() == OnlineServicesChoice.granted) {
        return;
      }
      await api.forgetRelayLocally();
      debugPrint('HubDirectory: online services not chosen, relay forgotten');
    } catch (e) {
      debugPrint('HubDirectory: forgetting the relay failed: $e');
    }
  }

  // ── Withdrawing the registration (ADR-073 D4) ───────────────────────────

  /// True while a withdrawal still has something to delete on the hub (the
  /// hub did not answer). The device is silent meanwhile; the deletion is
  /// tried again at each launch and when the app comes back to the
  /// foreground.
  bool get hubRemovalPending => _hubRemovalPending;
  bool _hubRemovalPending = false;

  /// True when a withdrawal ended without the hub confirming the deletion
  /// and with nothing left to try (it refused the credentials of this
  /// device). Lasts until a yes is given again.
  bool get hubRemovalUnconfirmed => _hubRemovalUnconfirmed;
  bool _hubRemovalUnconfirmed = false;

  /// How long a withdrawal waits for a hub call already on its way. Such a
  /// call landing after the deletion would create the profile again: the
  /// hub reads a profile update for an id it no longer knows as a new
  /// registration.
  @visibleForTesting
  Duration hubCallsInFlightMaxWait = const Duration(seconds: 20);

  /// Minimum time between two tries of a pending deletion in one session.
  @visibleForTesting
  Duration removalRetryCooldown = const Duration(minutes: 10);
  DateTime? _lastRemovalAttempt;

  /// Takes the online services consent back: this device stops contacting
  /// the hub at once, then the hub is asked to delete what it holds
  /// (profile, catalog, covers, follows, borrow requests, relay mailbox).
  ///
  /// Silent first, deletion second: a hub that does not answer changes
  /// nothing to the silence, and the deletion is then tried again later
  /// ([HubWithdrawal.pending]). Works the same for a consent that was only
  /// inferred from use. Refused while an encrypted account is on this
  /// device, since the account goes through the hub; nothing is changed
  /// then, nor when the device cannot be read.
  Future<HubWithdrawal> withdrawOnlineServices() {
    final running = _userWithdrawal;
    if (running != null) return running;
    final run = _exclusively(() async {
      try {
        return await _withdrawOnlineServices();
      } finally {
        _userWithdrawal = null;
        notifyListeners();
      }
    });
    _userWithdrawal = run;
    notifyListeners();
    return run;
  }

  /// The withdrawal the user asked for, while it runs: a second tap joins
  /// it.
  Future<HubWithdrawal>? _userWithdrawal;

  /// True while the user's withdrawal runs: the hub has not answered yet,
  /// so the deletion is not "pending" in the sense of [hubRemovalPending].
  /// Held here rather than by a widget, so a settings row built again
  /// meanwhile still says so.
  bool get userWithdrawalRunning => _userWithdrawal != null;

  /// Whatever is asking the hub for a deletion right now: the user's
  /// withdrawal, or the retry of a pending one at launch. One at a time,
  /// and a yes given meanwhile waits for it (see
  /// [recordOnlineServicesGrant]): written in the middle, it would be
  /// followed by the deletion it had just cancelled.
  Future<void>? _withdrawalRun;

  /// Runs [removal] once the removal in progress, if any, is over, and
  /// stands as the one in progress from this very call on, before any
  /// asynchronous gap.
  Future<T> _exclusively<T>(Future<T> Function() removal) {
    final before = _withdrawalRun;
    final completer = Completer<void>();
    final mine = completer.future;
    _withdrawalRun = mine;
    return () async {
      try {
        if (before != null) await before;
        return await removal();
      } finally {
        if (identical(_withdrawalRun, mine)) _withdrawalRun = null;
        completer.complete();
      }
    }();
  }

  Future<HubWithdrawal> _withdrawOnlineServices() async {
    HubRegistrationIds named;
    final OnlineServicesChoice previous;
    final directorySwitch = _hubEnabled;
    try {
      final status = jsonDecode(await _ffi.accountStatus());
      if (status is Map && status['signed_in'] == true) {
        return HubWithdrawal.accountSignedIn;
      }
      named = await _registrationOnDevice();
      previous = await _onlineServices.choice();
    } catch (e) {
      debugPrint('HubDirectory: withdrawal not started, device unreadable: $e');
      return HubWithdrawal.failed;
    }

    // Written before anything else: an app killed from here on still
    // knows, at its next launch, that it withdrew and what is left to
    // delete. When that write fails, nothing has changed: put back what
    // may have been written, and say the withdrawal did not start.
    try {
      await _onlineServices.rememberPendingRemoval(named);
      await _onlineServices.withdraw();
    } catch (e) {
      debugPrint('HubDirectory: withdrawal not written: $e');
      try {
        await _onlineServices.restore(previous);
      } catch (e) {
        debugPrint('HubDirectory: previous choice not restored: $e');
      }
      return HubWithdrawal.failed;
    }
    _hubRemovalPending = true;
    // Silent at once, whatever fails next: the core's gate, and what the
    // provider reads to open it again (a visibility setting holds it open
    // only for a consenting user).
    _withdrawn = true;
    _hubContactDecided = false;
    _ffi.setHubContactAllowed(false);
    // Tells the widgets. From here on, every path of the app that reaches
    // the hub returns at once. A step that fails here does not stop the
    // deletion.
    try {
      await onlineServicesAllowed();
    } catch (e) {
      debugPrint('HubDirectory: consent not read again after withdrawal: $e');
      // What the widgets read is known all the same: withdrawn.
      _onlineServicesKnownAllowed = false;
      _onlineServicesInferred = false;
      notifyListeners();
    }
    try {
      await setHubEnabled(false);
    } catch (e) {
      debugPrint('HubDirectory: directory switch not turned off: $e');
    }

    await _hubCallsInFlight();
    try {
      // A call that was on its way may have just registered the library
      // or created its mailbox: that is what must be deleted.
      final now = await _registrationOnDevice();
      if (now != named) {
        named = now;
        await _onlineServices.rememberPendingRemoval(named);
      }
    } catch (e) {
      debugPrint('HubDirectory: registration not re-read before removal: $e');
    }
    final HubWithdrawal result;
    try {
      result = await _removeFromHub(named);
    } catch (e) {
      // The core answered, or was never reached, and a write of the app
      // failed after it: the marker is still there, so the deletion is
      // asked again at the next launch, which is what "pending" says.
      debugPrint('HubDirectory: removal not recorded: $e');
      // "Not confirmed" is final: never said as a deletion still to come.
      final unconfirmed = _hubRemovalUnconfirmed;
      _hubRemovalPending = !unconfirmed;
      notifyListeners();
      return unconfirmed ? HubWithdrawal.unconfirmed : HubWithdrawal.pending;
    }
    if (result == HubWithdrawal.accountSignedIn) {
      // The core found an account the app had not seen. It changed
      // nothing: neither does the app, back to the choice it had.
      try {
        await _onlineServices.restore(previous);
        _hubRemovalPending = false;
        final allowedAgain = await onlineServicesAllowed();
        if (directorySwitch && allowedAgain) await setHubEnabled(true);
      } catch (e) {
        // Nothing was deleted: no deletion is said to be pending.
        debugPrint('HubDirectory: previous choice not restored: $e');
        _hubRemovalPending = false;
        notifyListeners();
      }
    }
    return result;
  }

  Future<HubRegistrationIds> _registrationOnDevice() async => (
    nodeId: (await _ffi.hubDirectoryGetConfigStrict())?.nodeId,
    mailboxUuid: (await _ffi.getRelayConfigStrict())?.mailboxUuid,
  );

  /// Waits, for a bounded time, for the hub calls this provider already
  /// started (the startup run, a catalog push).
  Future<void> _hubCallsInFlight() async {
    Future<void> drained() async {
      // A call that ends may start another (a retry on a refused token):
      // until none is left.
      while (true) {
        final running = <Future<void>>[
          ?_initRun,
          ?_catalogSyncRunning,
          ..._hubWrites,
        ];
        if (running.isEmpty) return;
        await Future.wait(
          running.map((run) => run.then<void>((_) {}, onError: (_) {})),
        );
      }
    }

    try {
      await drained().timeout(hubCallsInFlightMaxWait);
    } on TimeoutException {
      debugPrint('HubDirectory: a hub call is still running, removing anyway');
    }
  }

  /// The calls on their way that write on the hub what a withdrawal
  /// deletes: a registration or profile update, a mailbox creation.
  final Set<Future<void>> _hubWrites = {};

  /// Follows [write] until it ends, so that a withdrawal waits for it.
  /// Every registration of this provider goes through here; a screen that
  /// creates the relay mailbox itself hands its call over too.
  Future<T> trackHubWrite<T>(Future<T> write) {
    final Future<void> done = write.then<void>((_) {}, onError: (_) {});
    _hubWrites.add(done);
    done.whenComplete(() => _hubWrites.remove(done));
    return write;
  }

  /// Whether the registration is withdrawn, or being withdrawn right now
  /// (the choice is written a moment after the user confirms).
  Future<bool> _withdrawing() async =>
      _userWithdrawal != null ||
      await _onlineServices.choice() == OnlineServicesChoice.withdrawn;

  /// The one place a registration or profile update leaves from. Nothing
  /// leaves after a withdrawal, the retries of a call that started before
  /// it included: such a call would register the library again.
  Future<frb.FrbDirectoryConfig?> _registerOnHub(
    frb.FrbRegisterParams params,
  ) async {
    if (await _withdrawing()) {
      throw StateError('hub registration withdrawn');
    }
    return _unlessWithdrawn(
      await trackHubWrite(_ffi.hubDirectoryRegister(params)),
    );
  }

  /// What a registration, or the recovery of a refused token, answered,
  /// unless the user withdrew while the call was on its way: nothing of it
  /// is kept then, and the profile it may have brought back is named for
  /// the deletion.
  Future<frb.FrbDirectoryConfig?> _unlessWithdrawn(
    frb.FrbDirectoryConfig? answered,
  ) async {
    if (answered == null || !await _withdrawing()) return answered;
    unawaited(_exclusively(() => _nameRecreatedProfile(answered.nodeId)));
    return null;
  }

  /// Names for the deletion a profile that a call brought back after the
  /// user withdrew: it was still on its way when the bounded wait of the
  /// withdrawal ended ([hubCallsInFlightMaxWait]). The hub read such a
  /// registration, after the deletion, as a new one; a token recovery that
  /// got there first changed the credentials the deletion was asked with,
  /// and its answer brings the working ones back on the device. The
  /// deletion is then asked like any pending one, at the next launch or
  /// when the app comes back to the foreground.
  ///
  /// Runs in turn with the removals ([_exclusively]), so once the
  /// withdrawal in progress is over: that one names and deletes by itself
  /// a registration that ended within its wait, and would clear a marker
  /// written in the middle of it.
  Future<void> _nameRecreatedProfile(String nodeId) async {
    try {
      // A yes given since keeps the registration.
      if (await _onlineServices.choice() != OnlineServicesChoice.withdrawn) {
        return;
      }
      // Only the row this registration wrote: once the withdrawal dropped
      // it, the profile went with it and nothing is left to name.
      final onDevice = await _ffi.hubDirectoryGetConfigStrict();
      if (onDevice?.nodeId != nodeId) return;
      // A call the hub served before the deletion brings the row back as
      // it was, with the token the deletion was asked with: that profile
      // is gone or out of reach already, and nothing new can be tried.
      final token = await _ffi.hubDirectoryExportWriteToken();
      if (token != null && token == _tokenRemovalAskedWith) return;
      final pending = await _onlineServices.pendingRemoval();
      if (pending?.nodeId != nodeId) {
        // The mailbox a deletion still pending names stays named.
        await _onlineServices.rememberPendingRemoval((
          nodeId: nodeId,
          mailboxUuid: pending?.mailboxUuid,
        ));
        // "Not confirmed" meant nothing was left to try: there is now.
        if (_hubRemovalUnconfirmed) {
          await _onlineServices.forgetUnconfirmedRemoval();
          _hubRemovalUnconfirmed = false;
          _hubRemovalPending = false;
        }
      }
      if (!_hubRemovalPending) {
        _hubRemovalPending = true;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('HubDirectory: recreated profile not named for removal: $e');
    }
  }

  /// The write token of the local row when the last deletion was asked,
  /// for this session only: tells a profile the hub created again (a fresh
  /// token) from the late answer of a call served before the deletion (the
  /// same one). See [_nameRecreatedProfile].
  String? _tokenRemovalAskedWith;

  /// Asks the core to delete [named] on the hub and to drop the local rows,
  /// then forgets the copies this device keeps for a reinstall.
  Future<HubWithdrawal> _removeFromHub(HubRegistrationIds named) async {
    _lastRemovalAttempt = DateTime.now();
    if (named.nodeId != null) {
      _tokenRemovalAskedWith = await _ffi.hubDirectoryExportWriteToken();
    }
    final String answer;
    try {
      answer = await _ffi.withdrawHubRegistration(
        nodeId: named.nodeId,
        mailboxUuid: named.mailboxUuid,
      );
    } catch (e) {
      debugPrint('HubDirectory: removal from the hub failed: $e');
      if (e.toString().contains('account_signed_in')) {
        return HubWithdrawal.accountSignedIn;
      }
      // The withdrawal is written and the gate closed: the device is
      // silent, and the marker leaves the deletion to be tried again.
      _hubRemovalPending = true;
      notifyListeners();
      return HubWithdrawal.pending;
    }
    // The Keychain copies only serve to register again after a reinstall.
    try {
      await _authService.deleteHubWriteToken();
      await _authService.deleteHubRecoveryCode();
    } catch (e) {
      debugPrint('HubDirectory: Keychain copies not removed: $e');
    }
    _config = null;
    _publishedKeys = null;
    _relayPublished = false;
    _tokenRecoveredFromKeychain = false;
    _following = [];
    _followers = [];
    _nudgeSub?.cancel();
    _nudgeSub = null;
    // A later registration starts from nothing on the hub, and is not
    // held back by a refusal met before.
    _consecutive401Count = 0;
    _last401At = null;
    _catalogDirty = true;
    (await SharedPreferences.getInstance()).remove(_kLastCatalogPushKey);
    final HubWithdrawal result;
    switch (answer) {
      case 'done':
        await _onlineServices.clearPendingRemoval();
        result = HubWithdrawal.done;
      case 'unconfirmed':
        // Final: the hub would refuse the same credentials again. Known
        // before it is written, so a write that fails cannot turn it into
        // a deletion still to come.
        _hubRemovalUnconfirmed = true;
        await _onlineServices.rememberUnconfirmedRemoval();
        result = HubWithdrawal.unconfirmed;
      default:
        result = HubWithdrawal.pending;
    }
    _hubRemovalPending = result == HubWithdrawal.pending;
    notifyListeners();
    return result;
  }

  /// What a withdrawn installation does when the app starts or comes back
  /// to the foreground: try a pending deletion again, or drop local rows
  /// that came back (a restored backup brings the archive's registration
  /// and relay rows). Those are not named to the hub: they may belong to
  /// another library.
  Future<void> _settleWithdrawal() {
    // The user's own withdrawal, or another retry, is at it already.
    if (_withdrawalRun != null) return Future.value();
    return _exclusively(_settleWithdrawalNow);
  }

  /// Reads from the preferences alone, without the launch run, whether a
  /// withdrawal ended unconfirmed: the settings row asks when it shows,
  /// since a launch that could not read the device never gets there.
  Future<void> loadHubRemovalState() async {
    // A removal or a yes in progress sets the flag itself: a read that
    // started before its write would put the old value back.
    if (_withdrawalRun != null) return;
    final bool unconfirmed;
    try {
      unconfirmed =
          await _onlineServices.choice() == OnlineServicesChoice.withdrawn &&
          await _onlineServices.removalUnconfirmed();
    } catch (e) {
      debugPrint('HubDirectory: removal state unreadable: $e');
      return;
    }
    if (_withdrawalRun != null || unconfirmed == _hubRemovalUnconfirmed) {
      return;
    }
    _hubRemovalUnconfirmed = unconfirmed;
    notifyListeners();
  }

  Future<void> _settleWithdrawalNow() async {
    final before = (_hubRemovalPending, _hubRemovalUnconfirmed);
    try {
      await _settleWithdrawalSteps();
    } catch (e) {
      // A write after the core's answer failed, as on the user's own path:
      // "not confirmed" is final, never said as a deletion still to come.
      debugPrint('HubDirectory: removal at launch not recorded: $e');
      _hubRemovalPending = !_hubRemovalUnconfirmed;
    } finally {
      // A settings row may already be on screen, launch or foreground.
      if (before != (_hubRemovalPending, _hubRemovalUnconfirmed)) {
        notifyListeners();
      }
    }
  }

  Future<void> _settleWithdrawalSteps() async {
    // A yes given since lifts everything (see [recordOnlineServicesGrant]).
    if (await _onlineServices.choice() != OnlineServicesChoice.withdrawn) {
      _hubRemovalPending = false;
      return;
    }
    final pending = await _onlineServices.pendingRemoval();
    _hubRemovalPending = pending != null;
    _hubRemovalUnconfirmed = await _onlineServices.removalUnconfirmed();
    if (pending != null) {
      final last = _lastRemovalAttempt;
      if (last != null &&
          DateTime.now().difference(last) < removalRetryCooldown) {
        return;
      }
      await _removeFromHub(pending);
      return;
    }
    try {
      final onDevice = await _registrationOnDevice();
      if (onDevice.nodeId == null && onDevice.mailboxUuid == null) return;
    } catch (e) {
      debugPrint('HubDirectory: local registration unreadable: $e');
      return;
    }
    await _removeFromHub((nodeId: null, mailboxUuid: null));
  }

  // ── Custom follow display names ──────────────────────────────────────────

  Map<String, String> _customFollowNames = {};

  /// Load user-defined follow display names from SharedPreferences.
  Future<void> loadCustomFollowNames() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kFollowNamesKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _customFollowNames = Map<String, String>.from(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      } catch (_) {
        _customFollowNames = {};
      }
    }
  }

  /// Save a custom display name for a hub follow (by node ID).
  Future<void> setFollowDisplayName(String nodeId, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      _customFollowNames.remove(nodeId);
    } else {
      _customFollowNames[nodeId] = trimmed;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kFollowNamesKey, jsonEncode(_customFollowNames));
    notifyListeners();
  }

  /// Get the user-defined custom name for a follow, if any.
  String? customFollowName(String nodeId) => _customFollowNames[nodeId];

  // ── Kept names of followed libraries ────────────────────────────────────

  /// Last name learned from the hub for each followed library, kept on the
  /// device: a followed but unpaired library has no peer record, so without
  /// this its name is lost whenever the hub cannot be reached (directory
  /// off, online consent withdrawn, offline) and screens fall back to a
  /// generic label. These are public directory names, so withdrawing the
  /// online consent keeps them. A library no longer followed is dropped at
  /// the next successful read of the follow list; no hub call is made for
  /// this (ADR-073).
  final Map<String, String> _knownFollowNames = {};

  /// Safety cap: the follow list is the real bound.
  static const int _kMaxKnownFollowNames = 500;

  bool _knownFollowNamesSaveScheduled = false;

  /// Load the kept names from SharedPreferences. Names learned since launch
  /// win over the stored ones. When the follow list was read first, a stored
  /// name of a library no longer followed is not brought back.
  Future<void> loadKnownFollowNames() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kFollowKnownNamesKey);
    if (raw == null || raw.isEmpty) return;
    final followed = _following.map((f) => f.followedNodeId).toSet();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      decoded.forEach((key, value) {
        if (key is! String || value is! String || value.isEmpty) return;
        if (followed.isNotEmpty && !followed.contains(key)) return;
        _knownFollowNames.putIfAbsent(key, () => value);
      });
    } catch (e) {
      debugPrint('HubDirectory: kept follow names unreadable: $e');
    }
  }

  /// Keep [name] for [nodeId] when that library is followed.
  void _keepFollowName(String nodeId, String name) {
    if (name.isEmpty || _knownFollowNames[nodeId] == name) return;
    if (!_following.any((f) => f.followedNodeId == nodeId)) return;
    _knownFollowNames[nodeId] = name;
    _scheduleKnownFollowNamesSave();
  }

  /// Align the kept names with a follow list just read from the hub: drop
  /// the libraries no longer followed, keep the names already resolved for
  /// the others.
  void _syncKnownFollowNames() {
    final followed = _following.map((f) => f.followedNodeId).toSet();
    var changed = false;
    _knownFollowNames.removeWhere((nodeId, _) {
      final drop = !followed.contains(nodeId);
      changed = changed || drop;
      return drop;
    });
    for (final nodeId in followed) {
      final name = _nameCache[nodeId];
      if (name != null &&
          name.isNotEmpty &&
          _knownFollowNames[nodeId] != name) {
        _knownFollowNames[nodeId] = name;
        changed = true;
      }
    }
    if (changed) _scheduleKnownFollowNamesSave();
  }

  /// One write for the names learned in the same burst (the profile
  /// lookups of a follow list resolve close together).
  void _scheduleKnownFollowNamesSave() {
    if (_knownFollowNamesSaveScheduled) return;
    _knownFollowNamesSaveScheduled = true;
    Future(() async {
      _knownFollowNamesSaveScheduled = false;
      while (_knownFollowNames.length > _kMaxKnownFollowNames) {
        _knownFollowNames.remove(_knownFollowNames.keys.first);
      }
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          _kFollowKnownNamesKey,
          jsonEncode(_knownFollowNames),
        );
      } catch (e) {
        debugPrint('HubDirectory: kept follow names not saved: $e');
      }
    });
  }

  // ── Toggle & onboarding ─────────────────────────────────────────────────

  bool _hubEnabled = false;

  /// Whether the hub directory feature is enabled by the user.
  bool get isHubEnabled => _hubEnabled;

  /// True once the user has dismissed the first-time onboarding banner.
  bool _directoryOnboardingSeen = true;

  bool get isDirectoryOnboardingSeen => _directoryOnboardingSeen;

  // ── Relay nudge subscription ────────────────────────────────────────────

  StreamSubscription<FrbNudgeEvent>? _nudgeSub;

  // ── Load toggle + onboarding state ─────────────────────────────────────

  /// Load the toggle state from SharedPreferences. Call at app start.
  Future<void> loadHubEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    _hubEnabled = prefs.getBool(_kHubEnabledKey) ?? false;
    _directoryOnboardingSeen =
        prefs.getBool(_kDirectoryOnboardingSeenKey) ?? false;
    notifyListeners();
  }

  /// Enable or disable the hub directory feature.
  ///
  /// Turning it on stands for the online services consent at the next
  /// launch (ADR-073 D3), so it is refused without one: the switch asks
  /// the question first.
  Future<void> setHubEnabled(bool value) async {
    if (value && !await onlineServicesAllowed()) return;
    _hubEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHubEnabledKey, value);
    notifyListeners();
  }

  /// Called when the user dismisses the first-time Discover banner.
  Future<void> markDirectoryOnboardingSeen() async {
    _directoryOnboardingSeen = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDirectoryOnboardingSeenKey, true);
    notifyListeners();
  }

  /// Subscribe to relay nudges so directory data refreshes in near-real-time.
  ///
  /// Called once after [initAndSyncCatalog] succeeds. Each nudge triggers a
  /// lightweight refresh of pending follow requests and incoming borrow
  /// requests (the two time-sensitive lists). Does NOT re-fetch the catalog
  /// or full directory listing (those are user-driven).
  void _subscribeNudgeStream() {
    _nudgeSub?.cancel();
    try {
      _nudgeSub = subscribeRelayNudges().listen(
        _onNudgeEvent,
        onError: (Object e) {
          debugPrint('HubDirectoryProvider: nudge stream error: $e');
        },
        cancelOnError: false,
      );
    } catch (e) {
      debugPrint(
        'HubDirectoryProvider: failed to subscribe to nudge stream: $e',
      );
    }
  }

  /// What a relay nudge does, for tests: the stream itself comes from the
  /// Rust core.
  @visibleForTesting
  Future<void> handleNudgeForTest(FrbNudgeEvent event) => _onNudgeEvent(event);

  Future<void> _onNudgeEvent(FrbNudgeEvent _) async {
    // Registration, not the directory switch: a paired peer follows us
    // through the silent unlisted registration too, and its follow request
    // must be approved (ADR-053) whether or not we are listed.
    if (!isRegistered) return;
    // A hub nudge is generic - we cannot tell whether it was caused by an
    // incoming follow request, an incoming borrow, or an update to our own
    // follows (e.g. another library just approved our pending request). Refresh
    // all three lightweight lists so every state transition surfaces without a
    // manual pull-to-refresh. Each list is a single GET, cheap, idempotent.
    _silentRefreshIncomingBorrow();
    // The answer to one of our own borrow requests arrives as a nudge too:
    // reading the outgoing list is what records an accepted loan (ADR-078
    // D4).
    unawaited(refreshOutgoingBorrowRequests());
    await Future.wait([loadPendingRequests(), loadFollowing()]);
    // ADR-053: a nudge may be the follow request of a freshly paired peer;
    // reconciling here approves it immediately instead of at next cold start.
    // The follow lists were refreshed just above, so the reconciliation
    // reuses them instead of re-fetching (refreshLists: false).
    unawaited(reconcilePairedPeerFollows(refreshLists: false));
  }

  Future<void> _silentRefreshIncomingBorrow() async {
    try {
      final raw = await _ffi.hubDirectoryIncomingBorrowRequests();
      _incomingHubRequests = raw;
      notifyListeners();
    } catch (e) {
      debugPrint('HubDirectoryProvider: silent borrow refresh error: $e');
    }
  }

  @override
  void dispose() {
    _nudgeSub?.cancel();
    _catalogSyncDebounce?.cancel();
    _contactSyncDebounce?.cancel();
    _startupRetry?.cancel();
    super.dispose();
  }

  // ── Local contact info ─────────────────────────────────────────────────

  /// Exact plaintext that gets sealed for followers.
  ///
  /// Held separately from [_contactCard] on purpose (ADR-067 D2): a library
  /// upgraded from a pre-ADR-067 version keeps emitting its legacy free-text
  /// blob byte for byte until its owner actually edits the card. Re-encoding it
  /// as JSON on mere app startup would push a payload that older followers
  /// render as raw JSON, for no benefit.
  String _contactRaw = '';

  ContactCard _contactCard = ContactCard.empty;

  /// Serialized contact, as sealed for followers.
  String get contactInfo => _contactRaw;

  /// Typed view of the contact details (ADR-067).
  ContactCard get contactCard => _contactCard;

  ContactAudience _contactAudience = ContactAudience.fresh;

  /// Who receives the contact card.
  ContactAudience get contactAudience => _contactAudience;

  /// Whether to ask for the contact card at the moments a paired library is
  /// about to need it: a pairing just accepted, a borrow request just sent.
  ///
  /// Registration, because the card only travels sealed through the hub. The
  /// paired audience, because unticking it is an answer: asking again at every
  /// pairing would argue with it.
  bool get shouldInviteContactCard =>
      isRegistered && _contactCard.isEmpty && _contactAudience.pairedPeers;

  Future<void> loadContactInfo() async {
    final prefs = await SharedPreferences.getInstance();
    _contactRaw = prefs.getString(_kContactInfoKey) ?? '';
    _contactCard = ContactCard.decode(_contactRaw);
    final storedAudience = prefs.getString(_kContactAudienceKey);
    if (storedAudience != null) {
      _contactAudience = ContactAudience.decode(storedAudience);
    } else {
      // First load since audiences exist. A card already filled in has been
      // sealed for every follower so far: keep it that way. Persisted now so
      // the default is decided once, not re-derived from a card that may be
      // emptied later.
      _contactAudience = _contactRaw.isNotEmpty
          ? ContactAudience.legacy
          : ContactAudience.fresh;
      await prefs.setString(_kContactAudienceKey, _contactAudience.encode());
    }
    notifyListeners();
  }

  /// Stores who receives the card, then re-projects it on the hub right
  /// away: a follower just excluded must lose the card now, not on the next
  /// edit.
  Future<void> setContactAudience(ContactAudience audience) async {
    _contactAudience = audience;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kContactAudienceKey, audience.encode());
    notifyListeners();
    _contactSyncDebounce?.cancel();
    await syncContactToFollowers();
  }

  Timer? _contactSyncDebounce;

  Future<void> setContactEmail(String value) =>
      setContactCard(_contactCard.copyWith(email: value));

  Future<void> setContactPhone(String value) =>
      setContactCard(_contactCard.copyWith(phone: value));

  Future<void> setContactNote(String value) =>
      setContactCard(_contactCard.copyWith(note: value));

  /// Stores the contact card and re-seals it for followers after a short
  /// debounce. Input is sanitized here so no caller can bypass the URI safety
  /// rules of ADR-067 D8.
  Future<void> setContactCard(ContactCard card) async {
    _contactCard = ContactCard.sanitized(
      email: card.email,
      phone: card.phone,
      note: card.note,
    );
    _contactRaw = _contactCard.encode();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kContactInfoKey, _contactRaw);
    notifyListeners();

    // Debounce: sync encrypted blobs to followers 3s after last edit
    _contactSyncDebounce?.cancel();
    _contactSyncDebounce = Timer(const Duration(seconds: 3), () {
      syncContactToFollowers();
    });
  }

  // ── Local website URL ───────────────────────────────────────────────────

  String _websiteUrl = '';

  String get websiteUrl => _websiteUrl;

  Future<void> loadWebsite() async {
    final prefs = await SharedPreferences.getInstance();
    _websiteUrl = prefs.getString(_kWebsiteKey) ?? '';
    notifyListeners();
  }

  Future<void> setWebsite(String value) async {
    _websiteUrl = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kWebsiteKey, value);
    notifyListeners();
  }

  // ── Share-city toggle (ADR-035 §3) ──────────────────────────────────────

  bool _shareCity = false;

  /// Whether the user has opted in to share their city in the directory.
  /// Distinct from [isHubEnabled] / `_config.isListed`: false means the
  /// profile may still appear publicly with country-only granularity.
  bool get isShareCityEnabled => _shareCity;

  /// The only authorisation to copy the city to the hub (ADR-035 section 3).
  /// Every path that may send a city reads it here, from storage rather than
  /// from [_shareCity]: some register() paths run before [loadShareCity].
  static bool _cityShareConsented(SharedPreferences prefs) =>
      prefs.getBool(_kShareCityKey) ?? false;

  /// Load the share-city toggle from SharedPreferences. Call at app start.
  Future<void> loadShareCity() async {
    final prefs = await SharedPreferences.getInstance();
    _shareCity = prefs.getBool(_kShareCityKey) ?? false;
    notifyListeners();
  }

  /// Persist the share-city toggle. Does NOT push the change to the hub -
  /// callers must follow up with [syncLocationCityId] (passing the picked
  /// id when enabling, `null` when disabling) so the hub state matches the
  /// local intent. Splitting the two concerns keeps this setter cheap and
  /// lets the picker UI sequence "save id then mirror to hub" in one step.
  ///
  /// Turning this OFF must not clear [localCityId]: the city is the user's
  /// own data and withdrawing it from the public profile is not the same as
  /// deleting it from the device. The publication itself is stopped in two
  /// places - the explicit `syncLocationCityId(null)` the caller issues, and
  /// the permanent gate in [_currentLocationForRegister].
  ///
  /// The same-city banner follows the toggle: its probe sends the city to the
  /// hub as a query parameter, so it runs only while sharing is on.
  Future<void> setShareCity(bool value) async {
    _shareCity = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kShareCityKey, value);
    notifyListeners();
    if (!value) _dropDirectoryFilterOn(_localCityId);
    await loadSameCityHighlight();
  }

  /// Clear the directory filter when it targets [cityId], the user's own
  /// city. The banner's "View" action sets that filter, and it would keep
  /// sending the city on every refresh after sharing was withdrawn. The list
  /// reloads unfiltered without being awaited, so the withdrawal that follows
  /// in the caller is not held up by the network.
  void _dropDirectoryFilterOn(int? cityId) {
    if (cityId == null || _filterCityId != cityId) return;
    unawaited(loadDirectory(search: _searchQuery, clearLocationFilter: true));
  }

  // ── Locally picked city id (display state) ──────────────────────────────

  int? _localCityId;

  /// The GeoNames id the user picked in the settings picker. Used to render
  /// the current selection without re-fetching from the hub. `null` means
  /// the user has not picked one yet (fresh install) or has cleared it.
  int? get localCityId => _localCityId;

  String? _localCityCountry;

  /// Alpha-2 country the picker resolved alongside [localCityId]. Exposed so
  /// callers that push the city to the hub can always carry the pair, instead
  /// of relying on the CityRepository happening to have the right country
  /// file resident (it is not, on a cold start where the picker never opened).
  String? get localCityCountry => _localCityCountry;

  Future<void> loadLocalCityId() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getInt(_kLocalLocationCityIdKey);
    _localCityId = (raw != null && raw > 0) ? raw : null;
    _localCityCountry = prefs.getString(_kLocalLocationCityCountryKey);
    notifyListeners();
  }

  /// Persist the locally picked city id. Pass `null` to clear it. The
  /// optional [country] is the alpha-2 code that the picker resolved
  /// alongside the city - it has no separate local storage (the city is
  /// the single source of truth) but it is forwarded to
  /// [syncLocationCityId] / the pending storage so the hub upsert never
  /// drops the country when it gets a new city.
  ///
  /// Re-runs the same-city highlight probe so the banner count and the
  /// "Voir" CTA stay in sync with the new city (or clear when the user
  /// removes their city).
  Future<void> setLocalCityId(int? id, {String? country}) async {
    _localCityId = (id != null && id > 0) ? id : null;
    final prefs = await SharedPreferences.getInstance();
    if (_localCityId == null) {
      _localCityCountry = null;
      await prefs.remove(_kLocalLocationCityIdKey);
      await prefs.remove(_kLocalLocationCityCountryKey);
    } else {
      await prefs.setInt(_kLocalLocationCityIdKey, _localCityId!);
      final trimmedCountry = country?.trim();
      if (trimmedCountry != null && trimmedCountry.isNotEmpty) {
        _localCityCountry = trimmedCountry.toUpperCase();
        await prefs.setString(
          _kLocalLocationCityCountryKey,
          _localCityCountry!,
        );
      }
      // Intentionally do NOT remove the country key when [country] is
      // null: the previously stored value is the best hint we have for
      // the cold-start remediation pass, and the city/country pair is
      // never updated to a contradicting one (cities never move).
    }
    notifyListeners();
    await loadSameCityHighlight();
    // Note: this method intentionally does NOT push to the hub. The caller
    // (settings city picker) follows up with [syncLocationCityId] passing
    // the same [country] so a single user gesture results in a single
    // hub upsert that carries both fields.
  }

  // ── Config ───────────────────────────────────────────────────────────────

  DirectoryConfig? _config;
  bool _configLoading = false;
  String? _configError;

  // ── 401 back-off state ──────────────────────────────────────────────────
  int _consecutive401Count = 0;
  DateTime? _last401At;

  /// Cooldown durations for consecutive 401 failures: 1 min, 5 min, 15 min.
  static const _cooldown401Minutes = [1, 5, 15];

  /// True when a recent 401 failure means we should wait before retrying.
  bool get _isIn401Cooldown {
    if (_consecutive401Count == 0 || _last401At == null) return false;
    final idx = (_consecutive401Count - 1).clamp(
      0,
      _cooldown401Minutes.length - 1,
    );
    final cooldown = Duration(minutes: _cooldown401Minutes[idx]);
    return DateTime.now().difference(_last401At!) < cooldown;
  }

  /// Number of consecutive 401 failures (exposed for UI/dialog decisions).
  int get consecutive401Count => _consecutive401Count;

  // ── Keychain backup/recovery state ──────────────────────────────────────
  bool _keychainBackupPending = false;

  /// True when the current config was recovered from Keychain (not from
  /// a fresh hub registration).  If the first hub call after recovery returns
  /// 401, we purge the config and this hub's Keychain slot and retry
  /// immediately without incrementing the backoff counter.
  bool _tokenRecoveredFromKeychain = false;

  /// Attempts to back up the hub write_token to Keychain.
  /// Returns true on success, false on failure (logged, never throws).
  Future<bool> _tryBackupWriteToken() async {
    try {
      // Nothing is kept for a reinstall once the registration is withdrawn.
      if (await _withdrawing()) return false;
      final token = await _ffi.hubDirectoryExportWriteToken();
      if (token == null) return false;
      await _authService.saveHubWriteToken(token);
      return true;
    } catch (e) {
      debugPrint(
        'HubDirectoryProvider: write_token Keychain backup FAILED: $e. '
        'Will retry on next profile update.',
      );
      return false;
    }
  }

  /// Backs up the hub recovery_code to Keychain if available.
  /// The recovery_code is the ONLY way to reclaim a profile when the
  /// write_token is invalidated, so we must not lose it on config purges.
  Future<void> _tryBackupRecoveryCode() async {
    try {
      if (await _withdrawing()) return;
      final code = await _ffi.hubDirectoryGetRecoveryCode();
      if (code != null && code.isNotEmpty) {
        await _authService.saveHubRecoveryCode(code);
      }
    } catch (e) {
      debugPrint(
        'HubDirectoryProvider: recovery_code Keychain backup FAILED: $e',
      );
    }
  }

  DirectoryConfig? get config => _config;
  bool get configLoading => _configLoading;
  String? get configError => _configError;
  bool get isRegistered => _config != null;
  bool get isListed => _config?.isListed ?? false;

  // ── Directory listing ─────────────────────────────────────────────────────

  List<HubProfile> _profiles = [];
  bool _listLoading = false;
  bool _hasMore = true;
  int _offset = 0;
  String? _listError;
  String? _searchQuery;
  String? _filterCountry;
  int? _filterCityId;

  List<HubProfile> get profiles => _profiles;
  bool get listLoading => _listLoading;
  bool get hasMore => _hasMore;
  String? get listError => _listError;
  String? get searchQuery => _searchQuery;

  /// Active country filter (ISO 3166-1 alpha-2). `null` = no filter.
  String? get filterCountry => _filterCountry;

  /// Active city filter (GeoNames id). `null` = no filter.
  int? get filterCityId => _filterCityId;

  /// True when at least one location filter is active. Used by the network
  /// screen to render the "clear filter" chip and the contextual empty state.
  bool get hasActiveLocationFilter =>
      _filterCountry != null || _filterCityId != null;

  // ── Same-city highlight (banner) ────────────────────────────────────────

  /// Up to `_kSameCityCap` profiles located in the user own city. Populated
  /// by [loadSameCityHighlight], excluding the user own profile so the count
  /// never gets inflated by self.
  List<HubProfile> _sameCityProfiles = const [];

  /// True when the same-city probe returned more than `_kSameCityCap`
  /// matches (the `+1` sentinel of the fetch), so the UI switches its
  /// label from "X libraries" to "10+ libraries".
  bool _sameCityHasMore = false;

  List<HubProfile> get sameCityProfiles => _sameCityProfiles;

  bool get sameCityHasMore => _sameCityHasMore;

  /// Visible count for the banner: the post-self-filter profile count,
  /// capped at `_kSameCityCap`. Returns `null` when the user has not picked
  /// a city yet, so the UI can short-circuit rendering.
  int? get sameCityCount {
    if (_localCityId == null) return null;
    final visible = _sameCityProfiles.length;
    return visible > _kSameCityCap ? _kSameCityCap : visible;
  }

  /// Country code of the first same-city profile, used by the "Voir" CTA
  /// to apply the existing country+city filter pair (mirrors how the city
  /// picker calls [loadDirectory]). Derived from the probe response so we
  /// avoid carrying a second source of truth alongside [_localCityId].
  String? get sameCityCountryHint => _sameCityProfiles.isEmpty
      ? null
      : _sameCityProfiles.first.locationCountry;

  /// Banner visibility rule. Hidden when:
  /// - The user has not picked a city (legacy / fresh install).
  /// - The city is not shared: [loadSameCityHighlight] then never probes, so
  ///   the slice stays empty.
  /// - No peer matches the user city (lone library in town).
  /// - The location filter is already targeting that city (the banner
  ///   would just duplicate the active-filter chip).
  bool get shouldShowSameCityBanner {
    if (_localCityId == null) return false;
    if (_sameCityProfiles.isEmpty) return false;
    if (_filterCityId == _localCityId) return false;
    return true;
  }

  /// Probe the hub for libraries in the user own city. Exposes a small
  /// preview slice (`_kSameCityCap` + 1) used purely to feed the banner -
  /// the main directory list stays driven by [loadDirectory] / pagination.
  ///
  /// Idempotent and silent: a hub blip clears the slice instead of
  /// surfacing an error, so the banner just disappears until the next
  /// successful refresh.
  ///
  /// The probe sends the user's own city to the hub as a query parameter,
  /// which discloses it just as publishing it does. It therefore runs only
  /// under the share-city authorisation (ADR-035 section 3); a city kept as a
  /// local preference gets no banner. The directory's manual city filter is
  /// not concerned: there the user names a city in an explicit search.
  Future<void> loadSameCityHighlight() async {
    final cityId = _localCityId;
    final prefs = await SharedPreferences.getInstance();
    if (cityId == null || !_cityShareConsented(prefs)) {
      _clearSameCityHighlight();
      return;
    }

    try {
      final batch = await _ffi.hubDirectoryList(
        limit: _kSameCityCap + 1,
        offset: 0,
        cityId: cityId,
      );
      // Sharing was switched off, or the city changed, while the probe was in
      // flight: the answer no longer matches what the user allows or lives in.
      if (_localCityId != cityId || !_cityShareConsented(prefs)) {
        if (_localCityId == null || !_cityShareConsented(prefs)) {
          _clearSameCityHighlight();
        }
        return;
      }
      final ownNodeId = _config?.nodeId;
      final filtered = batch
          .map(HubProfile.fromFrb)
          .where((p) => p.nodeId != ownNodeId)
          .toList(growable: false);
      _sameCityHasMore = filtered.length > _kSameCityCap;
      _sameCityProfiles = _sameCityHasMore
          ? filtered.sublist(0, _kSameCityCap)
          : filtered;
      notifyListeners();
    } catch (e) {
      // Transient errors (network blip, hub mid-write during a cross-device
      // sync, etc.) must NOT clear the last-known-good state - that caused
      // the banner to flicker between iPhone / Mac while one peer was still
      // syncing. The state stays on the most recent successful response
      // until the next successful response replaces it. A genuinely empty
      // hub answer (peer left the directory) is a *successful* response
      // and goes through the path above, where it correctly clears.
      debugPrint('HubDirectoryProvider loadSameCityHighlight error: $e');
    }
  }

  void _clearSameCityHighlight() {
    if (_sameCityProfiles.isEmpty && !_sameCityHasMore) return;
    _sameCityProfiles = const [];
    _sameCityHasMore = false;
    notifyListeners();
  }

  // ── Follow relationships ──────────────────────────────────────────────────

  List<HubFollow> _following = [];
  List<HubFollow> _followers = [];
  List<HubFollow> _pendingRequests = [];

  List<HubFollow> get following => _following;
  List<HubFollow> get followers => _followers;
  List<HubFollow> get pendingRequests => _pendingRequests;

  /// Number of pending incoming follow requests - used for badge.
  int get pendingCount => _pendingRequests.length;

  // ── Relay publish state ─────────────────────────────────────────────────

  /// Whether relay credentials have been successfully published to the hub.
  bool _relayPublished = false;

  /// Timestamp of the last relay publish attempt (success or failure).
  /// Used to enforce [_kRelayPublishCooldown] between periodic retries.
  DateTime? _lastRelayAttempt;

  // ── Hub borrow requests (ADR-018) ──────────────────────────────────────

  List<frb.FrbHubBorrowRequest> _incomingHubRequests = [];
  List<frb.FrbHubBorrowRequest> _outgoingHubRequests = [];

  /// IDs of hub borrow requests dismissed locally (non-pending, can't cancel on Hub).
  final Set<int> _dismissedHubRequestIds = {};

  List<frb.FrbHubBorrowRequest> get incomingHubRequests => _incomingHubRequests
      .where((r) => !_dismissedHubRequestIds.contains(r.id.toInt()))
      .toList();
  List<frb.FrbHubBorrowRequest> get outgoingHubRequests => _outgoingHubRequests
      .where((r) => !_dismissedHubRequestIds.contains(r.id.toInt()))
      .toList();

  /// Number of pending incoming hub borrow requests - used for badge.
  int get pendingHubBorrowCount =>
      _incomingHubRequests.where((r) => r.status == 'pending').length;

  // ── Name cache ──────────────────────────────────────────────────────────

  /// nodeId -> display name, populated lazily from hub profile lookups.
  final Map<String, String> _nameCache = {};

  /// nodeId -> parsed AvatarConfig, populated alongside _nameCache.
  final Map<String, AvatarConfig> _avatarCache = {};

  /// Negative cache: nodeId -> timestamp of last 404 from the hub. Stops the
  /// directory hammer when a peer has been purged and the local follow row
  /// has not been pruned yet. Production logs showed 116 lookups in a few
  /// days for a single ghost nodeId before this gate. Mirrors the pattern
  /// in audiobook_service._notFoundCache.
  final Map<String, DateTime> _notFoundCache = {};

  /// TTL of the negative cache. Aligned with ADR-032's relay retry window
  /// for consistency: a peer absent from the hub now is presumed absent for
  /// the next hour.
  static const Duration _kNotFoundCacheTtl = Duration(hours: 1);

  /// True if [nodeId] is currently in the negative cache and the entry has
  /// not expired. Side effect: drops expired entries on read.
  bool _isCachedNotFound(String nodeId) {
    final stamped = _notFoundCache[nodeId];
    if (stamped == null) return false;
    if (DateTime.now().difference(stamped) >= _kNotFoundCacheTtl) {
      _notFoundCache.remove(nodeId);
      return false;
    }
    return true;
  }

  /// Re-fetch a single node's display name from the hub and update the cache.
  Future<void> refreshName(String nodeId) async {
    if (_isCachedNotFound(nodeId)) return;
    try {
      final profile = await _ffi.hubDirectoryGetProfile(nodeId);
      if (profile != null) {
        _nameCache[nodeId] = profile.displayName;
        _keepFollowName(nodeId, profile.displayName);
        _notFoundCache.remove(nodeId);
        _cacheAvatar(nodeId, profile.avatarConfig);
        notifyListeners();
      }
    } catch (e) {
      if (e.toString().contains('Hub error 404')) {
        _notFoundCache[nodeId] = DateTime.now();
      }
      debugPrint('HubDirectoryProvider refreshName($nodeId): $e');
    }
  }

  /// Clear the auto-resolved name cache so the next [loadFollowing] re-fetches
  /// all names from the hub. Does NOT clear user-custom names.
  void invalidateNameCache() {
    _nameCache.clear();
    _avatarCache.clear();
    // Drop the negative cache too: a manual refresh signals the user wants
    // to retry every name, including previously-not-found ones.
    _notFoundCache.clear();
  }

  /// Parse and cache an avatar_config JSON string for a node.
  void _cacheAvatar(String nodeId, String? avatarConfigJson) {
    final parsed = AvatarConfig.tryParse(avatarConfigJson);
    if (parsed != null) _avatarCache[nodeId] = parsed;
  }

  /// Returns the cached hub avatar for [nodeId], if available.
  AvatarConfig? avatarConfigFor(String nodeId) => _avatarCache[nodeId];

  // ── Catalog sync ────────────────────────────────────────────────────────

  /// True when the local book list has changed since the last catalog push.
  bool _catalogDirty = true;

  bool get catalogDirty => _catalogDirty;

  /// Debounce timer for auto-pushing catalog after book changes.
  Timer? _catalogSyncDebounce;

  // ── Action state ──────────────────────────────────────────────────────────

  /// Node IDs currently being processed (per-item loading).
  final Set<String> _busyNodes = {};
  String? _actionError;

  bool isBusy(String nodeId) => _busyNodes.contains(nodeId);
  bool get actionInProgress => _busyNodes.isNotEmpty;
  String? get actionError => _actionError;

  /// Busy key of an in-flight [resolveFollow]. Kept next to the getter so the
  /// key format lives in one place only.
  String _resolveFollowKey(int followId) => 'resolve_$followId';

  /// True while [resolveFollow] is in flight for this request, so the UI can
  /// disable its approve/reject/block affordances instead of firing twice.
  bool isResolvingFollow(int followId) => isBusy(_resolveFollowKey(followId));

  // ---------------------------------------------------------------------------
  // Config
  // ---------------------------------------------------------------------------

  /// Load the local config from SQLite. Call once at app start / settings open.
  /// Load config, auto-register if needed, push catalog.
  /// Called at app startup so the catalog is always available for known peers.
  /// Re-entrant safe: a caller arriving while a run is in progress gets
  /// that run's future. A gesture that needs the registration or the relay
  /// mailbox must wait for them, not go on without.
  Future<void>? _initRun;

  /// The last startup run could not tell whether the online services were
  /// chosen (the device was not readable yet). It is tried again a few
  /// times, and whenever the app comes back to the foreground.
  bool _startupUndecided = false;
  Timer? _startupRetry;
  int _startupRetries = 0;
  static const _kStartupRetryMax = 3;

  @visibleForTesting
  Duration startupRetryDelay = const Duration(seconds: 10);

  Future<void> initAndSyncCatalog() =>
      _initRun ??= _initAndSyncCatalogOnce().whenComplete(() => _initRun = null);

  Future<void> _initAndSyncCatalogOnce() async {
    try {
      _startupUndecided = false;
      _startupRetry?.cancel();
      final decision = await _decideOnlineServices();
      if (decision == OnlineServicesDecision.unknown) {
        debugPrint('HubDirectory: online services undecided, will look again');
        _startupUndecided = true;
        if (_startupRetries < _kStartupRetryMax) {
          _startupRetries++;
          _startupRetry = Timer(startupRetryDelay, () {
            unawaited(initAndSyncCatalog());
          });
        }
        return;
      }
      if (decision == OnlineServicesDecision.refused) {
        if (await _onlineServices.choice() == OnlineServicesChoice.withdrawn) {
          await _settleWithdrawal();
          return;
        }
        debugPrint('HubDirectory: online services not chosen, hub left alone');
        await _goSilent();
        return;
      }
      debugPrint('HubDirectory: initAndSyncCatalog starting');
      // Local UI state lives in SharedPreferences and is independent of the
      // hub config. Load eagerly so consumers reading from the provider on
      // a cold start (e.g. network screen empty-state CTA) see the real
      // values even before settings_screen has been opened.
      await Future.wait([loadShareCity(), loadLocalCityId()]);
      await loadConfig();
      debugPrint('HubDirectory: config loaded, isRegistered=$isRegistered');
      if (!isRegistered) {
        debugPrint('HubDirectory: not registered, auto-registering...');
        await ensureRegistered();
        debugPrint(
          'HubDirectory: after ensureRegistered, isRegistered=$isRegistered',
        );
      }
      if (isRegistered) {
        // A registration restored from the Keychain wrote a default row
        // (unlisted, approval required): re-register once, without any
        // visibility flag, which adopts the hub's flags after a reinstall
        // (see [_kAdoptHubVisibilityPendingKey]), so the local copy
        // matches the hub before the catalog push decides between clear
        // and encrypted. Without it a public library could push a
        // ciphertext its visitors cannot open until some later profile
        // update. The relay publication below may
        // upsert the profile again right after: two flag-less upserts, once
        // per reinstall, is the accepted price for a correct local copy
        // even when the relay is disabled.
        if (_tokenRecoveredFromKeychain) {
          await _ensureSilentRegistration();
        }
        // Ensure relay credentials are published on the hub profile.
        // Fixes ~50% of installs where relay was missing due to race condition
        // or ensureKeysPublished overwriting without relay params.
        await ensureRelayPublished();
        // Replay a rename that happened before config was available
        // (flash library name editor on first run).
        await _consumePendingDisplayName();
        // Replay a country change deferred while the hub was unreachable.
        await _consumePendingLocationCountry();
        // Same replay for a deferred city pick / clear (ADR-035 Phase 1).
        await _consumePendingLocationCityId();
        // Recover the city on a device that never picked it locally (second
        // device, or an install predating the local mirror). Runs after the
        // replay so a pending user intent always wins over the hub state.
        await adoptHubCityIfLocalEmpty();
        // Heal pre-fix installs where the city was pushed without its
        // country, leaving the hub-stored country NULL and silently
        // excluding the profile from country+city directory filters.
        await ensureLocationCityCountryConsistency();
        syncCatalogIfDirty();
        // Start listening for relay nudges so incoming follow/borrow events
        // refresh instantly instead of waiting for the next polling cycle.
        _subscribeNudgeStream();
        // A request accepted while the app was closed: one read at start
        // records its loan (ADR-078 D4).
        unawaited(refreshOutgoingBorrowRequests());
        // ADR-053: make sure every accepted paired peer holds (and grants)
        // hub catalog access, so the offline fallback survives
        // requires_approval on either side. Fire-and-forget: errors are
        // logged inside and the next trigger retries.
        unawaited(reconcilePairedPeerFollows());
      }
    } catch (e) {
      debugPrint('HubDirectory: initAndSyncCatalog error: $e');
    }
  }

  /// Re-registers with relay credentials if the local relay config is available.
  /// This repairs hub profiles that were registered without relay (race condition
  /// at first launch or ensureKeysPublished overwrite).
  /// All profile fields are passed to avoid hub overwriting them with null
  /// (hub uses array_key_exists for device_model, relay_url, etc.).
  ///
  /// Retries up to [_kRelayPublishMaxAttempts] times with a delay between
  /// attempts to handle transient network failures (5G, tunnel, etc.).
  Future<void> ensureRelayPublished() async {
    if (_config == null) return;
    if (!await onlineServicesAllowed()) return;
    // Read relay credentials upfront to check availability.
    var initialRelay = await _getRelayCredentials();
    if (initialRelay.relayUrl == null) {
      // Backfill missing-mailbox profiles: main.dart's bootstrap setup runs
      // once at boot and silently fails on transient network errors, leaving
      // some installs stuck without a relay. Retry here when the FFI server
      // is reliably up and the user opted into remote reachability.
      final created = await _ensureLocalRelaySetup();
      if (created) {
        initialRelay = await _getRelayCredentials();
      }
      if (initialRelay.relayUrl == null) {
        if (kDebugMode)
          debugPrint('HubDirectory: no local relay config, skip relay publish');
        return;
      }
    }

    _lastRelayAttempt = DateTime.now();
    for (var attempt = 1; attempt <= _kRelayPublishMaxAttempts; attempt++) {
      // Re-read credentials and profile data on each attempt so that a
      // concurrent settings change (user connects a new relay mid-retry)
      // is picked up immediately instead of publishing stale values.
      final relay = await _getRelayCredentials();
      if (relay.relayUrl == null) return; // relay removed between attempts
      final cfg = _config!;
      final prefs = await SharedPreferences.getInstance();
      final libraryName =
          prefs.getString('libraryName') ??
          TranslationService.translateByLocale(
            prefs.getString('languageCode') ?? 'en',
            'my_library_title',
          );
      final bookCount = await _ffi.countBooks();
      String? x25519Key;
      try {
        x25519Key = await _ffi.getLocalX25519PublicKey();
      } catch (_) {}
      final deviceModel = await _deviceService.getDeviceModel();
      final deviceFingerprint = await _deviceService.getDeviceFingerprint();
      final appVersion = await _deviceService.getAppVersion();
      final loc = await _currentLocationForRegister();

      if (kDebugMode) {
        debugPrint(
          'HubDirectory: publishing relay credentials to hub '
          '(attempt $attempt/$_kRelayPublishMaxAttempts)',
        );
      }
      final ok = await register(
        nodeId: cfg.nodeId,
        displayName: libraryName,
        bookCount: bookCount,
        acceptFrom: cfg.acceptFrom,
        // Re-assert location: this method runs on every cold start (and
        // on retry) - omitting cityId would silently wipe the user's city
        // each time, which production logs caught as the root cause of
        // the disappearing same-city banner.
        locationCountry: loc.country,
        locationCityId: loc.cityId,
        x25519PublicKey: x25519Key,
        deviceModel: deviceModel,
        deviceFingerprint: deviceFingerprint,
        appVersion: appVersion,
        relayUrl: relay.relayUrl,
        relayMailboxId: relay.mailboxId,
        relayWriteToken: relay.writeToken,
      );
      if (ok) {
        _relayPublished = true;
        debugPrint('HubDirectory: relay credentials published successfully');
        return;
      }
      // 401 = auth problem, retrying won't help (and would triple-penalize
      // the consecutive401Count backoff counter).
      if (_configError != null && _configError!.contains('Hub error 401:')) {
        debugPrint('HubDirectory: relay publish got 401, aborting retries');
        return;
      }
      // Don't delay after the last failed attempt
      if (attempt < _kRelayPublishMaxAttempts) {
        debugPrint(
          'HubDirectory: relay publish failed, retrying in '
          '${relayRetryDelay.inSeconds}s...',
        );
        await Future.delayed(relayRetryDelay);
      }
    }
    debugPrint(
      'HubDirectory: relay publish failed after '
      '$_kRelayPublishMaxAttempts attempts, will retry on next catalog sync',
    );
  }

  // ---------------------------------------------------------------------------
  // Display name sync
  // ---------------------------------------------------------------------------

  /// Push a new library [displayName] to the hub profile.
  ///
  /// Safe to call before the hub config is loaded: in that case
  /// [ensureRegistered] is triggered first so the hub knows about this node.
  /// If the hub cannot be reached (offline, 401 cooldown, etc.), the desired
  /// name is persisted in SharedPreferences and replayed on the next
  /// successful [initAndSyncCatalog] cycle.
  Future<bool> syncDisplayName(String displayName) async {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return false;

    if (_config == null) {
      // Config not yet hydrated (e.g. flash rename fires before
      // initAndSyncCatalog completes): try to register silently now.
      await ensureRegistered();
    }

    if (_config == null || !await onlineServicesAllowed()) {
      // No registration yet, or the online services were not chosen
      // (ADR-073): kept for the registration that follows a consent.
      await _storePendingDisplayName(trimmed);
      debugPrint('HubDirectory: displayName sync deferred (no config yet)');
      return false;
    }

    final ok = await _pushDisplayName(trimmed);
    if (ok) {
      await _clearPendingDisplayName();
    } else {
      await _storePendingDisplayName(trimmed);
    }
    return ok;
  }

  /// Internal push used by [syncDisplayName] and by the pending-rename replay.
  /// Requires [_config] to be non-null. Passes all device/relay fields so the
  /// hub does not overwrite them with null (same pattern as
  /// [ensureRelayPublished]). locationCountry is intentionally omitted: the
  /// hub preserves absent fields, so we don't need a ThemeProvider dependency.
  Future<bool> _pushDisplayName(String displayName) async {
    final cfg = _config;
    if (cfg == null) return false;

    final bookCount = await _ffi.countBooks();
    String? x25519Key;
    try {
      x25519Key = await _ffi.getLocalX25519PublicKey();
    } catch (_) {}
    final deviceModel = await _deviceService.getDeviceModel();
    final deviceFingerprint = await _deviceService.getDeviceFingerprint();
    final appVersion = await _deviceService.getAppVersion();
    final relay = await _getRelayCredentials();
    final loc = await _currentLocationForRegister();

    return register(
      nodeId: cfg.nodeId,
      displayName: displayName,
      bookCount: bookCount,
      acceptFrom: cfg.acceptFrom,
      // Re-assert location: the Rust serializer always emits cityId, so
      // omitting it here would wipe the user's city on the hub on every
      // rename. Country is preserved when null (Rust omits null country).
      locationCountry: loc.country,
      locationCityId: loc.cityId,
      x25519PublicKey: x25519Key,
      deviceModel: deviceModel,
      deviceFingerprint: deviceFingerprint,
      appVersion: appVersion,
      relayUrl: relay.relayUrl,
      relayMailboxId: relay.mailboxId,
      relayWriteToken: relay.writeToken,
    );
  }

  Future<void> _storePendingDisplayName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPendingDisplayNameKey, name);
  }

  Future<void> _clearPendingDisplayName() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kPendingDisplayNameKey);
  }

  Future<String?> _getPendingDisplayName() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kPendingDisplayNameKey);
    if (raw == null || raw.trim().isEmpty) return null;
    return raw;
  }

  /// Replay a pending rename if the user renamed the library before the hub
  /// config was available. Called from [initAndSyncCatalog] once registration
  /// is confirmed.
  Future<void> _consumePendingDisplayName() async {
    if (_config == null) return;
    final pending = await _getPendingDisplayName();
    if (pending == null) return;
    debugPrint('HubDirectory: replaying pending displayName "$pending"');
    final ok = await _pushDisplayName(pending);
    if (ok) await _clearPendingDisplayName();
  }

  // ---------------------------------------------------------------------------
  // Location country sync
  // ---------------------------------------------------------------------------

  /// Push a new [locationCountry] (ISO 3166-1 alpha-2) to the hub profile.
  ///
  /// Mirrors [syncDisplayName]: safe to call before the hub config is loaded
  /// (silent registration is triggered first), and offline failures are
  /// persisted in SharedPreferences so the next successful
  /// [initAndSyncCatalog] cycle replays them.
  Future<bool> syncLocationCountry(String locationCountry) async {
    final trimmed = locationCountry.trim().toUpperCase();
    if (trimmed.isEmpty) return false;

    if (_config == null) {
      await ensureRegistered();
    }

    if (_config == null || !await onlineServicesAllowed()) {
      await _storePendingLocationCountry(trimmed);
      debugPrint('HubDirectory: locationCountry sync deferred (no config yet)');
      return false;
    }

    final ok = await _pushLocationCountry(trimmed);
    if (ok) {
      await _clearPendingLocationCountry();
    } else {
      await _storePendingLocationCountry(trimmed);
    }
    return ok;
  }

  /// Internal push used by [syncLocationCountry] and the pending replay.
  /// Requires [_config] to be non-null. Passes all device/relay fields so the
  /// hub does not overwrite them with null (same pattern as
  /// [_pushDisplayName]). The displayName is pulled from SharedPreferences
  /// because [register] requires it; if the user renamed the library while
  /// the hub was offline, the pending displayName flag will catch up
  /// independently on the next sync.
  Future<bool> _pushLocationCountry(String locationCountry) async {
    final cfg = _config;
    if (cfg == null) return false;

    final prefs = await SharedPreferences.getInstance();
    final displayName =
        prefs.getString('libraryName') ??
        TranslationService.translateByLocale(
          prefs.getString('languageCode') ?? 'en',
          'my_library_title',
        );
    final bookCount = await _ffi.countBooks();
    String? x25519Key;
    try {
      x25519Key = await _ffi.getLocalX25519PublicKey();
    } catch (_) {}
    final deviceModel = await _deviceService.getDeviceModel();
    final deviceFingerprint = await _deviceService.getDeviceFingerprint();
    final appVersion = await _deviceService.getAppVersion();
    final relay = await _getRelayCredentials();

    final loc = await _currentLocationForRegister();
    return register(
      nodeId: cfg.nodeId,
      displayName: displayName,
      bookCount: bookCount,
      acceptFrom: cfg.acceptFrom,
      // Caller's [locationCountry] wins (this method exists to set it).
      locationCountry: locationCountry,
      // Re-assert local cityId to avoid wiping it on a country-only update.
      locationCityId: loc.cityId,
      x25519PublicKey: x25519Key,
      deviceModel: deviceModel,
      deviceFingerprint: deviceFingerprint,
      appVersion: appVersion,
      relayUrl: relay.relayUrl,
      relayMailboxId: relay.mailboxId,
      relayWriteToken: relay.writeToken,
    );
  }

  Future<void> _storePendingLocationCountry(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPendingLocationCountryKey, code);
  }

  Future<void> _clearPendingLocationCountry() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kPendingLocationCountryKey);
  }

  Future<String?> _getPendingLocationCountry() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kPendingLocationCountryKey);
    if (raw == null || raw.trim().isEmpty) return null;
    return raw;
  }

  Future<void> _consumePendingLocationCountry() async {
    if (_config == null) return;
    final pending = await _getPendingLocationCountry();
    if (pending == null) return;
    debugPrint('HubDirectory: replaying pending locationCountry "$pending"');
    final ok = await _pushLocationCountry(pending);
    if (ok) await _clearPendingLocationCountry();
  }

  // ---------------------------------------------------------------------------
  // Location city id sync (ADR-035 Phase 1)
  // ---------------------------------------------------------------------------

  /// Push a new [cityId] (GeoNames id) to the hub profile, or `null` to
  /// clear the previously stored value (when the user toggles off
  /// "Partager ma ville"). When [cityId] is non-null the alpha-2 [country]
  /// code travels along: a city implies its country, so the hub upsert
  /// must carry both to avoid leaving `location_country` NULL on the hub
  /// (which would silently exclude the profile from any country+city
  /// directory filter). When [country] is omitted it is resolved through
  /// the injected [_lookupCity]; if that lookup also fails the city is
  /// pushed alone (legacy behavior, hub preserves whatever country was
  /// previously stored).
  ///
  /// Mirrors [syncLocationCountry]: safe to call before the hub config is
  /// loaded, offline failures persist in SharedPreferences for replay on
  /// the next [initAndSyncCatalog] cycle.
  Future<bool> syncLocationCityId(int? cityId, {String? country}) async {
    final resolvedCountry = await _resolveCityCountry(cityId, country);

    if (_config == null) {
      await ensureRegistered();
    }

    if (_config == null || !await onlineServicesAllowed()) {
      await _storePendingLocationCityId(cityId, resolvedCountry);
      debugPrint('HubDirectory: locationCityId sync deferred (no config yet)');
      return false;
    }

    final ok = await _pushLocationCityId(cityId, country: resolvedCountry);
    if (ok) {
      await _clearPendingLocationCityId();
      await _recordLastPushedLocationCity(cityId, resolvedCountry);
    } else {
      await _storePendingLocationCityId(cityId, resolvedCountry);
    }
    return ok;
  }

  /// Reads the locally persisted `(cityId, country)` so any cross-cutting
  /// `register()` caller (relay republish, rename, country picker, etc.)
  /// can re-assert the full location state on every push.
  ///
  /// This is REQUIRED because the Rust serializer always emits
  /// `location_city_id` in the JSON body (ADR-035 §8 clear-on-toggle): a
  /// `register()` call that omits the field sends `location_city_id=null`
  /// to the hub, silently wiping the stored value. Production logs showed
  /// 6+ register_or_update calls per cold-start cycle (relay publish,
  /// rename retry, etc.) each one wiping the city the previous user
  /// gesture had just set. Without this helper the same-city banner
  /// converged for milliseconds and then went blank.
  ///
  /// The city is a local preference (ADR-035 §3 as amended): it exists on the
  /// device whether or not the user publishes it, and [_kShareCityKey] is the
  /// only authorisation to copy it to the hub. That gate belongs HERE rather
  /// than at the picker, because the picker is not the dangerous caller: this
  /// helper feeds relay publishing, renames and country changes, and
  /// [initAndSyncCatalog] runs them on every cold start. Without the gate a
  /// purely local city would be published on the next app launch with no user
  /// gesture at all.
  ///
  /// The toggle is read from storage rather than from [_shareCity]: register()
  /// also fires from paths that never went through [loadShareCity] (the flash
  /// rename at first run, the network screen registration), and an unloaded
  /// in-memory default of false would wipe the hub city of a user who did opt
  /// in.
  Future<({int? cityId, String? country})> _currentLocationForRegister() async {
    final cityId = _localCityId;
    if (cityId == null) {
      return (cityId: null, country: null);
    }
    final prefs = await SharedPreferences.getInstance();
    if (!_cityShareConsented(prefs)) {
      return (cityId: null, country: null);
    }
    // Deliberately NOT also gated on [isListed]. It reads as a free extra
    // guarantee, but `_ensureSilentRegistration` re-registers (without any
    // visibility flag) after a config purge or Keychain recovery, and blanking
    // the hub city there is exactly the loss that path already goes out of
    // its way to prevent. Withdrawal from the directory is handled where the
    // user performs it: the un-listing flow calls [setShareCity] with false,
    // and this gate then keeps the city off every subsequent register.
    final hint = prefs.getString(_kLocalLocationCityCountryKey);
    final country = await _resolveCityCountry(cityId, hint);
    return (cityId: cityId, country: country);
  }

  /// Backfill the local city from this node's own hub profile when the device
  /// has none. Returns true when a value was actually adopted.
  ///
  /// The case this serves is narrow, and worth stating precisely so it is not
  /// mistaken for a general multi-device sync: a node id is device-local
  /// (`AuthService.getOrCreateLibraryUuid`), so a freshly paired second device
  /// has its own hub profile and nothing to adopt. What is left is an install
  /// whose SharedPreferences were reset while its hub identity survived (the
  /// Keychain-backed stores on iOS and macOS), an install predating the local
  /// mirror, or a clone restored with its identity. The recovery matters
  /// because the Rust serializer always emits `location_city_id` (null when
  /// absent, see `hub_directory_service::build_register_body`), so a device
  /// with an empty local value WIPES the hub city on its next register.
  ///
  /// Adopting also turns [_kShareCityKey] on. That is not a widening of the
  /// disclosure: the city being on the profile means the user already opted
  /// into publishing it. Leaving the toggle off would instead make the very
  /// next register drop the city, silently un-sharing something they chose.
  @visibleForTesting
  Future<bool> adoptHubCityIfLocalEmpty() async {
    final cfg = _config;
    if (cfg == null) return false;
    if (_localCityId != null) return false;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_kCityBackfillProbedKey) ?? false) return false;
    // Sharing off while the snapshot records a city push means that city
    // reached the hub without consent: its presence there proves nothing, and
    // adopting it would switch sharing on. The remediation pass clears it.
    if (!_cityShareConsented(prefs) &&
        prefs.getInt(_kLastPushedLocationCityIdKey) != null) {
      return false;
    }
    // A deferred clear that has not reached the hub yet leaves the local
    // value empty while the profile still carries the old city. Adopting it
    // back would resurrect exactly what the user asked to remove.
    if ((await _getPendingLocationCityId()).hasPending) return false;

    frb.FrbHubProfile? profile;
    try {
      profile = await _ffi.hubDirectoryGetProfile(cfg.nodeId);
    } catch (e) {
      debugPrint('HubDirectory: own profile lookup failed for city adopt: $e');
      return false;
    }
    // FfiService turns transport errors into a null profile, so "no profile"
    // and "hub unreachable" are indistinguishable here. Only a profile we
    // actually read counts as an answer: marking the probe done on a failed
    // read would lose the recovery for anyone whose first launch was offline.
    if (profile == null) return false;

    final remoteCityId = profile.locationCityId;
    var adopted = false;
    if (remoteCityId != null && remoteCityId > 0) {
      debugPrint(
        'HubDirectory: adopting hub city $remoteCityId as local value',
      );
      await setShareCity(true);
      await setLocalCityId(
        remoteCityId.toInt(),
        country: _sanitizeCountryCode(profile.locationCountry),
      );
      adopted = true;
    }
    // Written last, once the outcome is durable. Marking the probe before the
    // adoption would make a write that failed halfway unrecoverable: the flag
    // would survive, the city would not, and no later launch would retry.
    await prefs.setBool(_kCityBackfillProbedKey, true);
    return adopted;
  }

  /// Returns [raw] uppercased when it is a well-formed ISO 3166-1 alpha-2
  /// code, `null` otherwise. Used on every country code coming from the hub
  /// before it reaches local storage.
  static String? _sanitizeCountryCode(String? raw) {
    final trimmed = raw?.trim().toUpperCase();
    if (trimmed == null || !_kIso2CountryCode.hasMatch(trimmed)) return null;
    return trimmed;
  }

  /// Remove the city from the device, and from the public profile when it was
  /// being shared. Sharing is switched off in that case: the toggle cannot
  /// stay on with nothing to publish, and re-picking a city later should not
  /// silently resume a disclosure the user interrupted.
  Future<void> clearCity() async {
    final wasShared = _shareCity;
    final clearedCityId = _localCityId;
    await setLocalCityId(null);
    if (!wasShared) return;
    _dropDirectoryFilterOn(clearedCityId);
    await setShareCity(false);
    try {
      await syncLocationCityId(null);
    } catch (e) {
      debugPrint('HubDirectory: city clear push failed: $e');
    }
  }

  /// Drop the local city when it no longer belongs to [newCountry]. Returns
  /// true when the city was dropped.
  ///
  /// The picker resolves cities from the user's country file, so a city kept
  /// across a country change can no longer be resolved: it renders as
  /// "unknown city" and, if shared, publishes a country+city pair that no
  /// directory filter can match (ADR-035 §7 allows exactly one city, and it
  /// is implicitly one in the declared country).
  ///
  /// Deliberately conservative when the companion country was never recorded
  /// (legacy installs stored the id alone): we cannot tell whether it matches,
  /// and deleting the user's city on a guess is worse than showing a stale one.
  Future<bool> dropCityForCountryChange(String newCountry) async {
    if (_localCityId == null) return false;
    final target = _sanitizeCountryCode(newCountry);
    if (target == null) return false;
    final current = _localCityCountry;
    if (current == null || current.isEmpty) return false;
    if (current == target) return false;

    debugPrint(
      'HubDirectory: dropping city of $current, country changed to $target',
    );
    await clearCity();
    return true;
  }

  /// Best-effort country derivation for a [cityId]. Returns the explicit
  /// [override] uppercased when provided, otherwise looks up the city in
  /// the local GeoNames cache. Returns `null` when:
  /// - `cityId` is null (caller is clearing the city),
  /// - or the lookup fails (country file not yet downloaded). The caller
  ///   then pushes city alone, leaving the hub-stored country intact.
  Future<String?> _resolveCityCountry(int? cityId, String? override) async {
    final trimmed = override?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      return trimmed.toUpperCase();
    }
    if (cityId == null) return null;
    try {
      final record = await _lookupCity(cityId);
      return record?.country.toUpperCase();
    } catch (e) {
      debugPrint('HubDirectory: city country lookup failed: $e');
      return null;
    }
  }

  /// Internal push used by [syncLocationCityId] and the pending replay.
  /// Same defensive shape as [_pushLocationCountry]: pulls the display
  /// name from prefs and re-emits all device/relay fields so the hub does
  /// not blank them on a profile update that only meant to change the city.
  Future<bool> _pushLocationCityId(int? cityId, {String? country}) async {
    final cfg = _config;
    if (cfg == null) return false;

    final prefs = await SharedPreferences.getInstance();
    final displayName =
        prefs.getString('libraryName') ??
        TranslationService.translateByLocale(
          prefs.getString('languageCode') ?? 'en',
          'my_library_title',
        );
    final bookCount = await _ffi.countBooks();
    String? x25519Key;
    try {
      x25519Key = await _ffi.getLocalX25519PublicKey();
    } catch (_) {}
    final deviceModel = await _deviceService.getDeviceModel();
    final deviceFingerprint = await _deviceService.getDeviceFingerprint();
    final appVersion = await _deviceService.getAppVersion();
    final relay = await _getRelayCredentials();

    return register(
      nodeId: cfg.nodeId,
      displayName: displayName,
      bookCount: bookCount,
      acceptFrom: cfg.acceptFrom,
      // null country is omitted from the JSON body by the Rust serializer
      // (hub_directory_service::build_register_body), so the previously
      // stored hub country survives a city-only push or a city clear.
      locationCountry: country,
      locationCityId: cityId,
      x25519PublicKey: x25519Key,
      deviceModel: deviceModel,
      deviceFingerprint: deviceFingerprint,
      appVersion: appVersion,
      relayUrl: relay.relayUrl,
      relayMailboxId: relay.mailboxId,
      relayWriteToken: relay.writeToken,
    );
  }

  Future<void> _storePendingLocationCityId(int? cityId, String? country) async {
    final prefs = await SharedPreferences.getInstance();
    // Empty string encodes the explicit "clear my city" intent so we can
    // distinguish it from "no pending action" (key absent). GeoNames ids
    // are always positive so there is no collision with a real value.
    await prefs.setString(
      _kPendingLocationCityIdKey,
      cityId == null ? '' : cityId.toString(),
    );
    // Persist the country alongside the city so the next replay re-pushes
    // the same pair. Skip on city-clear: the country is preserved hub-side
    // independently of the toggle, so we never want to overwrite it from
    // a deferred clear.
    if (cityId != null && country != null && country.isNotEmpty) {
      await prefs.setString(_kPendingLocationCityCountryKey, country);
    } else {
      await prefs.remove(_kPendingLocationCityCountryKey);
    }
  }

  Future<void> _clearPendingLocationCityId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kPendingLocationCityIdKey);
    await prefs.remove(_kPendingLocationCityCountryKey);
  }

  /// Returns a `(hasPending, cityId, country)` triple: hasPending=false
  /// when the key is absent (no replay needed), hasPending=true with
  /// cityId=null when the user requested a clear, hasPending=true with a
  /// positive id otherwise. The country is the explicit pair stored at
  /// pick time (or `null` for legacy installs that pended pre-fix - the
  /// caller falls back to a fresh CityRepository lookup in that case).
  Future<({bool hasPending, int? cityId, String? country})>
  _getPendingLocationCityId() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_kPendingLocationCityIdKey)) {
      return (hasPending: false, cityId: null, country: null);
    }
    final raw = prefs.getString(_kPendingLocationCityIdKey) ?? '';
    final country = prefs.getString(_kPendingLocationCityCountryKey);
    if (raw.isEmpty) {
      return (hasPending: true, cityId: null, country: null);
    }
    final parsed = int.tryParse(raw);
    if (parsed == null || parsed <= 0) {
      // Corrupt value: drop it so we don't loop on bad data.
      await prefs.remove(_kPendingLocationCityIdKey);
      await prefs.remove(_kPendingLocationCityCountryKey);
      return (hasPending: false, cityId: null, country: null);
    }
    return (hasPending: true, cityId: parsed, country: country);
  }

  Future<void> _consumePendingLocationCityId() async {
    if (_config == null) return;
    final pending = await _getPendingLocationCityId();
    if (!pending.hasPending) return;
    // Sharing may have been switched off since the city was queued (leaving
    // the directory does not touch the pending key): replay it as a clear so
    // a cold start never publishes a city the user no longer shares.
    final prefs = await SharedPreferences.getInstance();
    final cityId = _cityShareConsented(prefs) ? pending.cityId : null;
    final country = cityId == null
        ? null
        : await _resolveCityCountry(cityId, pending.country);
    debugPrint(
      'HubDirectory: replaying pending locationCityId '
      '${cityId ?? "<clear>"} country=${country ?? "<unknown>"}',
    );
    final ok = await _pushLocationCityId(cityId, country: country);
    if (ok) {
      await _clearPendingLocationCityId();
      await _recordLastPushedLocationCity(cityId, country);
    }
  }

  /// Snapshots the most recent successful `(cityId, country)` push so the
  /// init-time remediation pass can detect drift on the next cold start
  /// and avoid paying a redundant register() round-trip when nothing
  /// changed (perf policy: intermittent network).
  Future<void> _recordLastPushedLocationCity(
    int? cityId,
    String? country,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    if (cityId == null) {
      await prefs.remove(_kLastPushedLocationCityIdKey);
      await prefs.remove(_kLastPushedLocationCityCountryKey);
      return;
    }
    await prefs.setInt(_kLastPushedLocationCityIdKey, cityId);
    if (country != null && country.isNotEmpty) {
      await prefs.setString(_kLastPushedLocationCityCountryKey, country);
    } else {
      await prefs.remove(_kLastPushedLocationCityCountryKey);
    }
  }

  /// Init-time remediation: re-pushes (cityId, country) if the hub may be
  /// out of sync with local state (e.g. legacy install that pushed city
  /// alone before this fix shipped, or a snapshot mismatch from a cleared
  /// SharedPreferences). Skipped when:
  /// - the user has no city set,
  /// - the country cannot be derived from the local city DB,
  /// - the snapshot already matches local state.
  /// Idempotent: subsequent cold starts find the snapshot aligned and
  /// short-circuit before any hub call.
  ///
  /// Gated on [_cityShareConsented]: this pass runs on every cold start with
  /// no user gesture, so it must never publish a city the user keeps local
  /// (ADR-035 section 3). When sharing is off but a snapshot says a city was
  /// pushed, the hub copy is cleared once and the snapshot dropped, so later
  /// cold starts make no call.
  ///
  /// Returns true when a remediation push was actually attempted (drift
  /// detected). Visible for tests so the unit suite can assert "skipped"
  /// vs "pushed" precisely - just counting register calls is no longer
  /// sufficient now that every cross-cutting register caller also carries
  /// the cityId for state preservation.
  @visibleForTesting
  Future<bool> ensureLocationCityCountryConsistency() async {
    if (_config == null) return false;
    final prefs = await SharedPreferences.getInstance();
    if (!_cityShareConsented(prefs)) {
      if (prefs.getInt(_kLastPushedLocationCityIdKey) == null) return false;
      debugPrint('HubDirectory: location remediation: clearing unshared city');
      final ok = await _pushLocationCityId(null);
      if (ok) await _recordLastPushedLocationCity(null, null);
      return true;
    }
    final cityId = _localCityId;
    if (cityId == null) return false;
    final hint = prefs.getString(_kLocalLocationCityCountryKey);
    final country = await _resolveCityCountry(cityId, hint);
    if (country == null) {
      // Without a derivable country, pushing city alone would just
      // recreate the bug we are trying to fix. Skip until the next cold
      // start, by which time the country file may have been downloaded.
      return false;
    }
    final lastCity = prefs.getInt(_kLastPushedLocationCityIdKey);
    final lastCountry = prefs.getString(_kLastPushedLocationCityCountryKey);
    if (lastCity == cityId && lastCountry == country) return false;
    debugPrint(
      'HubDirectory: location remediation: pushing cityId=$cityId country=$country',
    );
    final ok = await _pushLocationCityId(cityId, country: country);
    if (ok) {
      await _recordLastPushedLocationCity(cityId, country);
    }
    return true;
  }

  Future<void> loadConfig() async {
    _configLoading = true;
    _configError = null;
    notifyListeners();

    try {
      var frbConfig = await _ffi.hubDirectoryGetConfig();
      // A local row proves this is no reinstall, including on an
      // installation that registered before the mark existed.
      if (frbConfig != null) await _markRegisteredOnThisInstall();
      // Post-reinstall recovery: SQLite is gone but Keychain survives (iOS).
      // Restore the write_token so the next register() can authenticate.
      // Only with the consent (ADR-073): the import writes a local
      // registration row, and opening a screen must not create one.
      if (frbConfig == null && await onlineServicesAllowed()) {
        frbConfig = await _tryRecoverFromKeychain();
      }
      _config = frbConfig != null ? DirectoryConfig.fromFrb(frbConfig) : null;

      // Backfill: existing users registered before the Keychain-backup fix
      // may have a recovery_code in SQLite but not in Keychain.  Copy it
      // over on first run so future purges don't lose it.
      if (_config != null) {
        final keychainCode = await _authService.getHubRecoveryCode();
        if (keychainCode == null || keychainCode.isEmpty) {
          await _tryBackupRecoveryCode();
        }
      }
    } catch (e) {
      _configError = e.toString();
      debugPrint('HubDirectoryProvider loadConfig error: $e');
    } finally {
      _configLoading = false;
      notifyListeners();
    }
  }

  /// Attempts to restore hub config from Keychain after a reinstall.
  /// Returns the restored config if successful, null otherwise.
  Future<frb.FrbDirectoryConfig?> _tryRecoverFromKeychain() async {
    try {
      final writeToken = await _authService.getHubWriteToken();
      if (writeToken == null) return null;

      final nodeId = await _authService.getOrCreateLibraryUuid();
      final ok = await _ffi.hubDirectoryImportWriteToken(
        nodeId: nodeId,
        writeToken: writeToken,
      );
      if (!ok) return null;

      debugPrint('HubDirectoryProvider: recovered write_token from Keychain');
      _tokenRecoveredFromKeychain = true;
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_kRegisteredOnThisInstallKey) != true) {
        await prefs.setBool(_kAdoptHubVisibilityPendingKey, true);
      }
      return await _ffi.hubDirectoryGetConfig();
    } catch (e) {
      debugPrint('HubDirectoryProvider: Keychain recovery failed: $e');
      return null;
    }
  }

  /// Read the local avatar config JSON string from SharedPreferences.
  Future<String?> _getLocalAvatarConfigJson() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('avatarConfig');
  }

  /// Create a local relay mailbox if one is missing and the user has
  /// remote-reachable enabled. Idempotent: callers must check
  /// [_getRelayCredentials] beforehand to avoid creating a second mailbox
  /// (which would orphan the previous one).
  Future<bool> _ensureLocalRelaySetup() async {
    final api = _apiService;
    if (api == null) return false;
    final prefs = await SharedPreferences.getInstance();
    final remoteEnabled = prefs.getBool('remoteReachableEnabled') ?? true;
    if (!remoteEnabled) return false;
    if (!await onlineServicesAllowed()) return false;
    try {
      final res = await trackHubWrite(
        api.setupRelay(relayUrl: ApiService.hubUrl),
      );
      final ok =
          res.statusCode == 200 &&
          res.data is Map &&
          (res.data as Map)['mailbox_uuid'] != null;
      debugPrint(
        'HubDirectory: local relay auto-setup '
        '${ok ? "succeeded" : "non-OK status=${res.statusCode}"}',
      );
      return ok;
    } catch (e) {
      debugPrint('HubDirectory: local relay auto-setup failed: $e');
      return false;
    }
  }

  /// Read relay credentials from local SQLite (single source of truth).
  /// Returns (relayUrl, mailboxId, writeToken), all nullable.
  Future<({String? relayUrl, String? mailboxId, String? writeToken})>
  _getRelayCredentials() async {
    try {
      final relayConfig = await _ffi.getRelayConfig();
      if (relayConfig != null) {
        return (
          relayUrl: relayConfig.relayUrl,
          mailboxId: relayConfig.mailboxUuid,
          writeToken: relayConfig.writeToken,
        );
      }
    } catch (_) {}
    return (relayUrl: null, mailboxId: null, writeToken: null);
  }

  /// What the last successful [ensureKeysPublished] of this session sent.
  /// The Contacts screen calls it on every reload (every 30 s and on each
  /// peer event), and each call registered again with the same payload.
  ({
    String nodeId,
    String key,
    String name,
    String? relayUrl,
    String? mailboxId,
    String? writeToken,
  })?
  _publishedKeys;

  /// Re-registers with the current config to ensure the X25519 public key
  /// and relay credentials are published on the hub profile. Once that
  /// succeeded in this session, it registers again only when the key, the
  /// relay credentials, the display name or the hub node change.
  Future<void> ensureKeysPublished(String displayName) async {
    if (!_hubEnabled) return;
    if (!await onlineServicesAllowed()) return;
    if (_config == null) {
      debugPrint('[CONTACT-SYNC] ensureKeysPublished: config is null, skip');
      return;
    }
    final cfg = _config!;

    String? x25519Key;
    try {
      x25519Key = await _ffi.getLocalX25519PublicKey();
    } catch (_) {}
    if (x25519Key == null || x25519Key.isEmpty) {
      debugPrint(
        '[CONTACT-SYNC] ensureKeysPublished: no local X25519 key, skip',
      );
      return;
    }
    final relay = await _getRelayCredentials();
    final publication = (
      nodeId: cfg.nodeId,
      key: x25519Key,
      name: displayName,
      relayUrl: relay.relayUrl,
      mailboxId: relay.mailboxId,
      writeToken: relay.writeToken,
    );
    if (publication == _publishedKeys) {
      if (kDebugMode) {
        debugPrint(
          '[CONTACT-SYNC] ensureKeysPublished: unchanged since the last '
          'registration of this session, skip',
        );
      }
      return;
    }
    debugPrint(
      '[CONTACT-SYNC] ensureKeysPublished: key=${x25519Key.substring(0, 8)}..., registering',
    );

    final bookCount = await _ffi.countBooks();
    final deviceModel = await _deviceService.getDeviceModel();
    final deviceFingerprint = await _deviceService.getDeviceFingerprint();
    final appVersion = await _deviceService.getAppVersion();
    final loc = await _currentLocationForRegister();
    final ok = await register(
      nodeId: cfg.nodeId,
      displayName: displayName,
      bookCount: bookCount,
      acceptFrom: cfg.acceptFrom,
      // Re-assert location: this path republishes keys/relay and would
      // otherwise wipe the user's city on every contact-sync flow.
      locationCountry: loc.country,
      locationCityId: loc.cityId,
      x25519PublicKey: x25519Key,
      website: _websiteUrl.isNotEmpty ? _websiteUrl : null,
      deviceModel: deviceModel,
      deviceFingerprint: deviceFingerprint,
      appVersion: appVersion,
      relayUrl: relay.relayUrl,
      relayMailboxId: relay.mailboxId,
      relayWriteToken: relay.writeToken,
    );
    if (ok) _publishedKeys = publication;
    if (relay.relayUrl != null) _relayPublished = true;
    if (kDebugMode)
      debugPrint('HubDirectoryProvider: ensured keys + relay published');

    // Now that our key is on the hub, re-seal the contact card. An empty card
    // is skipped: this runs on every settings and contacts screen, and the
    // withdrawal of a card emptied earlier is the per-launch reconciliation
    // pass's job, not worth a follower read on each screen visit.
    if (_contactRaw.isNotEmpty) {
      await syncContactToFollowers();
    }
  }

  /// Whether borrowing is enabled in the current config.
  bool get allowBorrowing => _config?.allowBorrowing ?? true;

  /// Registers or updates the public profile on the hub.
  ///
  /// [bookCount] is no longer what the hub stores: the Rust side derives the
  /// public number from the catalog it pushes, so the library header can never
  /// announce books a follower cannot see. The parameter is kept because the
  /// FFI struct still carries the field.
  /// The three visibility flags are the owner's settings: pass them only
  /// from a settings change or the publish flow. Left null, the hub keeps
  /// what it holds and the local config mirrors its answer, so a
  /// registration made for another reason (relay credentials, rename,
  /// location, silent registration after a purge) never unlists a
  /// published library or reopens a gated one.
  Future<bool> register({
    required String nodeId,
    required String displayName,
    required int bookCount,
    bool? isListed,
    bool? requiresApproval,
    required String acceptFrom,
    bool? allowBorrowing,
    String? description,
    String? locationCountry,
    int? locationCityId,
    String? x25519PublicKey,
    String? website,
    String? deviceModel,
    String? deviceFingerprint,
    String? appVersion,
    String? relayUrl,
    String? relayMailboxId,
    String? relayWriteToken,
    String? avatarConfig,
  }) async {
    // Every registration and profile update goes through here, so this is
    // where the online services consent is enforced (ADR-073), whoever the
    // caller is. A visibility flag is a setting the owner just changed,
    // from a screen only shown with the directory switch on: it always
    // goes through (leaving the directory must never be held back).
    // Nothing is recorded: the switch already stands for the consent, and
    // turning it off must still let the installation fall silent.
    final ownerSetting =
        isListed != null || requiresApproval != null || allowBorrowing != null;
    // After a withdrawal there is no profile left to set anything on, and
    // such a call would register the library again.
    if (await _onlineServices.choice() == OnlineServicesChoice.withdrawn) {
      debugPrint('HubDirectory: registration withdrawn, profile not sent');
      return false;
    }
    if (!ownerSetting && !await onlineServicesAllowed()) {
      debugPrint('HubDirectory: online services not chosen, profile not sent');
      return false;
    }

    _configLoading = true;
    _configError = null;
    notifyListeners();
    final previousConfig = _config;

    // Retry a previously failed Keychain backup before making a new hub call.
    if (_keychainBackupPending) {
      if (await _tryBackupWriteToken()) {
        _keychainBackupPending = false;
        debugPrint('HubDirectoryProvider: pending Keychain backup succeeded');
      }
    }

    // A write token restored after a reinstall: the first update that sets
    // no visibility flag takes the hub's as the owner's (see
    // [_kAdoptHubVisibilityPendingKey]). Every other answer may only close
    // the local flags.
    final prefs = await SharedPreferences.getInstance();
    final adoptHubVisibility =
        isListed == null &&
        requiresApproval == null &&
        (prefs.getBool(_kAdoptHubVisibilityPendingKey) ?? false);

    // Build params before try/catch so they're accessible in the 401 retry.
    final effectiveModel = deviceModel ?? await _deviceService.getDeviceModel();
    final effectiveFp =
        deviceFingerprint ?? await _deviceService.getDeviceFingerprint();
    final effectiveAppVersion =
        appVersion ?? await _deviceService.getAppVersion();
    final effectiveAvatar = avatarConfig ?? await _getLocalAvatarConfigJson();

    final params = frb.FrbRegisterParams(
      nodeId: nodeId,
      displayName: displayName,
      bookCount: bookCount,
      isListed: isListed,
      requiresApproval: requiresApproval,
      acceptFrom: acceptFrom,
      allowBorrowing: allowBorrowing,
      description: description,
      locationCountry: locationCountry,
      locationCityId: locationCityId,
      x25519PublicKey: x25519PublicKey,
      website: website,
      deviceModel: effectiveModel,
      deviceFingerprint: effectiveFp,
      appVersion: effectiveAppVersion,
      relayUrl: relayUrl,
      relayMailboxId: relayMailboxId,
      relayWriteToken: relayWriteToken,
      avatarConfig: effectiveAvatar,
      adoptHubVisibility: adoptHubVisibility,
    );

    try {
      final result = ownerSetting
          ? await _sendOwnerSetting(() => _registerOnHub(params))
          : await _registerOnHub(params);
      if (result != null) {
        _config = DirectoryConfig.fromFrb(result);
        await _recordRegisteredOnThisInstall();
        // Registration succeeded: reset 401 back-off and recovery state.
        _consecutive401Count = 0;
        _last401At = null;
        _tokenRecoveredFromKeychain = false;
        // Back up write_token to Keychain for reinstall recovery.
        _keychainBackupPending = !await _tryBackupWriteToken();
        await _tryBackupRecoveryCode();
        return true;
      }
      return false;
    } catch (e) {
      _configError = e.toString();
      // 401 recovery: the stored write_token is invalid on the hub.
      // Purge stale config + Keychain, then retry fresh (without auth).
      if (e.toString().contains('Hub error 401:')) {
        // Allow immediate retry on first 401, or when the token was
        // recovered from Keychain (likely stale after a config purge).
        // Not once the registration is withdrawn: the row purged below
        // holds the token and the recovery code the deletion is asked
        // with, and nothing is to be registered afresh.
        final withdrawn =
            await _onlineServices.choice() == OnlineServicesChoice.withdrawn;
        final shouldRetry =
            !withdrawn &&
            (_consecutive401Count == 0 || _tokenRecoveredFromKeychain);
        if (shouldRetry) {
          // Before purging, try to reclaim the profile with the stored
          // recovery_code. This preserves the node_id and profile on the hub,
          // which is the only way if the hub already knows our node_id.
          final nodeId = _config?.nodeId ?? params.nodeId;
          // Try SQLite first, fall back to Keychain (config may have been purged).
          final recoveryCode =
              await _ffi.hubDirectoryGetRecoveryCode() ??
              await _authService.getHubRecoveryCode();
          if (recoveryCode != null && recoveryCode.isNotEmpty) {
            debugPrint(
              'HubDirectoryProvider: 401 detected, attempting recovery with stored code',
            );
            try {
              // An owner setting holds the core's gate open for its own
              // request only: the recovery it triggers needs the same, or
              // it fails without reaching the hub and the purge below
              // throws a registration away for nothing.
              // Followed like a registration: it changes the token and
              // the recovery code on the hub, the very ones a withdrawal
              // deletes with.
              Future<frb.FrbDirectoryConfig?> recover() async {
                if (await _withdrawing()) {
                  throw StateError('hub registration withdrawn');
                }
                return _unlessWithdrawn(
                  await trackHubWrite(
                    _ffi.hubDirectoryRecover(
                      nodeId: nodeId,
                      recoveryCode: recoveryCode,
                    ),
                  ),
                );
              }

              final recovered = ownerSetting
                  ? await _sendOwnerSetting(recover)
                  : await recover();
              if (recovered != null) {
                _config = DirectoryConfig.fromFrb(recovered);
                if (params.adoptHubVisibility) {
                  // The recovery keeps the local flags closed; the
                  // update that follows a Keychain restore still has to
                  // adopt the hub's, now under the recovered token.
                  try {
                    final adopted = await _registerOnHub(params);
                    if (adopted != null) {
                      _config = DirectoryConfig.fromFrb(adopted);
                      await _recordRegisteredOnThisInstall();
                    }
                  } catch (adoptErr) {
                    debugPrint(
                      'HubDirectoryProvider: adopting the hub flags after '
                      'recovery failed: $adoptErr',
                    );
                  }
                }
                _consecutive401Count = 0;
                _last401At = null;
                _tokenRecoveredFromKeychain = false;
                _keychainBackupPending = !await _tryBackupWriteToken();
                await _tryBackupRecoveryCode();
                _configError = null;
                debugPrint(
                  'HubDirectoryProvider: 401 recovery via recovery_code succeeded',
                );
                return true;
              }
            } catch (recoverErr) {
              debugPrint(
                'HubDirectoryProvider: recovery_code attempt failed: $recoverErr',
              );
              // Fall through to purge+retry
            }
          }

          debugPrint(
            'HubDirectoryProvider: 401 detected, purging stale config '
            'and retrying fresh registration'
            '${_tokenRecoveredFromKeychain ? ' (Keychain recovery)' : ''}',
          );
          // The user may have withdrawn while the recovery above was on
          // its way: the row then belongs to the deletion.
          if (await _withdrawing()) {
            _configError = e.toString();
            return false;
          }
          await _ffi.hubDirectoryPurgeConfig();
          await _authService.deleteHubWriteToken();
          _config = null;
          _publishedKeys = null;
          _tokenRecoveredFromKeychain = false;
          // A fresh profile carries no choice of the owner to adopt, and
          // a token later found in the Keychain follows this purge, not
          // a reinstall.
          await _markRegisteredOnThisInstall();
          await prefs.remove(_kAdoptHubVisibilityPendingKey);
          final freshParams = params.copyWith(adoptHubVisibility: false);
          // Retry once: without local config, Rust sends no Bearer token
          // and the hub issues a fresh write_token.
          try {
            final retryResult = ownerSetting
              ? await _sendOwnerSetting(
                  () => _registerOnHub(freshParams),
                )
              : await _registerOnHub(freshParams);
            if (retryResult != null) {
              _config = DirectoryConfig.fromFrb(retryResult);
              await _recordRegisteredOnThisInstall();
              _consecutive401Count = 0;
              _last401At = null;
              _keychainBackupPending = !await _tryBackupWriteToken();
              await _tryBackupRecoveryCode();
              _configError = null;
              debugPrint('HubDirectoryProvider: 401 recovery succeeded');
              return true;
            }
          } catch (retryErr) {
            debugPrint(
              'HubDirectoryProvider: 401 recovery retry failed: $retryErr',
            );
          }
        }
        _consecutive401Count++;
        _last401At = DateTime.now();
        debugPrint(
          'HubDirectoryProvider: 401 failure #$_consecutive401Count, '
          'next retry after ${_cooldown401Minutes[(_consecutive401Count - 1).clamp(0, _cooldown401Minutes.length - 1)]} min',
        );
      }
      debugPrint('HubDirectoryProvider register error: $e');
      return false;
    } finally {
      _configLoading = false;
      _pushCatalogIfAudienceChanged(previousConfig, _config);
      notifyListeners();
    }
  }

  /// Listing and approval decide who may read the hub catalog, hence its
  /// mode (ADR-072 D8): when either changes, the copy on the hub is in the
  /// wrong mode until the next push. Leaving the directory would otherwise
  /// keep a clear copy readable by anyone who knows the node id, so the
  /// push starts now, not after the edit debounce.
  void _pushCatalogIfAudienceChanged(
    DirectoryConfig? before,
    DirectoryConfig? after,
  ) {
    if (before == null || after == null) return;
    if (before.isListed == after.isListed &&
        before.requiresApproval == after.requiresApproval) {
      return;
    }
    _catalogDirty = true;
    unawaited(syncCatalog());
  }

  // ---------------------------------------------------------------------------
  // Directory listing
  // ---------------------------------------------------------------------------

  /// Load the first page of the directory. Resets existing results.
  ///
  /// ADR-035 Phase 2: passing [country] and/or [cityId] activates the
  /// location filter. Both default to keeping the current filter values
  /// so a search-only refresh does not silently drop them; pass
  /// `clearLocationFilter: true` to wipe both at once.
  Future<void> loadDirectory({
    String? search,
    String? country,
    int? cityId,
    bool clearLocationFilter = false,
  }) async {
    _profiles = [];
    _offset = 0;
    _hasMore = true;
    _listError = null;
    _searchQuery = (search != null && search.trim().isNotEmpty)
        ? search.trim()
        : null;
    if (clearLocationFilter) {
      _filterCountry = null;
      _filterCityId = null;
    } else {
      if (country != null) {
        final trimmed = country.trim().toUpperCase();
        _filterCountry = trimmed.isEmpty ? null : trimmed;
      }
      if (cityId != null) {
        // 0 / negative is the explicit "drop city filter" sentinel; the
        // caller can keep country alone by passing `cityId: 0`.
        _filterCityId = cityId > 0 ? cityId : null;
      }
    }
    await _fetchNextPage();
  }

  /// Load the next page (infinite scroll).
  Future<void> loadMoreDirectory() async {
    if (_listLoading || !_hasMore) return;
    await _fetchNextPage();
  }

  Future<void> _fetchNextPage() async {
    _listLoading = true;
    _listError = null;
    notifyListeners();

    try {
      final batch = await _ffi.hubDirectoryList(
        limit: _kPageSize,
        offset: _offset,
        search: _searchQuery,
        country: _filterCountry,
        cityId: _filterCityId,
      );
      final ownNodeId = _config?.nodeId;
      final rawCount = batch.length;
      final newProfiles = batch
          .map(HubProfile.fromFrb)
          .where((p) => p.nodeId != ownNodeId)
          .toList();
      _profiles.addAll(newProfiles);
      // Offset and hasMore are based on the raw (server-side) count so that
      // filtering our own profile does not cause premature pagination stop.
      _offset += rawCount;
      _hasMore = rawCount == _kPageSize;
    } catch (e) {
      _listError = e.toString();
      debugPrint('HubDirectoryProvider _fetchNextPage error: $e');
    } finally {
      _listLoading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Follow / unfollow
  // ---------------------------------------------------------------------------

  /// Register silently to obtain a write_token. No visibility flag is sent:
  /// a brand-new profile takes the hub's defaults (unlisted, approval
  /// required), an existing one keeps the owner's settings. This allows
  /// following other libraries without being listed.
  Future<bool> _ensureSilentRegistration() async {
    try {
      final libraryUuid = await _authService.getOrCreateLibraryUuid();
      final prefs = await SharedPreferences.getInstance();
      final libraryName =
          prefs.getString('libraryName') ??
          TranslationService.translateByLocale(
            prefs.getString('languageCode') ?? 'en',
            'my_library_title',
          );
      final bookCount = await _ffi.countBooks();

      String? x25519Key;
      try {
        x25519Key = await _ffi.getLocalX25519PublicKey();
      } catch (_) {}

      final deviceModel = await _deviceService.getDeviceModel();
      final deviceFingerprint = await _deviceService.getDeviceFingerprint();
      final appVersion = await _deviceService.getAppVersion();

      final relay = await _getRelayCredentials();
      final loc = await _currentLocationForRegister();

      // No visibility flag: after a purge (hub switch, 401 recovery) the
      // hub still holds the owner's settings, and sending defaults here
      // used to unlist a published library on its way back.
      return await register(
        nodeId: libraryUuid,
        displayName: libraryName,
        bookCount: bookCount,
        acceptFrom: 'everyone',
        // Silent re-registration must not blank the city: a user who set
        // it via Settings before a config-purge / Keychain recovery would
        // otherwise lose it on the next silent re-register.
        locationCountry: loc.country,
        locationCityId: loc.cityId,
        x25519PublicKey: x25519Key,
        deviceModel: deviceModel,
        deviceFingerprint: deviceFingerprint,
        appVersion: appVersion,
        relayUrl: relay.relayUrl,
        relayMailboxId: relay.mailboxId,
        relayWriteToken: relay.writeToken,
      );
    } catch (e) {
      debugPrint('HubDirectoryProvider _ensureSilentRegistration error: $e');
      return false;
    }
  }

  /// Auto-register (silently, without any visibility flag) if not yet
  /// registered. Enables catalog push for known peers without public listing.
  /// Skips silently when in 401 cooldown to avoid hammering the hub.
  Future<bool> ensureRegistered() async {
    if (isRegistered) return true;
    // Opening a screen is not a choice: only a consent registers.
    if (!await onlineServicesAllowed()) return false;
    if (_isIn401Cooldown) {
      debugPrint('HubDirectory: ensureRegistered skipped (401 cooldown)');
      return false;
    }
    final ok = await _ensureSilentRegistration();
    if (ok) await loadConfig();
    return ok;
  }

  /// Enable the hub directory feature AND publish the library publicly.
  ///
  /// Designed for the "Appear in the directory" CTA banner in the Discover
  /// tab, where a browsing user can opt in without going through Settings.
  ///
  /// Steps (atomic from the user's perspective):
  ///  1. [setHubEnabled](true) - unlocks hub features locally.
  ///  2. Register on the hub with `isListed: true` (re-uses 401 recovery).
  ///  3. Publish relay credentials so followers can reach us.
  ///  4. Push the ISBN catalog so new followers see books immediately.
  ///  5. Subscribe to the relay nudge stream for real-time updates.
  ///
  /// Returns `true` when the hub register succeeded. Catalog push + relay
  /// publish happen best-effort on success (same pattern as
  /// [initAndSyncCatalog]) - they retry automatically via the existing
  /// sync cycle if they fail.
  Future<bool> enableAndPublish({
    required String displayName,
    String? locationCountry,
  }) async {
    // Publishing carries a visibility setting, which always reaches the
    // hub (see [register]); the consent is therefore checked here.
    if (!await onlineServicesAllowed()) return false;
    // Flip the local flag first so even if register() hits the network
    // cooldown, the UI reflects the user's intent immediately.
    await setHubEnabled(true);

    final nodeId =
        _config?.nodeId ?? await _authService.getOrCreateLibraryUuid();
    final bookCount = await _ffi.countBooks();

    String? x25519PublicKey;
    try {
      x25519PublicKey = await _ffi.getLocalX25519PublicKey();
    } catch (_) {}

    // A library published from an installation that was silent until now
    // has no relay mailbox yet.
    var relay = await _getRelayCredentials();
    if (relay.relayUrl == null && await _ensureLocalRelaySetup()) {
      relay = await _getRelayCredentials();
    }
    final deviceModel = await _deviceService.getDeviceModel();
    final deviceFingerprint = await _deviceService.getDeviceFingerprint();
    final appVersion = await _deviceService.getAppVersion();

    final trimmedCountry = locationCountry?.trim();

    // Privacy-first defaults for a FIRST publication (no existing config):
    //   - requiresApproval = true   → catalog access is opt-in per follower
    //   - allowBorrowing   = false  → no unsolicited physical-loan requests
    // If the user has already configured the library (e.g. from Settings),
    // preserve their choice instead of forcing the defaults back on.
    final requiresApproval = _config?.requiresApproval ?? true;
    final allowBorrowing = _config?.allowBorrowing ?? false;

    final loc = await _currentLocationForRegister();
    final ok = await register(
      nodeId: nodeId,
      displayName: displayName,
      bookCount: bookCount,
      isListed: true,
      requiresApproval: requiresApproval,
      acceptFrom: _config?.acceptFrom ?? 'everyone',
      allowBorrowing: allowBorrowing,
      // Caller's [locationCountry] wins (publish flow may declare a fresh
      // country); fall back to the country derived from the local city
      // when the caller did not specify one.
      locationCountry: (trimmedCountry != null && trimmedCountry.isNotEmpty)
          ? trimmedCountry
          : loc.country,
      // Re-assert local cityId so publishing the library does not blank a
      // city that the user already picked from Settings.
      locationCityId: loc.cityId,
      x25519PublicKey: x25519PublicKey,
      website: _websiteUrl.isNotEmpty ? _websiteUrl : null,
      deviceModel: deviceModel,
      deviceFingerprint: deviceFingerprint,
      appVersion: appVersion,
      relayUrl: relay.relayUrl,
      relayMailboxId: relay.mailboxId,
      relayWriteToken: relay.writeToken,
    );

    if (ok) {
      if (relay.relayUrl != null) _relayPublished = true;
      // Push the catalog so new followers can browse immediately.
      // Await so the CTA loading indicator stays visible until the
      // library is fully discoverable.
      await syncCatalog();
      // Subscribe to relay nudges for real-time follow/borrow events.
      _subscribeNudgeStream();
    }
    return ok;
  }

  /// Returns the locally stored recovery code for display in settings.
  Future<String?> getRecoveryCode() async {
    return await _ffi.hubDirectoryGetRecoveryCode();
  }

  /// Formats a raw 12-char recovery code as XXXX-XXXX-XXXX for display.
  static String formatRecoveryCode(String code) {
    final clean = code.replaceAll(RegExp(r'[\s\-]'), '').toUpperCase();
    if (clean.length != 12) return clean;
    return '${clean.substring(0, 4)}-${clean.substring(4, 8)}-${clean.substring(8, 12)}';
  }

  // NOTE: the manual "reclaim with recovery code" flow was removed with its
  // UI (the code is internal-only now); recovery via the stored code lives in
  // the automatic 401 self-heal above.

  /// Follow (or request to follow) a library identified by [nodeId].
  /// Updates the following list on success.
  ///
  /// Following is a network action (ADR-073 D2): the screen asks the
  /// question first, and without a consent this sends nothing and returns
  /// false. The automatic follow of a paired peer passes [userGesture]
  /// false: it only runs once the consent exists.
  Future<bool> follow(String nodeId, {bool userGesture = true}) async =>
      (await _follow(nodeId, userGesture: userGesture)).ok;

  /// [follow], with the error of this very call next to its outcome:
  /// [_actionError] is shared with the other actions and may have been
  /// rewritten by the time a caller reads it.
  Future<({bool ok, String? error})> _follow(
    String nodeId, {
    required bool userGesture,
  }) async {
    _busyNodes.add(nodeId);
    _actionError = null;
    notifyListeners();

    try {
      // The consent, then what startup would have done (relay mailbox,
      // catalog), not the bare registration below.
      if (userGesture) {
        if (!await onlineServicesAllowed()) return (ok: false, error: null);
        await startOnlineServices(maxWait: kInvitationConsentMaxWait);
      }
      // Auto-register silently if not yet registered
      if (_config == null) {
        final ok = await _ensureSilentRegistration();
        if (!ok) {
          _actionError = 'Registration failed';
          return (ok: false, error: _actionError);
        }
      }

      final result = await _ffi.hubDirectoryFollow(nodeId);
      if (result != null) {
        await loadFollowing();
        return (ok: true, error: null);
      }
      _actionError = 'Follow request failed';
      debugPrint('HubDirectoryProvider follow: result was null for $nodeId');
      return (ok: false, error: 'Follow request failed');
    } catch (e) {
      final error = e.toString();
      _actionError = error;
      debugPrint('HubDirectoryProvider follow error: $e');
      return (ok: false, error: error);
    } finally {
      _busyNodes.remove(nodeId);
      notifyListeners();
    }
  }

  /// Unfollow a library identified by [nodeId].
  Future<bool> unfollow(String nodeId) async {
    _busyNodes.add(nodeId);
    _actionError = null;
    notifyListeners();

    try {
      final ok = await _ffi.hubDirectoryUnfollow(nodeId);
      if (ok) await loadFollowing();
      return ok;
    } catch (e) {
      _actionError = e.toString();
      debugPrint('HubDirectoryProvider unfollow error: $e');
      return false;
    } finally {
      _busyNodes.remove(nodeId);
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Follow relationships
  // ---------------------------------------------------------------------------

  Future<void> loadFollowing() async {
    try {
      final raw = await _ffi.hubDirectoryListFollowing();
      _following = raw.map(HubFollow.fromFrb).toList();
      _syncKnownFollowNames();
      debugPrint('[CONTACT-READ] loadFollowing: ${_following.length} follows');
      for (final f in _following) {
        debugPrint(
          '[CONTACT-READ]   follow id=${f.id} node=${f.followedNodeId.substring(0, 8)}... '
          'contact=${f.encryptedContact != null ? "${f.encryptedContact!.length}ch" : "null"}',
        );
      }
      _resolveNames(_following.map((f) => f.followedNodeId).toList());
    } catch (e) {
      debugPrint('HubDirectoryProvider loadFollowing error: $e');
    }
    notifyListeners();
  }

  /// Reloads the followers list. Returns false when the hub could not be
  /// read, in which case the list is left as it was.
  ///
  /// A reader that stopped following is noticed by the Rust side on this
  /// same call, which records the departure and rotates the catalog key
  /// before the next encrypted push (ADR-072 D4).
  Future<bool> loadFollowers() async {
    try {
      final raw = await _ffi.hubDirectoryListFollowers();
      _followers = raw.map(HubFollow.fromFrb).toList();
      _resolveNames(_followers.map((f) => f.followerNodeId).toList());
      _followersReadError = null;
    } catch (e) {
      debugPrint('HubDirectoryProvider loadFollowers error: $e');
      _followersReadError = e.toString();
      notifyListeners();
      return false;
    }
    notifyListeners();
    return true;
  }

  /// Why the last [loadFollowers] failed, null after one that succeeded.
  String? _followersReadError;

  /// Load pending incoming follow requests (badge count).
  Future<void> loadPendingRequests() async {
    try {
      final raw = await _ffi.hubDirectoryPendingRequests();
      _pendingRequests = raw.map(HubFollow.fromFrb).toList();
      _resolveNames(_pendingRequests.map((f) => f.followerNodeId).toList());
    } catch (e) {
      debugPrint('HubDirectoryProvider loadPendingRequests error: $e');
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Paired-peer follow reconciliation (ADR-053)
  // ---------------------------------------------------------------------------

  /// Guard against overlapping reconciliation runs (startup + nudge bursts).
  bool _reconcilingFollows = false;

  /// nodeIds an auto-follow was already sent for in this session, so a peer
  /// that has not approved yet is not re-requested on every nudge.
  final Set<String> _autoFollowRequested = {};

  /// nodeIds the hub answered "not found" to in this session: paired peers
  /// whose row still carries the relay credentials of a registration they
  /// have since withdrawn. Not asked again, so the hub is not handed the id
  /// of a library that left it on every trigger.
  final Set<String> _autoFollowUnknownToHub = {};

  /// ADR-053: materialize P2P pairings as mutual hub follows.
  ///
  /// A paired peer already holds far stronger privileges than a follower
  /// (live catalog sync, loans, E2EE messaging), yet the hub's catalog
  /// endpoint only understands follows: when either side publishes in the
  /// public directory with requires_approval, the other side's offline
  /// hub-catalog fallback dies with a 403. This reconciliation:
  ///   1. follows every accepted paired peer not already followed, as long
  ///      as something shows that peer is registered on the hub,
  ///   2. approves pending incoming follow requests from accepted paired
  ///      peers, attaching the sealed contact blob like a manual approval.
  ///
  /// A peer may have declined the hub and paired over the local network
  /// only (ADR-073). A follow names its target, so sending one would hand
  /// the hub the library id of a device that never agreed to talk to it.
  /// Step 1 therefore needs a sign obtained without naming the peer: relay
  /// credentials on its local row (a registered peer hands them over at
  /// the handshake, and a local sync refreshes them), or a follow of ours
  /// coming from it, which can only exist through the hub.
  /// Runs at startup, after accepting a pairing, and on relay nudges;
  /// no-ops quickly when there is nothing to do.
  ///
  /// [refreshLists] - when true (default), re-fetches the following and
  /// pending lists from the hub before reconciling. Pass false only when the
  /// caller just refreshed them itself (the nudge handler does), to avoid
  /// duplicate GETs on every nudge.
  Future<void> reconcilePairedPeerFollows({bool refreshLists = true}) async {
    if (_reconcilingFollows) return;
    if (!isRegistered) return;
    if (!await onlineServicesAllowed()) return;
    final api = _apiService;
    if (api == null) return;

    _reconcilingFollows = true;
    try {
      final paired = await _tryAcceptedPairedPeers(api);
      if (paired == null) return;
      final knownPaired = paired.uuids;
      // The contact card is sealed per audience, and "paired peers" is one of
      // them: when the set of pairings moves (or on the first pass of this
      // launch), the projection on the hub must follow.
      if (!setEquals(knownPaired, _contactProjectedPaired) &&
          await syncContactToFollowers(pairedUuids: knownPaired)) {
        // Only after success: a failed push is retried by the next trigger.
        _contactProjectedPaired = knownPaired;
      }
      final pairedUuids = knownPaired;
      if (pairedUuids.isEmpty) return;

      if (refreshLists) {
        await Future.wait([loadFollowing(), loadPendingRequests()]);
      }

      // 1. Outgoing: follow paired peers we do not follow yet, and only
      // those known to be on the hub (ADR-073).
      final followed = _following.map((f) => f.followedNodeId).toSet();
      final unfollowed = pairedUuids.difference(followed);
      // Peers the relay sign does not settle: none on their row, or one the
      // hub contradicted.
      final unsettled = unfollowed
          .where(
            (uuid) =>
                !paired.advertisingRelay.contains(uuid) ||
                _autoFollowUnknownToHub.contains(uuid),
          )
          .toSet();
      final followingUs = await _pairedPeersFollowingUs(
        unsettled,
        readFollowers: refreshLists,
      );
      for (final uuid in unfollowed) {
        final asksThroughHub = followingUs.contains(uuid);
        if (!asksThroughHub && !paired.advertisingRelay.contains(uuid)) {
          continue;
        }
        // The hub answered that this library is not registered: its relay
        // credentials are stale. Only a follow coming from it says otherwise.
        if (!asksThroughHub && _autoFollowUnknownToHub.contains(uuid)) continue;
        if (!_autoFollowRequested.add(uuid)) continue;
        debugPrint('[ADR-053] auto-follow paired peer $uuid');
        final outcome = await _follow(uuid, userGesture: false);
        if (outcome.ok) {
          _autoFollowUnknownToHub.remove(uuid);
          continue;
        }
        // Transient failure (hub down, network): allow the next trigger
        // (nudge or startup) to retry instead of blocking until restart.
        _autoFollowRequested.remove(uuid);
        if (_isHubNotFound(outcome.error)) _autoFollowUnknownToHub.add(uuid);
        debugPrint(
          '[ADR-053] auto-follow failed for $uuid '
          '(${outcome.error ?? "unknown"})',
        );
      }

      // 2. Incoming: approve pending requests from paired peers. The pending
      // list was refreshed above (or by the nudge handler); our own outgoing
      // follows in step 1 cannot have changed it.
      final fromPaired = _pendingRequests
          .where((f) => pairedUuids.contains(f.followerNodeId))
          .toList();
      for (final req in fromPaired) {
        final blob = await contactBlobForApproval(
          req,
          pairedUuids: pairedUuids,
        );
        debugPrint(
          '[ADR-053] auto-approve follow ${req.id} from paired peer '
          '${req.followerNodeId}',
        );
        await resolveFollow(
          req.id,
          'approve',
          encryptedContact: blob,
          ownerGesture: false,
        );
      }
    } catch (e) {
      debugPrint('[ADR-053] reconcilePairedPeerFollows error: $e');
    } finally {
      _reconcilingFollows = false;
    }
  }

  /// Among [candidates] (paired peers not followed yet that the relay sign
  /// does not settle), those holding or requesting a follow of this
  /// library. See [reconcilePairedPeerFollows].
  ///
  /// A pending request counts as it stands: both callers just read that
  /// list. An active follow only counts when the followers were re-read
  /// here ([readFollowers], a read that names nobody but ourselves): a
  /// list kept from an earlier read may still hold a library that has
  /// left the hub since, and would send its id there on every nudge.
  Future<Set<String>> _pairedPeersFollowingUs(
    Set<String> candidates, {
    required bool readFollowers,
  }) async {
    if (candidates.isEmpty) return const {};
    final found = _pendingRequests
        .map((f) => f.followerNodeId)
        .where(candidates.contains)
        .toSet();
    if (found.length == candidates.length) return found;
    // A failed read proves nothing: the follow waits for the next trigger.
    if (!readFollowers || !await loadFollowers()) return found;
    found.addAll(
      _followers.map((f) => f.followerNodeId).where(candidates.contains),
    );
    return found;
  }

  /// Whether [error] is the hub answering that a library does not exist.
  /// The text is the core's rendering of a hub status ("Hub error 404: ...").
  static bool _isHubNotFound(String? error) =>
      error != null && error.contains('Hub error 404');

  /// Ends a pairing (ADR-053 follow-up).
  ///
  /// The Rust side deletes the local peers row and revokes, fire-and-forget,
  /// the hub follow that materialised the pairing. This keeps the provider's
  /// view in step without waiting for the hub: the followed entry disappears
  /// at once, the auto-follow is re-armed so a later re-pairing in the same
  /// session follows again, and the contact card projection drops the
  /// ex-peer. Returns false, changing nothing, when the deletion is refused.
  Future<bool> removePairing({
    required int peerId,
    required String nodeId,
  }) async {
    final api = _apiService;
    if (api == null) return false;
    try {
      final res = await api.deletePeer(peerId);
      final status = res.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        debugPrint('[ADR-053] removePairing refused for peer $peerId: $status');
        return false;
      }
    } catch (e) {
      debugPrint('[ADR-053] removePairing failed for peer $peerId: $e');
      return false;
    }
    _autoFollowRequested.remove(nodeId);
    _autoFollowUnknownToHub.remove(nodeId);
    _following.removeWhere((f) => f.followedNodeId == nodeId);
    notifyListeners();
    // The Rust side took the ex-peer off the catalog readers list and
    // withdrew its wrap; the next push rotates the key (ADR-072 D4).
    markCatalogDirty();
    // The lists already loaded are reused on purpose: a refresh right now
    // could still see the follow the hub is about to drop.
    await reconcilePairedPeerFollows(refreshLists: false);
    return true;
  }

  /// After the owner accepted a pairing request: the mutual follow of
  /// ADR-053, and a push, so a library let back in while its follow stayed
  /// active gets its wrap of the catalog key (ADR-072 D4) without waiting
  /// for a book change.
  Future<void> pairingAccepted() async {
    markCatalogDirty();
    await reconcilePairedPeerFollows();
  }

  /// A row appeared in the local peers table, whatever its status: a
  /// pairing the owner started, a request accepted without asking, a
  /// pending one. Cover photos are encrypted only while every row matches
  /// a reader on a recent enough build (ADR-077 D5), and that is decided
  /// at a push: without this one, the new peer would be handed encrypted
  /// covers until a book changes. Nothing to decide again under a clear
  /// catalog, whose covers are clear.
  ///
  /// A push under way may have read the peers before this row, and clears
  /// the mark when it ends: the mark is set again once it has ended.
  void peerRowAppeared() {
    if (_lastCatalogPushMode != CatalogPushMode.encrypted) return;
    markCatalogDirty();
    final underWay = _catalogSyncRunning;
    if (underWay == null) return;
    unawaited(
      underWay.then(
        (_) => markCatalogDirty(),
        onError: (_) => markCatalogDirty(),
      ),
    );
  }

  /// Library uuids of accepted paired peers, excluding self and placeholder
  /// ids (peer rows created before the uuid handshake completed).
  /// Whether [nodeId] is also a P2P-paired peer.
  ///
  /// A paired peer publishes its `library_uuid` as its hub node id, so the two
  /// identities compare directly. Used to decide whether a message may offer
  /// something in return: between paired libraries a loan is an exchange,
  /// while a public directory library is not necessarily in that relationship.
  Future<bool> isPairedPeer(String nodeId) async {
    final api = _apiService;
    if (api == null || nodeId.isEmpty) return false;
    final uuids = await _acceptedPairedPeerUuids(api);
    return uuids.contains(nodeId);
  }

  /// Address of the accepted paired peer that publishes [nodeId] on the hub,
  /// null when that library is not one.
  ///
  /// A borrow request for a paired peer goes to this address, through the
  /// peer loan flow: that flow records the loan on both devices, while a
  /// request left on the hub (ADR-018) only ever changes a status there.
  ///
  /// Throws when the peers could not be read: answering "not paired" then
  /// would send a paired peer's request to the hub without a word.
  Future<String?> pairedPeerUrl(String nodeId) async {
    final api = _apiService;
    if (api == null || nodeId.isEmpty) return null;
    final paired = await _tryAcceptedPairedPeers(api, strict: true);
    if (paired == null) throw StateError('Paired peers could not be read');
    return paired.urls[nodeId];
  }

  Future<Set<String>> _acceptedPairedPeerUuids(ApiService api) async =>
      await _tryAcceptedPairedPeerUuids(api) ?? <String>{};

  /// Same as [_acceptedPairedPeerUuids], but null when the peers could not be
  /// read. Callers that withdraw something from non-members (the contact
  /// projection) must not mistake a failed read for "no pairing at all".
  Future<Set<String>?> _tryAcceptedPairedPeerUuids(ApiService api) async =>
      (await _tryAcceptedPairedPeers(api))?.uuids;

  /// The accepted paired peers, and among them those whose local row
  /// carries relay credentials. Null when the peers could not be read.
  ///
  /// With [strict], a failed read comes back as null; without it, as no
  /// peers at all.
  ///
  /// A relay mailbox only exists on a device that chose the online services
  /// (ADR-073), so credentials for a mailbox on our hub show, without
  /// asking the hub anything, that this peer agreed to talk to it. They may
  /// outlive a registration withdrawn since: the hub's "not found" then
  /// stops the follow for the session.
  Future<
    ({
      Set<String> uuids,
      Set<String> advertisingRelay,
      Map<String, String> urls,
    })?
  >
  _tryAcceptedPairedPeers(ApiService api, {bool strict = false}) async {
    final uuids = <String>{};
    // Address of each peer, as its local row stores it (possibly relay://).
    final urls = <String, String>{};
    final advertisingRelay = <String>{};
    final ourHub = _normalizedHubUrl(_ffi.hubEffectiveUrl());
    try {
      // The plain read turns a failure into an empty list, which reads as
      // "no pairing at all". Only the strict one lets a failure show.
      final res = strict ? await api.getPeersStrict() : await api.getPeers();
      final data = res.data;
      final list = (data is Map ? data['data'] : data) as List? ?? const [];
      for (final raw in list) {
        if (raw is! Map) continue;
        final status = raw['connection_status'] as String? ?? 'accepted';
        if (status != 'accepted') continue;
        final uuid = raw['library_uuid'] as String?;
        if (uuid == null || uuid.isEmpty) continue;
        if (FfiService.isPlaceholderNodeId(uuid)) continue;
        if (uuid == _config?.nodeId) continue;
        uuids.add(uuid);
        final url = raw['url'];
        if (_isNonEmptyString(url)) urls[uuid] = url as String;
        // A mailbox on another hub says nothing about ours.
        final theirHub = _normalizedHubUrl(raw['relay_url']);
        if (ourHub != null &&
            theirHub == ourHub &&
            _isNonEmptyString(raw['mailbox_id']) &&
            _isNonEmptyString(raw['relay_write_token'])) {
          advertisingRelay.add(uuid);
        }
      }
    } catch (e) {
      debugPrint('[ADR-053] getPeers failed during reconcile: $e');
      return null;
    }
    return (uuids: uuids, advertisingRelay: advertisingRelay, urls: urls);
  }

  static bool _isNonEmptyString(Object? value) =>
      value is String && value.isNotEmpty;

  /// A hub address in the form two of them compare in: no trailing slash,
  /// lower case. Null when there is none.
  static String? _normalizedHubUrl(Object? url) {
    if (url is! String) return null;
    final trimmed = url.trim().replaceFirst(RegExp(r'/+$'), '').toLowerCase();
    return trimmed.isEmpty ? null : trimmed;
  }

  // ---------------------------------------------------------------------------
  // Incoming request resolution
  // ---------------------------------------------------------------------------

  /// Approve or reject an incoming follow request.
  ///
  /// [resolution]: "approve", "reject", or "block"
  /// Approve or reject an incoming follow request.
  ///
  /// [resolution]: "approve", "reject", or "block"
  /// [encryptedContact]: optional sealed blob to attach when approving
  /// [ownerGesture]: false for the paired-peer auto-approval (ADR-053)
  Future<bool> resolveFollow(
    int followId,
    String resolution, {
    String? encryptedContact,
    required bool ownerGesture,
  }) async {
    final key = _resolveFollowKey(followId);
    _busyNodes.add(key);
    _actionError = null;
    notifyListeners();

    try {
      // The follower's node id and key let the Rust side put it on the
      // catalog readers list and wrap the catalog key for it (ADR-072 D3);
      // a library pushing in clear holds no key and sends no wrap.
      // Welcoming a reader is a network action: without a consent the
      // dialog comes first, and nothing is sent until it is accepted.
      if (ownerGesture &&
          resolution == 'approve' &&
          !await onlineServicesAllowed()) {
        return false;
      }
      final request = _pendingRequests
          .where((f) => f.id == followId)
          .firstOrNull;
      final result = await _ffi.hubDirectoryResolveFollow(
        followId,
        resolution,
        encryptedContact: encryptedContact,
        followerX25519PublicKey: request?.followerX25519PublicKey,
        followerNodeId: request?.followerNodeId,
        ownerGesture: ownerGesture,
      );
      if (result != null) {
        // Welcoming a reader leaves no trace on the device: without this
        // record, an owner who later leaves the directory would be judged
        // silent and the reader's copy of the catalog would freeze.
        // Not when the owner withdrew while the approval was on its way:
        // the yes would undo the withdrawal behind their back.
        final stillRegistered =
            await _onlineServices.choice() != OnlineServicesChoice.withdrawn;
        // Read last, with no gap before the call: a withdrawal that just
        // started has not written its choice yet.
        if (ownerGesture &&
            resolution == 'approve' &&
            stillRegistered &&
            _withdrawalRun == null) {
          await recordOnlineServicesGrant();
        }
        // Refresh pending list and followers after resolution.
        await Future.wait([loadPendingRequests(), loadFollowers()]);
        if (resolution == 'approve' &&
            _lastCatalogPushMode == CatalogPushMode.encrypted) {
          // A new reader may not read an encrypted catalog (D8): re-decide
          // now rather than at the next launch. No debounce timer here, the
          // keyed digest makes an unchanged decision a local skip.
          _catalogDirty = true;
          unawaited(syncCatalog());
        }
        return true;
      }
      return false;
    } catch (e) {
      _actionError = e.toString();
      debugPrint('HubDirectoryProvider resolveFollow error: $e');
      return false;
    } finally {
      _busyNodes.remove(key);
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Catalog sync
  // ---------------------------------------------------------------------------

  /// Mark the catalog as needing a push to the hub.
  /// Call this after a book is added or deleted.
  /// Automatically triggers a debounced push (5s) so followers see
  /// the updated catalog without waiting for an app resume cycle.
  void markCatalogDirty() {
    _catalogDirty = true;
    _catalogSyncDebounce?.cancel();
    _catalogSyncDebounce = Timer(const Duration(seconds: 5), () {
      syncCatalogIfDirty();
    });
  }

  /// Mode of the last successful catalog push, null before the first one.
  CatalogPushMode? get lastCatalogPushMode => _lastCatalogPushMode;
  CatalogPushMode? _lastCatalogPushMode;

  /// Push the full ISBN catalog to the hub, in clear or encrypted
  /// (ADR-072 D8: encrypted only when every current reader can open it).
  /// Returns the number of ISBNs pushed, or -1 on error.
  ///
  /// Pushes never overlap: two in flight would upload the covers twice and,
  /// around a rotation, could land the wraps of one key after the catalog
  /// encrypted under the next. A call made while one runs queues a single
  /// rerun, shared by further calls, which reads the latest state anyway.
  Future<int> syncCatalog() {
    final queued = _catalogSyncQueued;
    if (queued != null) return queued;
    final running = _catalogSyncRunning;
    if (running == null) return _startCatalogSync();
    final rerun = running.then((_) {
      _catalogSyncQueued = null;
      return _startCatalogSync();
    });
    _catalogSyncQueued = rerun;
    return rerun;
  }

  Future<int>? _catalogSyncRunning;
  Future<int>? _catalogSyncQueued;

  Future<int> _startCatalogSync() {
    final run = _syncCatalogOnce();
    _catalogSyncRunning = run;
    unawaited(
      run.whenComplete(() {
        if (identical(_catalogSyncRunning, run)) _catalogSyncRunning = null;
      }),
    );
    return run;
  }

  Future<int> _syncCatalogOnce() async {
    if (!isRegistered) return 0;
    // -1, not 0: nothing was pushed, the catalog stays dirty for the day
    // the user chooses the online services.
    if (!await onlineServicesAllowed()) return -1;
    try {
      var mode = await _decideCatalogPush();
      if (mode == null &&
          await _registerAgainAfterRefusal(_followersReadError)) {
        // The followers could not be read because the hub no longer knows
        // this library's token: registered again, they can.
        mode = await _decideCatalogPush();
      }
      if (mode == null) {
        // Readers the owner cannot see: neither a clear push, which would
        // show a private catalog to the hub, nor an encrypted one that
        // might lock a reader out. The catalog stays dirty and the next
        // sync asks again.
        debugPrint('HubDirectoryProvider syncCatalog: followers unreadable');
        return -1;
      }
      final decided = mode;
      // An encrypted push first rotates the key when a reader left since it
      // was made, then hands every reader its wrap once the hub confirms it
      // holds the ciphertext, all on the Rust side (D3, D4); a failed
      // hand-out comes back as an error and keeps the catalog dirty, so the
      // next sync contacts the hub and wraps again.
      // Its cover photos go out encrypted only when the decision says every
      // holder of their addresses can open them (ADR-077 D5).
      Future<int> push(CatalogPush push) =>
          push.mode == CatalogPushMode.encrypted
          ? _ffi.hubDirectorySyncCatalogEncrypted(
              encryptCovers: push.encryptsCovers,
            )
          : _ffi.hubDirectorySyncCatalog();
      var pushed = decided;
      var count = await push(pushed);
      if (count < 0 &&
          await _registerAgainAfterRefusal(_ffi.lastCatalogSyncError)) {
        // Decided again rather than replayed: the profile is a new one.
        final again = await _decideCatalogPush();
        if (again == null) return -1;
        pushed = again;
        count = await push(pushed);
      }
      if (count >= 0) {
        _catalogDirty = false;
        _lastCatalogPushMode = pushed.mode;
        await _recordCatalogPush();
      }
      debugPrint(
        'HubDirectoryProvider syncCatalog: pushed $count ISBNs '
        '(${pushed.name})',
      );
      return count;
    } catch (e) {
      debugPrint('HubDirectoryProvider syncCatalog error: $e');
      return -1;
    }
  }

  bool _registeredAgainAfterRefusedPush = false;

  /// A catalog call refused ([cause], the error of a push or of the
  /// followers read) because the hub no longer knows this library's token:
  /// the hub removed the profile (ADR-073 purges one nobody may read after
  /// 30 days of silence) and this installation, having no relay, sent no
  /// profile update at startup that would have registered it again. Once
  /// per run: a refusal that registering does not cure must not loop.
  Future<bool> _registerAgainAfterRefusal(String? cause) async {
    if (_registeredAgainAfterRefusedPush || _isIn401Cooldown) return false;
    if (cause == null || !cause.contains('Hub error 401:')) return false;
    _registeredAgainAfterRefusedPush = true;
    debugPrint('HubDirectory: push refused (401), registering again');
    return _ensureSilentRegistration();
  }

  /// What the next push sends: the catalog clear or encrypted, and under an
  /// encrypted catalog its cover photos clear or encrypted (ADR-077 D5). A
  /// public library needs no followers list; any other reads it fresh. Null
  /// when it cannot be read: the owner cannot see its readers, so nothing
  /// can be decided and nothing is pushed.
  ///
  /// The paired peers are read only for an encrypted catalog. When they
  /// cannot be read, the covers stay clear: a peer this device cannot see
  /// may run a build that does not open an encrypted cover.
  Future<CatalogPush?> _decideCatalogPush() async {
    final config = _config;
    if (config == null) return null;
    if (config.isListed && !config.requiresApproval) {
      return CatalogPush.clear;
    }
    if (!await loadFollowers()) return null;
    final mode = decideCatalogPushMode(
      isListed: config.isListed,
      requiresApproval: config.requiresApproval,
      followers: _followers,
    );
    if (mode == CatalogPushMode.clear) return CatalogPush.clear;
    final peers = await _peerLibraryUuids();
    if (peers == null) return CatalogPush.encryptedWithClearCovers;
    return decideCatalogPush(
      isListed: config.isListed,
      requiresApproval: config.requiresApproval,
      followers: _followers,
      peerLibraryUuids: peers,
    );
  }

  /// The library uuid of every row of the local peers table, pending rows
  /// included, null for a row that has none. Null when the table could not
  /// be read, which must never pass for "no paired peer".
  Future<List<String?>?> _peerLibraryUuids() async {
    final api = _apiService;
    if (api == null) return null;
    try {
      final data = (await api.getPeersStrict()).data;
      final rows = data is Map ? data['data'] : null;
      if (rows is! List) return null;
      return [
        for (final row in rows)
          if (row is Map && row['library_uuid'] is String)
            row['library_uuid'] as String
          else
            null,
      ];
    } catch (e) {
      debugPrint('HubDirectoryProvider: paired peers unreadable: $e');
      return null;
    }
  }

  /// A registration succeeded on this installation: a later token restored
  /// from the Keychain follows a purge, not a reinstall, and the pending
  /// adoption of the hub's visibility flags, if any, is done.
  Future<void> _recordRegisteredOnThisInstall() async {
    await _markRegisteredOnThisInstall();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAdoptHubVisibilityPendingKey);
  }

  /// This installation holds or held a registration of its own. Leaves a
  /// pending adoption alone: the row a Keychain import wrote counts too.
  Future<void> _markRegisteredOnThisInstall() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kRegisteredOnThisInstallKey, true);
  }

  /// Persist the wall-clock time of a successful catalog push so the keep-alive
  /// check ([_isHubCatalogStale]) can re-push before the hub TTL prunes us.
  Future<void> _recordCatalogPush() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      _kLastCatalogPushKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// True when the hub copy of our catalog is going stale and should be
  /// re-pushed even though nothing changed locally. A missing timestamp counts
  /// as stale so the very first lifecycle hook establishes the baseline.
  Future<bool> _isHubCatalogStale() async {
    final prefs = await SharedPreferences.getInstance();
    final lastMs = prefs.getInt(_kLastCatalogPushKey);
    if (lastMs == null) return true;
    final last = DateTime.fromMillisecondsSinceEpoch(lastMs);
    return DateTime.now().difference(last) >= catalogKeepAliveInterval;
  }

  /// Push catalog on lifecycle hooks (startup / app resume).
  ///
  /// Pushes when the local catalog changed since the last push, OR as a
  /// keep-alive when the hub copy is going stale (so a library that never
  /// changes is not pruned by the hub TTL, which would leave the directory
  /// fallback empty for peers that cannot reach us live). Also retries relay
  /// credential publishing if it failed at startup.
  Future<void> syncCatalogIfDirty() async {
    // Push catalog when registered, regardless of isListed.
    // isListed controls discoverability by strangers; catalog push enables
    // browsing by known peers who have the nodeId (via invite link).
    if (_startupUndecided) return initAndSyncCatalog();
    if (_hubRemovalPending) return _settleWithdrawal();
    if (!isRegistered) return;
    if (!await onlineServicesAllowed()) return;

    // Retry relay publish if it failed during startup (network instability).
    // Enforces a cooldown to avoid hammering the hub every 30s.
    if (!_relayPublished) {
      final last = _lastRelayAttempt;
      if (last == null || DateTime.now().difference(last) >= relayCooldown) {
        await ensureRelayPublished();
      }
    }

    // A local change always wins: push immediately and refresh the timestamp.
    if (_catalogDirty) {
      await syncCatalog();
      return;
    }

    // Nothing changed locally: re-push only if the hub copy is going stale.
    // This is not free. The catalog hash short-circuit (ADR-027) lives inside
    // push_catalog, which the FFI sync reaches only AFTER iterating every owned
    // book to upload its local cover, so that short-circuit has never covered
    // the upload loop. The per-run dedup in HubDirectoryService replays an
    // already-uploaded hub URL instead of re-encoding and re-POSTing, but its
    // cache is in-memory and starts empty, so the first keep-alive of an app
    // run still pays one upload per custom cover.
    if (await _isHubCatalogStale()) {
      debugPrint('HubDirectory: catalog stale, keep-alive re-push');
      await syncCatalog();
    }
  }

  // ---------------------------------------------------------------------------
  // Hub borrow requests (ADR-018)
  // ---------------------------------------------------------------------------

  /// Create a borrow request via the hub.
  /// Throws on error so the caller can show the error message.
  Future<bool> createBorrowRequest(
    String lenderNodeId,
    String isbn,
    String bookTitle,
  ) async {
    try {
      await _ffi.hubDirectoryCreateBorrowRequest(lenderNodeId, isbn, bookTitle);
      return true;
    } catch (e) {
      debugPrint('HubDirectoryProvider createBorrowRequest error: $e');
      rethrow;
    }
  }

  /// Load incoming hub borrow requests (as lender).
  Future<void> loadIncomingHubRequests() async {
    try {
      _incomingHubRequests = await _ffi.hubDirectoryIncomingBorrowRequests();
    } catch (e) {
      debugPrint('HubDirectoryProvider loadIncomingHubRequests error: $e');
    }
    notifyListeners();
  }

  /// Called when a read of the outgoing list recorded a loan: a borrowed
  /// book and a notification appeared in the local library (ADR-078 D4).
  /// Wired by the app to refresh what shows them.
  VoidCallback? onLoanRecorded;

  /// Reads the outgoing hub borrow requests (as requester). The core
  /// records, once, the loan of a request that was accepted (ADR-078 D4):
  /// every read of the app goes through here so that a loan recorded by
  /// any of them refreshes the library.
  ///
  /// A read that fails throws and leaves the list as it was: the app now
  /// reads on its own, often before the network is back, and a failure
  /// must not empty what the screen shows.
  Future<List<frb.FrbHubBorrowRequest>> readOutgoingHubRequests() async {
    final rows = await _ffi.hubDirectoryOutgoingBorrowRequestsStrict();
    _outgoingHubRequests = rows;
    if (rows.any((r) => r.loanJustRecorded)) onLoanRecorded?.call();
    notifyListeners();
    return rows;
  }

  /// Load outgoing hub borrow requests (as requester).
  Future<void> loadOutgoingHubRequests() async {
    try {
      await readOutgoingHubRequests();
    } catch (e) {
      debugPrint('HubDirectoryProvider loadOutgoingHubRequests error: $e');
    }
  }

  /// The read the app makes on its own (a nudge, the start, the return to
  /// the foreground) so that an acceptance shows without opening the
  /// requests screen (ADR-078 D4). Only for a registered library that
  /// allowed online services (ADR-073): otherwise nothing is sent.
  ///
  /// Nudges come in bursts: calls made while a read runs share it, so that
  /// an older, slower read never overwrites a newer list.
  Future<void> refreshOutgoingBorrowRequests() =>
      _outgoingRefresh ??= _refreshOutgoingBorrowRequestsOnce().whenComplete(
        () => _outgoingRefresh = null,
      );
  Future<void>? _outgoingRefresh;

  Future<void> _refreshOutgoingBorrowRequestsOnce() async {
    if (!isRegistered) return;
    if (!await onlineServicesAllowed()) return;
    await loadOutgoingHubRequests();
  }

  /// Accepts a hub borrow request and says what the acceptance did, for
  /// this request: the answer is returned, not kept, so that two requests
  /// answered close together never read each other's outcome.
  ///
  /// The two labels are the translated texts the core may use to name the
  /// contact of an accepted loan (ADR-078 D3).
  Future<HubAcceptance> acceptHubBorrowRequest(
    int requestId, {
    String? unnamedLibraryLabel,
    String? directorySuffixLabel,
  }) async {
    final answer = await _resolveHubBorrowRequest(
      requestId,
      'accept',
      unnamedLibraryLabel: unnamedLibraryLabel,
      directorySuffixLabel: directorySuffixLabel,
    );
    if (answer == null) return HubAcceptance.failed;
    if (answer.loanNotRecorded) return HubAcceptance.statusOnly;
    // A loan was recorded: the lent book and its loan show at once.
    onLoanRecorded?.call();
    return HubAcceptance.loanRecorded;
  }

  /// Rejects a hub borrow request.
  Future<bool> rejectHubBorrowRequest(int requestId) async =>
      await _resolveHubBorrowRequest(requestId, 'reject') != null;

  /// Sends the answer to a hub borrow request. Null when it failed, with
  /// the reason in [actionError].
  Future<frb.FrbHubBorrowRequest?> _resolveHubBorrowRequest(
    int requestId,
    String resolution, {
    String? unnamedLibraryLabel,
    String? directorySuffixLabel,
  }) async {
    final key = 'hub_borrow_$requestId';
    _busyNodes.add(key);
    _actionError = null;
    notifyListeners();

    try {
      final answer = await _ffi.hubDirectoryResolveBorrowRequest(
        requestId,
        resolution,
        unnamedLibraryLabel: unnamedLibraryLabel,
        directorySuffixLabel: directorySuffixLabel,
      );
      await loadIncomingHubRequests();
      return answer;
    } catch (e) {
      _actionError = e.toString();
      debugPrint('HubDirectoryProvider resolveHubBorrowRequest error: $e');
      return null;
    } finally {
      _busyNodes.remove(key);
      notifyListeners();
    }
  }

  /// Cancel or dismiss a hub borrow request.
  /// Tries to cancel on the Hub first (pending requests only).
  /// If the Hub rejects (e.g. already accepted), dismisses locally instead.
  Future<bool> cancelHubBorrowRequest(int requestId) async {
    final key = 'hub_borrow_$requestId';
    _busyNodes.add(key);
    _actionError = null;
    notifyListeners();

    try {
      await _ffi.hubDirectoryCancelBorrowRequest(requestId);
      await loadOutgoingHubRequests();
      return true;
    } catch (e) {
      // Hub rejects cancel for non-pending requests - dismiss locally
      debugPrint(
        'HubDirectoryProvider cancelHubBorrowRequest: $e - dismissing locally',
      );
      _dismissedHubRequestIds.add(requestId);
      return true;
    } finally {
      _busyNodes.remove(key);
      notifyListeners();
    }
  }

  /// Dismiss a hub borrow request locally (incoming or outgoing, any status).
  void dismissHubRequest(int requestId) {
    _dismissedHubRequestIds.add(requestId);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // E2EE contact sharing
  // ---------------------------------------------------------------------------

  /// Seal the local contact info for a specific follower.
  /// Returns the base64-encoded sealed blob, or null on error.
  Future<String?> sealContactFor(String recipientX25519Hex) async {
    if (_contactRaw.isEmpty || recipientX25519Hex.isEmpty) return null;
    try {
      return await _ffi.sealBlob(recipientX25519Hex, _contactRaw);
    } catch (e) {
      debugPrint('HubDirectoryProvider sealContactFor error: $e');
      return null;
    }
  }

  /// Decrypt a sealed contact blob received from a followed library.
  Future<String?> openContact(String sealedBase64) async {
    try {
      return await _ffi.openBlob(sealedBase64);
    } catch (e) {
      debugPrint('HubDirectoryProvider openContact error: $e');
      return null;
    }
  }

  /// Paired set the contact projection was last computed against, by
  /// [reconcilePairedPeerFollows]. Null until the first pass of this launch,
  /// so every launch re-projects once (pairings may have moved while the app
  /// was closed).
  Set<String>? _contactProjectedPaired;

  /// Sealed blob to attach when approving [follow], or null when the card is
  /// empty or the follower is outside the chosen audience. Shared by the
  /// ADR-053 auto-approval and the manual approval, so both honor the same
  /// audience.
  Future<String?> contactBlobForApproval(
    HubFollow follow, {
    Set<String>? pairedUuids,
  }) async {
    final key = follow.followerX25519PublicKey;
    if (_contactRaw.isEmpty || key == null || key.isEmpty) return null;
    var paired = pairedUuids;
    if (paired == null) {
      final api = _apiService;
      paired = api == null
          ? <String>{}
          : await _acceptedPairedPeerUuids(api);
    }
    if (!_contactAudience.includes(follow.followerNodeId, paired)) return null;
    return sealContactFor(key);
  }

  /// Projects the contact card onto the hub: seals it for every active
  /// follower in the audience, and withdraws it (empty blob) from those that
  /// still hold one but no longer qualify, including everyone once the card
  /// is emptied. Call after the card, the audience, or the pairings change.
  ///
  /// [pairedUuids] - pass it when the caller has just read the pairings.
  /// When the pairings cannot be read, nothing is pushed: withdrawing on a
  /// failed read would take the card back from every paired peer.
  ///
  /// Returns false when nothing could be pushed (pairings unreadable, hub
  /// unreachable), true otherwise, including when nothing had to change.
  ///
  /// Projections never overlap: each one reads the card and the audience at
  /// its start, so two in flight could land in the wrong order and leave the
  /// hub on a stale choice. A call made while one runs queues a single rerun,
  /// and further calls share that rerun, which reads the latest state anyway.
  Future<bool> syncContactToFollowers({Set<String>? pairedUuids}) {
    final queued = _contactSyncQueued;
    if (queued != null) return queued;
    final running = _contactSyncRunning;
    if (running == null) return _startContactSync(pairedUuids);
    final rerun = running.then((_) {
      _contactSyncQueued = null;
      // The pairings may have moved while waiting: read them again.
      return _startContactSync(null);
    });
    _contactSyncQueued = rerun;
    return rerun;
  }

  Future<bool>? _contactSyncRunning;
  Future<bool>? _contactSyncQueued;

  Future<bool> _startContactSync(Set<String>? pairedUuids) {
    final run = _projectContactOnce(pairedUuids);
    _contactSyncRunning = run;
    unawaited(
      run.whenComplete(() {
        if (identical(_contactSyncRunning, run)) _contactSyncRunning = null;
      }),
    );
    return run;
  }

  Future<bool> _projectContactOnce(Set<String>? pairedUuids) async {
    try {
      var paired = pairedUuids;
      if (paired == null) {
        final api = _apiService;
        paired = api == null ? <String>{} : await _tryAcceptedPairedPeerUuids(api);
      }
      if (paired == null) {
        debugPrint('[CONTACT-SYNC] skip: pairings unreadable');
        return false;
      }
      final followersList = await _ffi.hubDirectoryListFollowers();
      final plan = planContactSync(
        followers: followersList.map(HubFollow.fromFrb).toList(),
        pairedUuids: paired,
        audience: _contactAudience,
        hasCard: _contactRaw.isNotEmpty,
      );
      if (plan.isEmpty) {
        debugPrint('[CONTACT-SYNC] nothing to change');
        return true;
      }

      final followIds = <int>[];
      final blobs = <String>[];
      for (final f in plan.seal) {
        final blob = await sealContactFor(f.followerX25519PublicKey!);
        if (blob == null) continue;
        followIds.add(f.id);
        blobs.add(blob);
      }
      for (final f in plan.clear) {
        followIds.add(f.id);
        blobs.add('');
      }
      if (followIds.isEmpty) return true;

      debugPrint(
        '[CONTACT-SYNC] pushing ${blobs.where((b) => b.isNotEmpty).length} '
        'sealed, ${plan.clear.length} withdrawn',
      );
      await _ffi.hubDirectorySyncContacts(followIds, blobs);
      return true;
    } catch (e) {
      debugPrint('[CONTACT-SYNC] ERROR: $e');
      return false;
    }
  }

  /// Decrypted contact card of the followed library [nodeId], or null when
  /// there is none (no active follow, empty or withdrawn blob, undecryptable).
  ///
  /// Not gated on the directory switch: the card is a library attribute, and
  /// a paired peer delivers it through the follow that ADR-053 establishes
  /// regardless of listing.
  Future<ContactCard?> loadContactCardFor(String nodeId) async {
    final blob = followFor(nodeId)?.encryptedContact;
    if (blob == null || blob.isEmpty) return null;
    final plaintext = await openContact(blob);
    if (plaintext == null) return null;
    // Legacy free-text blobs decode to a note (ADR-067 D2).
    return ContactCard.decode(plaintext);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Returns the follow status for [nodeId] from the local cache, or null.
  String? followStatusFor(String nodeId) {
    try {
      return _following.firstWhere((f) => f.followedNodeId == nodeId).status;
    } catch (_) {
      return null;
    }
  }

  /// Returns the HubFollow for [nodeId] from the local cache, or null.
  HubFollow? followFor(String nodeId) {
    try {
      return _following.firstWhere((f) => f.followedNodeId == nodeId);
    } catch (_) {
      return null;
    }
  }

  /// True when [nodeId] has an incoming pending follow request to us
  /// (= this library is waiting for our approval). Used by the Discover
  /// tab to surface a "wants to follow you" marker on their card.
  bool hasIncomingFollowRequestFrom(String nodeId) {
    return _pendingRequests.any((f) => f.followerNodeId == nodeId);
  }

  /// Resolves a node ID to a display name.
  /// Priority: user custom name > name cache > directory profiles > name
  /// kept on the device for a followed library (the hub may be out of reach).
  String? displayNameFor(String nodeId) {
    final custom = _customFollowNames[nodeId];
    if (custom != null) return custom;
    final cached = _nameCache[nodeId];
    if (cached != null) return cached;
    for (final p in _profiles) {
      if (p.nodeId == nodeId) {
        _nameCache[nodeId] = p.displayName;
        _keepFollowName(nodeId, p.displayName);
        return p.displayName;
      }
    }
    return _knownFollowNames[nodeId];
  }

  /// Fetches display names for [nodeIds] not already cached.
  /// Runs in the background and calls notifyListeners when done.
  void _resolveNames(List<String> nodeIds) {
    final unknown = nodeIds
        .where((id) => !_nameCache.containsKey(id) && !_isCachedNotFound(id))
        .toSet();
    if (unknown.isEmpty) return;

    // Fire-and-forget: fetch each profile and update cache.
    for (final id in unknown) {
      _ffi
          .hubDirectoryGetProfile(id)
          .then((profile) {
            if (profile != null) {
              _nameCache[id] = profile.displayName;
              _keepFollowName(id, profile.displayName);
              _notFoundCache.remove(id);
              _cacheAvatar(id, profile.avatarConfig);
              notifyListeners();
            }
          })
          .catchError((e) {
            if (e.toString().contains('Hub error 404')) {
              _notFoundCache[id] = DateTime.now();
            }
            debugPrint('HubDirectoryProvider _resolveNames($id): $e');
          });
    }
  }

  void clearActionError() {
    _actionError = null;
    notifyListeners();
  }
}
