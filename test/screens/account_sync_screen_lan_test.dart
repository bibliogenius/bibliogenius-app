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

  @override
  Future<String> accountLanDevices() async => jsonEncode({'devices': seen});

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
