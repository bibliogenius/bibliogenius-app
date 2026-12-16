// Pins what the settings page does. Each test names a behaviour the reader
// relies on, not a layout. They were written before the page was split into
// one file per section and passed unchanged on both; the reorganisation only
// changed where the presets sit (now inside Features), and the section pages
// only how a section opens (a page instead of an accordion).
//
// - A quick preset confirms itself with the `preset_applied` SnackBar, also on
//   a first launch (no saved preference at all).
// - A parent toggle reveals its children (Games -> Memory game).
// - Each `/settings?focus=` deep link (dashboard tiles, help topics) opens the
//   sheet it targets.
// - Each setting has a single place, and a search finds it there.
// - Each section has its own page; a search result's title opens it.
// - However a section page is left, the search results below it read again, so
//   they cannot write stale values back.

import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/audio/providers/audio_provider.dart';
import 'package:bibliogenius/providers/flash_message_provider.dart';
import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/providers/notification_provider.dart';
import 'package:bibliogenius/providers/ownership_preference_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/providers/update_check_provider.dart';
import 'package:bibliogenius/screens/settings/settings_scope.dart';
import 'package:bibliogenius/screens/settings/settings_section_screen.dart';
import 'package:bibliogenius/screens/settings/settings_sections.dart';
import 'package:bibliogenius/screens/settings_screen.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/auth_service.dart';
import 'package:bibliogenius/services/backup_scheduler_service.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/src/rust/api/frb.dart' show FrbLoanSettings;
import 'package:bibliogenius/src/rust/frb_generated.dart';
import 'package:bibliogenius/widgets/goal_tile.dart';

import '../helpers/mock_classes.dart';
import 'package:bibliogenius/services/online_services_consent.dart';
import 'package:bibliogenius/widgets/online_services_consent_dialog.dart';

/// The only FFI calls these tests answer: the loan settings, stored here. Any
/// other call fails, as it does with no FFI up.
class _LoanSettingsFfi implements RustLibApi {
  FrbLoanSettings stored = _defaultLoanSettings;

  @override
  Future<FrbLoanSettings> crateApiFrbGetLoanSettings() async => stored;

  @override
  Future<FrbLoanSettings> crateApiFrbUpdateLoanSettings({
    required int defaultLoanDurationDays,
    required bool perBookDurationEnabled,
    required int reminderDaysBeforeDue,
  }) async => stored = FrbLoanSettings(
    defaultLoanDurationDays: defaultLoanDurationDays,
    perBookDurationEnabled: perBookDurationEnabled,
    reminderDaysBeforeDue: reminderDaysBeforeDue,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _defaultLoanSettings = FrbLoanSettings(
  defaultLoanDurationDays: 21,
  perBookDurationEnabled: false,
  reminderDaysBeforeDue: 2,
);

/// The library config the page loads on open, answered empty.
class _OfflineApiService extends MockApiService {
  @override
  Future<Response> getLibraryConfig() async => Response(
    requestOptions: RequestOptions(path: '/api/config'),
    statusCode: 200,
    data: <String, dynamic>{},
  );
}

/// The hub directory of a reader who never joined it.
class _OfflineHubDirectoryProvider extends HubDirectoryProvider {
  /// [usesNetwork]: whether the device shows a use of the network that
  /// stands for the online services consent (ADR-073 D3).
  _OfflineHubDirectoryProvider({bool usesNetwork = false})
    : super(
        ffi: FfiService(),
        onlineServices: OnlineServicesConsent(
          readSignals: () async => NetworkUseSignals(hasAccount: usesNetwork),
        ),
      );

  @override
  Future<void> loadConfig() async {}

  @override
  Future<bool> ensureRegistered() async => false;

  @override
  Future<void> loadFollowing() async {}

  @override
  Future<void> loadPendingRequests() async {}
}

/// The page loads in full, with no relay configured yet, and Connect waits
/// on [setupReply] so a test can act while the hub has not answered.
class _RelayApiService extends _OfflineApiService {
  final setupReply = Completer<Response>();
  int setupCalls = 0;

  Response _empty(String path) => Response(
    requestOptions: RequestOptions(path: path),
    statusCode: 200,
    data: <String, dynamic>{},
  );

  @override
  Future<Response> getMe() async => _empty('/api/me');

  @override
  Future<Response> getUserStatus() async => _empty('/api/user/status');

  // No relay yet. Throwing (not answering "none") also keeps the page from
  // auto-connecting on load, which would use up [setupReply].
  @override
  Future<Response> getRelayConfig() async {
    final relay = existingRelay;
    if (relay == null) throw StateError('no relay');
    return Response(
      requestOptions: RequestOptions(path: '/api/peers/relay/config'),
      statusCode: 200,
      data: relay,
    );
  }

  /// A mailbox created behind the page's back, after it loaded.
  Map<String, dynamic>? existingRelay;

  @override
  Future<Response> setupRelay({required String relayUrl}) {
    setupCalls++;
    return setupReply.future;
  }
}

/// A backend whose stored search settings a test changes between visits.
class _StoredSearchApiService extends _OfflineApiService {
  String googleKey = '';
  Map<String, bool> sources = {};

  Response _reply(String path, Object data) => Response(
    requestOptions: RequestOptions(path: path),
    statusCode: 200,
    data: data,
  );

  @override
  Future<Response> getMe() async => _reply('/api/me', <String, dynamic>{});

  @override
  Future<Response> getUserStatus() async => _reply('/api/user/status', {
    'config': {
      'fallback_preferences': {...sources},
      'api_keys': {if (googleKey.isNotEmpty) 'google_books': googleKey},
    },
  });

  @override
  Future<Response> getRelayConfig() async =>
      _reply('/api/relay', <String, dynamic>{});

  @override
  Future<Response> updateProfile({required Map<String, dynamic> data}) async =>
      _reply('/api/profile', <String, dynamic>{});
}

class _RecordingHubDirectoryProvider extends _OfflineHubDirectoryProvider {
  _RecordingHubDirectoryProvider({super.usesNetwork});

  int relayPublished = 0;

  // Registering is another test's subject; here the relay is.
  @override
  Future<void> initAndSyncCatalog() async {}

  @override
  Future<void> ensureRelayPublished() async => relayPublished++;
}

/// Mounts the settings page at [location] and returns its theme provider.
Future<ThemeProvider> _pumpSettings(
  WidgetTester tester, {
  String location = '/settings',
  ApiService? api,
  HubDirectoryProvider? hub,
}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  // The test font draws every glyph as a full square, so rows sized for real
  // text can overflow here and nowhere else.
  final reportError = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exceptionAsString().contains('overflowed')) return;
    reportError?.call(details);
  };
  addTearDown(() => FlutterError.onError = reportError);

  final prefs = await SharedPreferences.getInstance();
  final theme = ThemeProvider()..setLocaleSync(const Locale('en'));
  await tester.runAsync(theme.loadSettings);
  final router = GoRouter(
    // As in the app: a notification makes the router parse the route again.
    refreshListenable: theme,
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/settings',
        builder: (_, state) =>
            SettingsScreen(initialFocus: state.uri.queryParameters['focus']),
        routes: [settingsSectionRoute],
      ),
      GoRoute(
        path: '/elsewhere',
        builder: (_, _) => const Scaffold(body: Text('elsewhere')),
      ),
    ],
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: theme),
        Provider<ApiService>.value(value: api ?? _OfflineApiService()),
        Provider<AuthService>.value(value: MockAuthService()),
        ChangeNotifierProvider<HubDirectoryProvider>(
          create: (_) => hub ?? _OfflineHubDirectoryProvider(),
        ),
        ChangeNotifierProvider<OwnershipPreferenceProvider>(
          create: (_) => OwnershipPreferenceProvider(),
        ),
        ChangeNotifierProvider<AudioProvider>(create: (_) => AudioProvider()),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(),
        ),
        ChangeNotifierProvider<FlashMessageProvider>(
          create: (_) => FlashMessageProvider(),
        ),
        ChangeNotifierProvider<SettingsData>(create: (_) => SettingsData()),
        // Never reaches the network: the choice is unset in these tests.
        ChangeNotifierProvider<UpdateCheckProvider>(
          create: (_) => UpdateCheckProvider(fetchManifest: () async => null),
        ),
        ChangeNotifierProvider<BackupSchedulerService>(
          create: (_) => BackupSchedulerService(
            prefs: prefs,
            authService: MockAuthService(),
            clock: DateTime.now,
            probeWatermark: () async => null,
            runBackup: (_) async =>
                const BackupRunResult(archivePath: '', archiveSizeBytes: 0),
            resolveBackupsDir: () async => Directory.systemTemp,
          ),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await _settle(tester);
  return theme;
}

/// Settles without `pumpAndSettle`: sections wait on futures that never
/// complete with the FFI down.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

/// [key] in the language the page renders, so a reworded label in the .po
/// files does not break the test. Read from the navigator, which stays
/// onstage when a section page covers the list.
String _t(WidgetTester tester, String key) => TranslationService.translate(
  tester.element(find.byType(Navigator).first),
  key,
);

/// Opens the page of the section titled [titleKey] from the section list.
Future<void> _openSection(WidgetTester tester, String titleKey) async {
  final entry = find.widgetWithText(ListTile, _t(tester, titleKey));
  await tester.ensureVisible(entry);
  await tester.tap(entry);
  await _settle(tester);
}

/// Leaves a section page for the section list.
Future<void> _goBack(WidgetTester tester) async {
  await tester.tap(find.byTooltip(_t(tester, 'back')));
  await _settle(tester);
}

Finder _inSheet(Finder matching) =>
    find.descendant(of: find.byType(BottomSheet), matching: matching);

void main() {
  final loanFfi = _LoanSettingsFfi();

  setUpAll(() async {
    RustLib.initMock(api: loanFfi);
    // `ApiService.hubUrl` reads the env; the page renders it.
    dotenv.testLoad();
    // The peer covers card sizes its disk cache under the temp directory.
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => Directory.systemTemp.path,
        );
    await TranslationService.loadTranslations();
  });

  setUp(() {
    loanFfi.stored = _defaultLoanSettings;
    // A first launch: nothing saved yet, not even a language.
    SharedPreferences.setMockInitialValues({});
    // The Reader preset seeds the favorites collection through the FFI,
    // which is not up under test.
    ThemeProvider.seedFavoritesOverride = () async => true;
  });

  tearDown(() => ThemeProvider.seedFavoritesOverride = null);

  group('quick presets', () {
    for (final (preset, labelKey) in [
      ('reader', 'preset_reader'),
      ('librarian', 'preset_librarian'),
      ('bookseller', 'preset_bookseller'),
    ]) {
      testWidgets('the $preset preset confirms itself on a first launch', (
        tester,
      ) async {
        await _pumpSettings(tester);
        await _openSection(tester, 'modules');
        final label = _t(tester, labelKey);
        await tester.ensureVisible(find.text(label));

        // The preset setters push the module list to a server that is not
        // there: let their real futures run out.
        await tester.runAsync(() async {
          await tester.tap(find.text(label));
          await Future<void>.delayed(const Duration(milliseconds: 500));
        });
        await tester.pump();

        expect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.text('${_t(tester, 'preset_applied')}: $label'),
          ),
          findsOneWidget,
        );
      });
    }
  });

  testWidgets('turning Games on reveals the Memory game toggle', (
    tester,
  ) async {
    // Games are on by default: start from a reader who turned them off.
    SharedPreferences.setMockInitialValues({'gamesEnabled': false});
    await _pumpSettings(tester);
    await _openSection(tester, 'modules');

    final memoryGame = find.text(_t(tester, 'memory_game_module'));
    expect(memoryGame, findsNothing);

    final games = find.ancestor(
      of: find.text(_t(tester, 'games_module')),
      matching: find.byType(SwitchListTile),
    );
    await tester.ensureVisible(games);
    await tester.runAsync(() async {
      await tester.tap(games);
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await _settle(tester);

    expect(memoryGame, findsOneWidget);
  });

  testWidgets('a search opens the matching section and hides the others', (
    tester,
  ) async {
    await _pumpSettings(tester);
    final memoryGame = find.text(_t(tester, 'memory_game_module'));
    final springboard = find.text(_t(tester, 'settings_springboard_title'));
    final theme = find.text(_t(tester, 'theme_title'));
    expect(memoryGame, findsNothing);
    expect(springboard, findsOneWidget);
    expect(theme, findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'memory');
    await _settle(tester);

    // The Modules section opens on its own, without a tap.
    await tester.ensureVisible(memoryGame);
    expect(memoryGame, findsOneWidget);
    expect(springboard, findsNothing);
    expect(theme, findsNothing);
  });

  testWidgets('a relay connection completes with the Network page closed', (
    tester,
  ) async {
    final api = _RelayApiService();
    final hub = _RecordingHubDirectoryProvider(usesNetwork: true);
    await _pumpSettings(tester, api: api, hub: hub);

    final details = find.text(_t(tester, 'settings_remote_reachable_details'));
    Future<void> openRelayDetails() async {
      await _openSection(tester, 'settings_network_title');
      await tester.ensureVisible(details);
      await tester.tap(details);
      await _settle(tester);
    }

    await openRelayDetails();
    final connect = find.text(_t(tester, 'relay_connect'));
    await tester.ensureVisible(connect);
    await tester.tap(connect);
    await tester.pump();
    expect(api.setupCalls, 1);

    // Close Network before the hub answers.
    await _goBack(tester);
    expect(connect, findsNothing);

    api.setupReply.complete(
      Response(
        requestOptions: RequestOptions(path: '/api/relay/setup'),
        statusCode: 200,
        data: {'mailbox_uuid': '0123456789abcdef'},
      ),
    );
    await _settle(tester);
    expect(hub.relayPublished, 1);

    await openRelayDetails();
    expect(find.text(_t(tester, 'relay_disconnect')), findsOneWidget);
    expect(find.text('Mailbox: 01234567...'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(OutlinedButton),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsNothing,
    );
  });

  group('"reachable remotely" without the online services consent', () {
    // The preference is on by default, but no mailbox exists before the
    // consent (ADR-073): the switch says so, and asks before creating one.
    Finder reachable(WidgetTester tester) => find.widgetWithText(
      SwitchListTile,
      _t(tester, 'settings_remote_reachable'),
    );
    bool shownOn(WidgetTester tester) =>
        tester.widget<SwitchListTile>(reachable(tester)).value;

    Future<String?> storedChoice() async =>
        (await SharedPreferences.getInstance()).getString(
          OnlineServicesConsent.prefKey,
        );

    testWidgets('shows off, with no relay details under it', (tester) async {
      final theme = await _pumpSettings(
        tester,
        api: _RelayApiService(),
        hub: _RecordingHubDirectoryProvider(),
      );
      await _openSection(tester, 'settings_network_title');

      expect(theme.remoteReachableEnabled, isTrue, reason: 'the default');
      expect(shownOn(tester), isFalse);
      expect(
        find.text(_t(tester, 'settings_remote_reachable_details')),
        findsNothing,
      );
    });

    testWidgets('a consenting installation sees it as before', (tester) async {
      await _pumpSettings(
        tester,
        api: _RelayApiService(),
        hub: _RecordingHubDirectoryProvider(usesNetwork: true),
      );
      await _openSection(tester, 'settings_network_title');

      expect(shownOn(tester), isTrue);
    });

    testWidgets('turning it on asks first; refused, it stays off and no '
        'mailbox is created', (tester) async {
      final api = _RelayApiService();
      await _pumpSettings(
        tester,
        api: api,
        hub: _RecordingHubDirectoryProvider(),
      );
      await _openSection(tester, 'settings_network_title');

      await tester.ensureVisible(reachable(tester));
      await tester.tap(reachable(tester));
      await _settle(tester);
      expect(find.byType(OnlineServicesConsentDialog), findsOneWidget);

      await tester.tap(find.text(_t(tester, 'online_reg_refuse')));
      await _settle(tester);

      expect(shownOn(tester), isFalse);
      expect(api.setupCalls, 0);
      expect(await storedChoice(), isNull);
    });

    testWidgets('accepted, the mailbox is created and the switch shows on', (
      tester,
    ) async {
      final api = _RelayApiService();
      final hub = _RecordingHubDirectoryProvider();
      await _pumpSettings(tester, api: api, hub: hub);
      await _openSection(tester, 'settings_network_title');

      await tester.ensureVisible(reachable(tester));
      await tester.tap(reachable(tester));
      await _settle(tester);
      await tester.tap(find.text(_t(tester, 'online_reg_accept')));
      await _settle(tester);

      expect(await storedChoice(), 'granted');
      expect(api.setupCalls, 1);
      expect(shownOn(tester), isTrue);
    });
  });

  testWidgets('Connect adopts a mailbox created since the page loaded '
      'instead of creating a second one', (tester) async {
    // Accepting the dialog elsewhere creates the mailbox in the background
    // while this page still offers Connect.
    final api = _RelayApiService();
    final hub = _RecordingHubDirectoryProvider(usesNetwork: true);
    await _pumpSettings(tester, api: api, hub: hub);
    await _openSection(tester, 'settings_network_title');
    final details = find.text(_t(tester, 'settings_remote_reachable_details'));
    await tester.ensureVisible(details);
    await tester.tap(details);
    await _settle(tester);

    api.existingRelay = {
      'relay_url': 'https://hub.example.org',
      'mailbox_uuid': 'fedcba9876543210',
    };
    final connect = find.text(_t(tester, 'relay_connect'));
    await tester.ensureVisible(connect);
    await tester.tap(connect);
    await _settle(tester);

    expect(api.setupCalls, 0, reason: 'a second mailbox orphans the first');
    expect(find.text(_t(tester, 'relay_disconnect')), findsOneWidget);
    expect(find.text('Mailbox: fedcba98...'), findsOneWidget);
  });

  group('the "online features" switch without the consent', () {
    Finder onlineFeatures(WidgetTester tester) => find.widgetWithText(
      SwitchListTile,
      _t(tester, 'hub_coming_soon_toggle'),
    );

    testWidgets('refused: it stays off', (tester) async {
      final hub = _RecordingHubDirectoryProvider();
      await _pumpSettings(tester, api: _RelayApiService(), hub: hub);
      await _openSection(tester, 'settings_network_title');

      await tester.ensureVisible(onlineFeatures(tester));
      await tester.tap(onlineFeatures(tester));
      await _settle(tester);
      expect(find.byType(OnlineServicesConsentDialog), findsOneWidget);
      await tester.tap(find.text(_t(tester, 'online_reg_refuse')));
      await _settle(tester);

      expect(hub.isHubEnabled, isFalse);
      expect(
        (await SharedPreferences.getInstance()).getBool(
          'hub_directory_enabled',
        ),
        isNot(true),
      );
    });

    testWidgets('accepted: it turns on', (tester) async {
      final hub = _RecordingHubDirectoryProvider();
      await _pumpSettings(tester, api: _RelayApiService(), hub: hub);
      await _openSection(tester, 'settings_network_title');

      await tester.ensureVisible(onlineFeatures(tester));
      await tester.tap(onlineFeatures(tester));
      await _settle(tester);
      await tester.tap(find.text(_t(tester, 'online_reg_accept')));
      await _settle(tester);

      expect(hub.isHubEnabled, isTrue);
    });
  });

  group('one place per setting', () {
    testWidgets('Features keeps only the module switches', (tester) async {
      await _pumpSettings(tester);
      await _openSection(tester, 'modules');

      expect(find.text(_t(tester, 'quotes_module')), findsOneWidget);
      // Each moved to the section of what it changes.
      for (final key in [
        'auto_approve_loans_title',
        'module_digital_formats',
        'settings_notif_enabled',
        'mcp_integration',
        'module_operation_log_viewer',
        'settings_show_not_owned_books',
        'carousel_peer_lib_title',
      ]) {
        expect(find.text(_t(tester, key)), findsNothing, reason: key);
      }
    });

    for (final (sectionKey, settingKey) in [
      ('modules_group_lending', 'auto_approve_loans_title'),
      ('content', 'module_digital_formats'),
      ('content', 'duplicates_title'),
      ('theme_title', 'settings_show_not_owned_books'),
      ('settings_notifications', 'settings_notif_enabled'),
      ('settings_account_devices_title', 'account_share_access_title'),
      ('modules_group_advanced', 'mcp_integration'),
      ('modules_group_advanced', 'system_reset_title'),
      ('modules_group_advanced', 'update_check_setting_title'),
      ('modules_group_advanced', 'update_check_now_title'),
    ]) {
      testWidgets('$settingKey sits in $sectionKey', (tester) async {
        await _pumpSettings(tester);
        final setting = find.text(_t(tester, settingKey));
        expect(setting, findsNothing);

        await _openSection(tester, sectionKey);
        await tester.ensureVisible(setting);
        expect(setting, findsOneWidget);
      });
    }

    testWidgets('the springboard offers four shortcuts at most', (
      tester,
    ) async {
      await _pumpSettings(tester);
      expect(
        tester.widgetList(find.byType(GoalTile)).length,
        lessThanOrEqualTo(4),
      );
      // Other devices takes the reading-language tile's place; the
      // focus=language link still reaches the reading languages.
      expect(
        find.text(_t(tester, 'settings_goal_sync_devices')),
        findsOneWidget,
      );
      expect(find.text(_t(tester, 'settings_goal_language')), findsNothing);
    });

    testWidgets('a search for a moved setting opens its new section', (
      tester,
    ) async {
      await _pumpSettings(tester);
      await tester.enterText(find.byType(TextField).first, 'mcp');
      await _settle(tester);

      final mcp = find.text(_t(tester, 'mcp_integration'));
      await tester.ensureVisible(mcp);
      expect(mcp, findsOneWidget);
      expect(find.text(_t(tester, 'modules')), findsNothing);
    });
  });

  testWidgets('a search for the version shows it under Advanced', (
    tester,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'BiblioGenius',
      packageName: 'com.example.bibliogenius',
      version: '1.3.0',
      buildNumber: '42',
      buildSignature: '',
    );
    await _pumpSettings(tester);
    final version = find.text('BiblioGenius v1.3.0 (42)');

    await tester.enterText(find.byType(TextField).first, 'version');
    await _settle(tester);
    await tester.ensureVisible(version);
    expect(version, findsOneWidget);

    // Any other search leaves it out.
    await tester.enterText(find.byType(TextField).first, 'mcp');
    await _settle(tester);
    expect(version, findsNothing);
  });

  group('section pages', () {
    Finder pageTitle(WidgetTester tester, String titleKey) => find.descendant(
      of: find.byType(AppBar),
      matching: find.text(_t(tester, titleKey)),
    );

    for (final section in [
      for (final group in settingsSectionGroups) ...group.sections,
    ]) {
      testWidgets('the list opens ${section.name} on its own page', (
        tester,
      ) async {
        await _pumpSettings(tester);
        await _openSection(tester, section.titleKey);

        expect(pageTitle(tester, section.titleKey), findsOneWidget);
        expect(
          find.text(_t(tester, 'settings_springboard_title')),
          findsNothing,
        );
      });
    }

    testWidgets('a link to a section page opens it', (tester) async {
      await _pumpSettings(tester, location: '/settings/backup');
      expect(pageTitle(tester, 'backup_section_title'), findsOneWidget);

      await _goBack(tester);
      expect(
        find.text(_t(tester, 'settings_springboard_title')),
        findsOneWidget,
      );
    });

    testWidgets('a link to an unknown section leads to the list', (
      tester,
    ) async {
      await _pumpSettings(tester, location: '/settings/nothing-here');
      expect(
        find.text(_t(tester, 'settings_springboard_title')),
        findsOneWidget,
      );
    });

    testWidgets('a search result title opens the whole section', (
      tester,
    ) async {
      await _pumpSettings(tester);
      await tester.enterText(find.byType(TextField).first, 'mcp');
      await _settle(tester);
      final reset = find.text(_t(tester, 'system_reset_title'));
      expect(reset, findsNothing);

      await _openSection(tester, 'modules_group_advanced');
      expect(pageTitle(tester, 'modules_group_advanced'), findsOneWidget);
      // Unfiltered: the page shows what the search left out.
      await tester.ensureVisible(reset);
      expect(reset, findsOneWidget);

      // Back to the results, search kept.
      await _goBack(tester);
      expect(find.text(_t(tester, 'mcp_integration')), findsOneWidget);
      expect(reset, findsNothing);
    });
  });

  group('one visit at a time', () {
    Finder openLibrary() => find.widgetWithText(SwitchListTile, 'OpenLibrary');
    bool openLibraryOn(WidgetTester tester) =>
        tester.widget<SwitchListTile>(openLibrary()).value;
    // The key field is obscured: match its value, not its text.
    Finder keyField(String key) => find.byWidgetPredicate(
      (w) => w is TextField && w.controller?.text == key,
    );

    testWidgets('back from a section page, the results show its changes', (
      tester,
    ) async {
      await _pumpSettings(tester, api: _StoredSearchApiService());
      await tester.enterText(
        find.byType(TextField).first,
        _t(tester, 'search_sources'),
      );
      await _settle(tester);
      expect(openLibraryOn(tester), isTrue);

      await _openSection(tester, 'settings_find_books_title');
      await tester.ensureVisible(openLibrary());
      await tester.tap(openLibrary());
      await _settle(tester);
      expect(openLibraryOn(tester), isFalse);

      await _goBack(tester);
      expect(openLibraryOn(tester), isFalse);
    });

    // The results keep their own copy of the three loan values, and each
    // change writes all three.
    final waysOut =
        <String, Future<void> Function(WidgetTester, ThemeProvider)>{
          'the back button': (tester, _) => _goBack(tester),
          'the back button, after a notification': (tester, theme) async {
            theme.setCarouselCollapsedOwnLib(true);
            await _settle(tester);
            await _goBack(tester);
          },
          'the navigation to the list': (tester, _) async {
            GoRouter.of(
              tester.element(find.byType(Navigator).first),
            ).go('/settings');
            await _settle(tester);
          },
        };
    for (final MapEntry(key: wayOut, value: leave) in waysOut.entries) {
      testWidgets('left by $wayOut, the results keep what the page saved', (
        tester,
      ) async {
        final theme = await _pumpSettings(tester);
        await tester.enterText(
          find.byType(TextField).first,
          _t(tester, 'loan_reminder_days_label'),
        );
        await _settle(tester);

        await _openSection(tester, 'modules_group_lending');
        // Duration first, then reminder.
        final increase = find.byTooltip(_t(tester, 'increase_by_one'));
        await tester.ensureVisible(increase.last);
        await tester.tap(increase.last);
        await _settle(tester);
        expect(loanFfi.stored.reminderDaysBeforeDue, 3);

        await leave(tester, theme);
        await tester.ensureVisible(increase.first);
        await tester.tap(increase.first);
        await _settle(tester);

        expect(loanFfi.stored.defaultLoanDurationDays, 22);
        expect(loanFfi.stored.reminderDaysBeforeDue, 3);
      });
    }

    testWidgets('a new visit forgets what the last one loaded', (tester) async {
      final api = _StoredSearchApiService()
        ..googleKey = 'OLD-KEY'
        // Google Books on, so its key field shows.
        ..sources = {'openlibrary': false, 'google_books': true};
      await _pumpSettings(tester, api: api);
      await _openSection(tester, 'settings_find_books_title');
      expect(keyField('OLD-KEY'), findsOneWidget);
      expect(openLibraryOn(tester), isFalse);

      // A reset, say: the backend no longer stores either.
      api
        ..googleKey = ''
        ..sources = {};
      final router = GoRouter.of(tester.element(find.byType(Navigator).first));
      router.go('/elsewhere');
      await _settle(tester);
      router.go('/settings');
      await _settle(tester);

      await _openSection(tester, 'settings_find_books_title');
      expect(keyField('OLD-KEY'), findsNothing);
      expect(openLibraryOn(tester), isTrue);
    });
  });

  group('focus deep links', () {
    testWidgets('no focus opens no sheet', (tester) async {
      await _pumpSettings(tester);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('focus=wifi opens the local Wi-Fi sharing sheet', (
      tester,
    ) async {
      await _pumpSettings(tester, location: '/settings?focus=wifi');
      expect(
        _inSheet(find.text(_t(tester, 'settings_goal_local_wifi'))),
        findsOneWidget,
      );
      expect(
        _inSheet(find.text(_t(tester, 'settings_network_discovery'))),
        findsOneWidget,
      );
      // Off unless the owner chose otherwise.
      final shareSwitch = tester.widget<SwitchListTile>(
        _inSheet(find.byKey(const Key('shareCatalogueBeforePairingSwitch'))),
      );
      expect(shareSwitch.value, isFalse);
    });

    testWidgets('focus=public opens the public directory sheet', (
      tester,
    ) async {
      await _pumpSettings(tester, location: '/settings?focus=public');
      expect(
        _inSheet(find.text(_t(tester, 'directory_settings_title'))),
        findsOneWidget,
      );
    });

    testWidgets('focus=backup opens the backup sheet', (tester) async {
      await _pumpSettings(tester, location: '/settings?focus=backup');
      expect(
        _inSheet(find.text(_t(tester, 'settings_goal_backup'))),
        findsOneWidget,
      );
    });

    testWidgets('focus=language opens the reading languages sheet', (
      tester,
    ) async {
      await _pumpSettings(tester, location: '/settings?focus=language');
      expect(
        _inSheet(find.text(_t(tester, 'settings_goal_language'))),
        findsOneWidget,
      );
      expect(
        _inSheet(find.text(_t(tester, 'languages_reading'))),
        findsOneWidget,
      );
    });
  });
}
