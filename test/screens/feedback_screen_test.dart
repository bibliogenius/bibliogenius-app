import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/providers/notification_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/feedback_screen.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/utils/support_mail.dart';

/// The problem report screen prepares an email and never posts anything: the
/// user sees the text first, the mail app opens with it, and a device without
/// a mail app gets the address and a copy button instead.

const _catalogue = {
  'en': {
    'feedback_title': 'Report a problem',
    'feedback_type_bug': 'Problem',
    'feedback_type_feature': 'Idea',
    'feedback_intro': 'Intro',
    'feedback_preview_label': 'Text of the email',
    'feedback_mail_subject_bug': 'BiblioGenius: problem report',
    'feedback_mail_subject_idea': 'BiblioGenius: idea',
    'feedback_mail_version': 'Version: {version}',
    'feedback_mail_system': 'System: {system}',
    'feedback_mail_language': 'Language: {language}',
    'feedback_mail_prompt_bug': 'Describe the problem:',
    'feedback_mail_prompt_idea': 'Describe your idea:',
    'feedback_write_mail': 'Write the email',
    'support_mail_no_app': 'No mail app opened. Write to this address:',
    'support_mail_copy': 'Copy the address and the text',
    'support_mail_copied': 'Address and text copied',
  },
};

void main() {
  late List<Uri> launched;
  late bool launchSucceeds;
  String? clipboard;

  Future<bool> fakeLauncher(Uri uri) async {
    launched.add(uri);
    return launchSucceeds;
  }

  setUp(() {
    launched = [];
    launchSucceeds = true;
    clipboard = null;
    SharedPreferences.setMockInitialValues({'languageCode': 'en'});
    PackageInfo.setMockInitialValues(
      appName: 'BiblioGenius',
      packageName: 'org.bibliogenius',
      version: '9.8.7',
      buildNumber: '1',
      buildSignature: '',
    );
    TranslationService.setPoTranslationsForTest(_catalogue);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String?;
          }
          return null;
        });
  });

  tearDown(() {
    TranslationService.setPoTranslationsForTest({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final theme = ThemeProvider()..setLocaleSync(const Locale('en'));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: theme),
          ChangeNotifierProvider<NotificationProvider>(
            create: (_) => NotificationProvider(),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => FeedbackScreen(launcher: fakeLauncher),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the text of the email before anything is sent', (
    tester,
  ) async {
    await pump(tester);

    expect(find.textContaining('Version: 9.8.7'), findsOneWidget);
    expect(find.textContaining('Language: en'), findsOneWidget);
    expect(find.textContaining('Describe the problem:'), findsOneWidget);
    expect(launched, isEmpty);

    await tester.tap(find.text('Idea'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Describe your idea:'), findsOneWidget);
  });

  testWidgets('opens a percent-encoded mailto to the contact address', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Write the email'));
    await tester.pumpAndSettle();

    expect(launched, hasLength(1));
    final uri = launched.single;
    expect(uri.scheme, 'mailto');
    expect(uri.path, supportEmail);
    // Spaces as %20, never the form-style '+' mail clients show literally.
    expect(uri.query, isNot(contains('+')));
    expect(uri.query, contains('BiblioGenius%3A%20problem%20report'));
    final body = Uri.decodeComponent(
      uri.query
          .split('&')
          .firstWhere((p) => p.startsWith('body='))
          .substring(5),
    );
    expect(body, contains('Version: 9.8.7'));
    expect(body, contains('Language: en'));
    expect(body, contains('Describe the problem:'));
    // The fallback stays hidden while a mail app took the link.
    expect(find.text(supportEmail), findsNothing);
  });

  testWidgets('without a mail app, shows the address and copies it', (
    tester,
  ) async {
    launchSucceeds = false;
    await pump(tester);
    await tester.tap(find.text('Write the email'));
    await tester.pumpAndSettle();

    expect(find.text(supportEmail), findsOneWidget);
    await tester.tap(find.text('Copy the address and the text'));
    await tester.pumpAndSettle();

    expect(clipboard, startsWith(supportEmail));
    expect(clipboard, contains('Describe the problem:'));
    expect(find.text('Address and text copied'), findsOneWidget);
  });
}
