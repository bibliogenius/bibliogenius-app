import 'dart:convert';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/providers/account_sync_provider.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/household_provider.dart';
import 'package:bibliogenius/providers/notification_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/account_sync_screen.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/src/rust/api/frb.dart'
    show FrbAccountLanPulledEvent, FrbReader;

/// FFI stub: a signed-in account, and a configurable local network.
class _FakeFfi extends FfiService {
  _FakeFfi() : super.forTest();

  bool capable = true;
  List<Map<String, String>> seen = const [];
  final List<String> syncedWith = [];
  final pulls = StreamController<FrbAccountLanPulledEvent>.broadcast();

  @override
  Stream<FrbAccountLanPulledEvent> accountLanPulls() => pulls.stream;

  @override
  Future<String> accountStatus() async => jsonEncode({
    'signed_in': true,
    'email': 'reader@example.org',
    'account_id': 'acc-1',
    'device_id': 'dev-1',
  });

  @override
  Future<String> accountRefreshDevices() async => jsonEncode({
    'devices': const [
      {'device_id': 'dev-1', 'name': 'macOS', 'is_self': true},
      {'device_id': 'dev-2', 'name': 'iPhone', 'is_self': false},
    ],
  });

  @override
  Future<bool> accountSyncCapable() async => capable;

  /// When set, a look at the network waits for it: the screen is seen mid-look.
  Completer<void>? hold;
  int looks = 0;

  @override
  Future<String> accountLanDevices() async {
    looks++;
    await hold?.future;
    return jsonEncode({'devices': seen});
  }

  @override
  Future<String> accountLanSyncBoth(String peerDeviceId) async {
    syncedWith.add(peerDeviceId);
    return jsonEncode({
      'synced': true,
      'applied': 0,
      'failed': 0,
      'peer': {'pulled': true},
      'all_up_to_date': true,
    });
  }

  @override
  Future<List<FrbReader>> listHouseholdReaders() async => const [];

  @override
  Future<FrbReader?> getCurrentHouseholdReader() async => null;
}

Future<void> _pumpScreen(WidgetTester tester, _FakeFfi ffi) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final themeProvider = ThemeProvider()..setLocaleSync(const Locale('en'));
  final household = HouseholdProvider(ffi: ffi);
  await household.load();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<AccountSyncProvider>(
          create: (_) => AccountSyncProvider(ffi: ffi)..listenToLanPulls(),
        ),
        ChangeNotifierProvider<HouseholdProvider>.value(value: household),
        ChangeNotifierProvider<BookRefreshNotifier>(
          create: (_) => BookRefreshNotifier(),
        ),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, _) => const AccountSyncScreen()),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TranslationService.setPoTranslationsForTest({
      'en': {
        'account_lan_title': 'On this network, without the hub',
        'account_lan_subtitle': 'Nothing leaves your network.',
        'account_lan_none': 'No other device is visible.',
        'account_lan_sync_with': 'Sync with {name}',
        'account_lan_last_exchange': 'Last exchange: {time}',
        'account_lan_synced_all': 'Both devices are up to date.',
        'account_lan_pulled_from': 'Updated from {name}.',
        'action_refresh': 'Refresh',
        'account_sync_add_device': 'Add a device',
        'household_title': 'Readers',
      },
    });
  });

  tearDown(() {
    TranslationService.setPoTranslationsForTest({});
  });

  testWidgets('a build without the data engine shows no local road', (
    tester,
  ) async {
    final ffi = _FakeFfi()..capable = false;
    await _pumpScreen(tester, ffi);

    expect(find.text('ON THIS NETWORK, WITHOUT THE HUB'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with no device in sight, the section says so and offers no button', (
    tester,
  ) async {
    final ffi = _FakeFfi();
    await _pumpScreen(tester, ffi);

    expect(find.text('ON THIS NETWORK, WITHOUT THE HUB'), findsOneWidget);
    expect(find.text('Nothing leaves your network.'), findsOneWidget);
    expect(find.text('No other device is visible.'), findsOneWidget);
    expect(find.textContaining('Sync with'), findsNothing);
  });

  testWidgets('the refresh button looks again and shows a device that appeared', (
    tester,
  ) async {
    final ffi = _FakeFfi();
    await _pumpScreen(tester, ffi);
    expect(find.text('No other device is visible.'), findsOneWidget);

    // The other device opens the app while this screen stays open: a mouse
    // cannot pull to refresh, so the section offers its own button.
    ffi.seen = [
      {'device_id': 'dev-2', 'name': 'Kitchen iPad'},
    ];
    final refresh = find.text('Refresh');
    expect(refresh, findsOneWidget);
    await tester.ensureVisible(refresh);
    await tester.tap(refresh);
    await tester.pumpAndSettle();

    expect(find.text('No other device is visible.'), findsNothing);
    expect(find.text('Sync with Kitchen iPad'), findsOneWidget);
  });

  testWidgets('the refresh button is off while a look is under way', (
    tester,
  ) async {
    final ffi = _FakeFfi();
    await _pumpScreen(tester, ffi);
    final before = ffi.looks;

    // The engine waits for the account session while a hub cycle holds it:
    // a second tap must not queue a second look behind the first.
    ffi.hold = Completer<void>();
    final refresh = find.text('Refresh');
    await tester.ensureVisible(refresh);
    await tester.tap(refresh);
    await tester.pump();
    await tester.tap(refresh);
    await tester.pump();

    expect(ffi.looks, before + 1);
    TextButton button() => tester.widget<TextButton>(
      find.ancestor(
        of: refresh,
        matching: find.byWidgetPredicate((w) => w is TextButton),
      ),
    );
    expect(button().onPressed, isNull);

    ffi.hold!.complete();
    await tester.pumpAndSettle();
    expect(button().onPressed, isNotNull);
  });

  testWidgets('a device in sight is synced by its id, and the screen says how it went', (
    tester,
  ) async {
    final ffi = _FakeFfi()
      ..seen = [
        {'device_id': 'dev-2', 'name': 'Kitchen iPad'},
      ];
    await _pumpScreen(tester, ffi);

    // The button carries the device name, so a screen reader says which one.
    final button = find.text('Sync with Kitchen iPad');
    expect(button, findsOneWidget);
    expect(find.textContaining('Last exchange'), findsNothing);

    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(ffi.syncedWith, ['dev-2']);
    expect(find.text('Both devices are up to date.'), findsOneWidget);
    expect(find.textContaining('Last exchange'), findsOneWidget);
  });

  testWidgets('a pull another device asked for is announced and dated, with no tap here', (
    tester,
  ) async {
    final ffi = _FakeFfi()
      ..seen = [
        {'device_id': 'dev-2', 'name': 'iPhone'},
      ];
    await _pumpScreen(tester, ffi);
    expect(find.textContaining('Last exchange'), findsNothing);

    ffi.pulls.add(
      FrbAccountLanPulledEvent(
        peerDeviceId: 'dev-2',
        applied: BigInt.from(12),
        covers: BigInt.zero,
        failed: BigInt.zero,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Updated from iPhone.'), findsOneWidget);
    expect(find.textContaining('Last exchange'), findsOneWidget);
    expect(ffi.syncedWith, isEmpty);
  });
}
