import 'dart:convert';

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
import 'package:bibliogenius/src/rust/api/frb.dart' show FrbReader;

/// FFI stub: a signed-in account with two devices, whose removals fail with
/// the queued errors, in order, then succeed.
class _FakeFfi extends FfiService {
  _FakeFfi(this.failures) : super.forTest();

  final List<String> failures;

  /// `keepItsData` of every removal asked for.
  final List<bool> removals = [];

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
  Future<String> accountRemoveDevice(
    String deviceId, {
    bool keepItsData = true,
  }) async {
    removals.add(keepItsData);
    if (failures.isNotEmpty) throw Exception(failures.removeAt(0));
    return jsonEncode({
      'devices': const [
        {'device_id': 'dev-1', 'name': 'macOS', 'is_self': true},
      ],
    });
  }

  @override
  Future<List<FrbReader>> listHouseholdReaders() async => const [];

  @override
  Future<FrbReader?> getCurrentHouseholdReader() async => null;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TranslationService.setPoTranslationsForTest({
      'en': {
        'account_sync_remove_device_button': 'Remove',
        'account_sync_remove_device_confirm_title': 'Remove this device?',
        'account_sync_remove_device_confirm_body': '{name} will stop syncing.',
        'account_sync_remove_device_anyway_title': 'Remove anyway?',
        'account_sync_remove_device_anyway_body': 'Books of {name} not saved.',
        'account_sync_remove_device_anyway_button': 'Remove anyway',
        'account_sync_remove_device_error': 'Could not remove the device.',
        'account_sync_restart_required_title': 'Restart to turn sync on',
        'retry': 'Try again',
        'cancel': 'Cancel',
      },
    });
  });

  tearDown(() {
    TranslationService.setPoTranslationsForTest({});
  });

  /// Opens the screen and confirms the removal of the other device.
  Future<void> askToRemove(WidgetTester tester, _FakeFfi ffi) async {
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
            create: (_) => AccountSyncProvider(ffi: ffi),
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
    await tester.tap(find.byTooltip('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Remove this device?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();
  }

  testWidgets('a removal that goes through asks nothing more', (tester) async {
    final ffi = _FakeFfi([]);
    await askToRemove(tester, ffi);

    expect(ffi.removals, [true]);
    expect(find.text('Remove anyway?'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('after a failure, trying again keeps the device\'s data', (
    tester,
  ) async {
    final ffi = _FakeFfi(['sync failed']);
    await askToRemove(tester, ffi);

    expect(find.text('Books of iPhone not saved.'), findsOneWidget);
    // Trying again is the main action, removing anyway the lesser one.
    expect(find.widgetWithText(FilledButton, 'Try again'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Remove anyway'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(ffi.removals, [true, true]);
    expect(find.text('Remove anyway?'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('removing anyway is asked for, never done on its own', (
    tester,
  ) async {
    final ffi = _FakeFfi(['sync failed']);
    await askToRemove(tester, ffi);
    expect(ffi.removals, [true]);

    await tester.tap(find.text('Remove anyway'));
    await tester.pumpAndSettle();

    expect(ffi.removals, [true, false]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancelling leaves the device in the account', (tester) async {
    final ffi = _FakeFfi(['sync failed']);
    await askToRemove(tester, ffi);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(ffi.removals, [true]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('before the restart, removing is refused with the reason', (
    tester,
  ) async {
    final ffi = _FakeFfi(['restart_required']);
    await askToRemove(tester, ffi);

    expect(find.text('Restart to turn sync on'), findsOneWidget);
    expect(find.text('Remove anyway?'), findsNothing);
    expect(ffi.removals, [true]);
    expect(tester.takeException(), isNull);
  });
}
