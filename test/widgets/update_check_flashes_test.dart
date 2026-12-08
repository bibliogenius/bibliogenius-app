import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/providers/update_check_provider.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/widgets/update_check_flashes.dart';
import 'package:bibliogenius/widgets/update_check_now_tile.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late int fetches;

  UpdateCheckProvider provider({String current = '1.5.0'}) {
    return UpdateCheckProvider(
      fetchManifest: () async {
        fetches++;
        return const {'latest': '1.5.1', 'min_supported': '1.3.0'};
      },
      readCurrentVersion: () async => current,
      platform: () => 'ios',
      now: () => DateTime(2026, 12, 8),
    );
  }

  Widget harness(UpdateCheckProvider updates, Widget child) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: ThemeProvider()),
        ChangeNotifierProvider<UpdateCheckProvider>.value(value: updates),
      ],
      child: MaterialApp(home: Scaffold(body: child)),
    );
  }

  setUp(() {
    fetches = 0;
    SharedPreferences.setMockInitialValues({});
    TranslationService.setPoTranslationsForTest({
      'en': {
        'update_check_ask_title': 'Get notified of updates?',
        'update_check_ask_body': 'Updates fix security flaws.',
        'update_check_ask_accept': 'Turn on',
        'update_check_ask_refuse': 'No thanks',
        'update_check_ask_more': 'Learn more',
        'update_available_text': 'Version {version} is available.',
        'update_unsupported_text':
            'No longer supported. Update to version {version}.',
        'update_action': 'Update',
        'update_check_now_title': 'Check now',
        'update_check_now_desc': 'Reads bibliogenius.org once.',
        'update_check_now_up_to_date': 'You have the latest version.',
        'update_check_now_available': 'Version {version} is available.',
        'update_check_now_failed': 'Could not check.',
      },
    });
  });

  testWidgets('declining records the refusal and fetches nothing', (
    tester,
  ) async {
    final updates = provider();
    await updates.load();
    await tester.pumpWidget(harness(updates, const UpdateCheckAsk()));

    expect(find.text('Updates fix security flaws.'), findsOneWidget);
    await tester.tap(find.text('No thanks'));
    await tester.pumpAndSettle();

    expect(updates.choice, UpdateCheckChoice.disabled);
    expect(updates.shouldAsk, isFalse);
    expect(fetches, 0);
  });

  testWidgets('accepting turns the check on and runs it', (tester) async {
    final updates = provider();
    await updates.load();
    await tester.pumpWidget(harness(updates, const UpdateCheckAsk()));

    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();

    expect(updates.choice, UpdateCheckChoice.enabled);
    expect(fetches, 1);
    expect(updates.noticeVisible, isTrue);
  });

  testWidgets('the notice names the published version', (tester) async {
    final updates = provider();
    await updates.load();
    await updates.setEnabled(true);
    await tester.pumpWidget(harness(updates, const UpdateAvailableNotice()));

    expect(find.text('Version 1.5.1 is available.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Update'), findsOneWidget);
  });

  testWidgets('an unsupported version gets its own wording', (tester) async {
    final updates = provider(current: '1.2.0');
    await updates.load();
    await updates.setEnabled(true);
    await tester.pumpWidget(harness(updates, const UpdateAvailableNotice()));

    expect(
      find.text('No longer supported. Update to version 1.5.1.'),
      findsOneWidget,
    );
  });

  testWidgets('checking by hand names the newer version, switch off', (
    tester,
  ) async {
    final updates = provider();
    await updates.load();
    await updates.setEnabled(false);
    await tester.pumpWidget(harness(updates, const UpdateCheckNowTile()));

    expect(find.text('Reads bibliogenius.org once.'), findsOneWidget);
    await tester.tap(find.text('Check now'));
    await tester.pumpAndSettle();

    expect(fetches, 1);
    expect(find.text('Version 1.5.1 is available.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Update'), findsOneWidget);
    expect(updates.isEnabled, isFalse);
  });

  testWidgets('checking by hand says when the app is up to date', (
    tester,
  ) async {
    final updates = provider(current: '1.5.1');
    await updates.load();
    await tester.pumpWidget(harness(updates, const UpdateCheckNowTile()));

    await tester.tap(find.text('Check now'));
    await tester.pumpAndSettle();

    expect(find.text('You have the latest version.'), findsOneWidget);
    expect(find.text('Update'), findsNothing);
  });

  testWidgets('learn more opens the advanced settings and answers nothing', (
    tester,
  ) async {
    final updates = provider();
    await updates.load();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: UpdateCheckAsk()),
        ),
        GoRoute(
          path: '/settings',
          builder: (_, state) => Scaffold(
            body: Text('settings ${state.uri.queryParameters['focus']}'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: ThemeProvider()),
          ChangeNotifierProvider<UpdateCheckProvider>.value(value: updates),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.tap(find.byTooltip('Learn more'));
    await tester.pumpAndSettle();

    expect(find.text('settings updates'), findsOneWidget);
    expect(updates.shouldAsk, isTrue);
    expect(fetches, 0);
  });

  group('updateCheckDetailsRoute', () {
    test('from outside the settings, goes through the settings list', () {
      expect(updateCheckDetailsRoute('/books'), '/settings?focus=updates');
      expect(updateCheckDetailsRoute(null), '/settings?focus=updates');
    });

    test('from the settings, opens the section on top of the list', () {
      expect(
        updateCheckDetailsRoute('/settings'),
        '/settings/advanced?anchor=updates',
      );
      expect(
        updateCheckDetailsRoute('/settings/backup'),
        '/settings/advanced?anchor=updates',
      );
    });

    test('on the section itself there is nowhere to go', () {
      expect(updateCheckDetailsRoute('/settings/advanced'), isNull);
    });
  });

  testWidgets('learn more is left out on the page it leads to', (tester) async {
    final updates = provider();
    await updates.load();
    final router = GoRouter(
      initialLocation: '/settings/advanced',
      routes: [
        GoRoute(
          path: '/settings/advanced',
          builder: (_, _) => const Scaffold(body: UpdateCheckAsk()),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: ThemeProvider()),
          ChangeNotifierProvider<UpdateCheckProvider>.value(value: updates),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    expect(find.text('Turn on'), findsOneWidget);
    expect(find.byTooltip('Learn more'), findsNothing);
  });
}
