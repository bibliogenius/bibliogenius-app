import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show SemanticsData;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/providers/app_rating_provider.dart';
import 'package:bibliogenius/providers/notification_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/help_screen.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/utils/accessible_color.dart';
import 'package:bibliogenius/utils/app_update.dart';
import 'package:bibliogenius/utils/support_mail.dart';

/// The help screen as a screen reader and a keyboard meet it: section titles
/// are headings, every card says it is a button, the FAQ entries say whether
/// they are open, the guides card warns it leaves the app, and the white
/// labels clear AA on their gradients.

const _catalogue = {
  'en': {
    'help_title': 'Help',
    'help_welcome_title': 'How can we help?',
    'help_welcome_subtitle': 'Answers and shortcuts',
    'help_faq_title': 'Frequently asked questions',
    'help_quick_actions': 'Quick actions',
    'help_quick_tour': 'Quick tour',
    'help_contact_us': 'Contact us',
    'help_report_problem': 'Report a problem',
    'help_import_app': 'Import from another app',
    'help_online_docs': 'Online guides',
    'open_in_browser': 'Open in browser',
    'help_rate_app': 'Rate BiblioGenius',
    'help_rate_app_hint': 'Opens in {store}',
    'help_contact_subject': 'BiblioGenius Contact',
    'support_mail_no_app': 'No mail app opened. Write to this address:',
    'support_mail_copy': 'Copy the address and the text',
    'support_mail_copied': 'Address and text copied',
    'close': 'Close',
  },
};

SemanticsData _dataOf(WidgetTester tester, Finder finder) =>
    tester.getSemantics(finder).getSemanticsData();

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'languageCode': 'en'});
    TranslationService.setPoTranslationsForTest(_catalogue);
    dotenv.testLoad(fileInput: '');
  });

  tearDown(() => TranslationService.setPoTranslationsForTest({}));

  /// The rating link as an install from [installerStore] on [platform]
  /// would get it. The default is an install outside any store: no link.
  Future<AppRatingProvider> ratingFor({
    String platform = 'android',
    String? installerStore,
    List<Uri>? opened,
  }) async {
    final rating = AppRatingProvider(
      platform: () => platform,
      readInstallSource: () async =>
          (installerStore: installerStore, installTime: null),
      hasMacAppStoreReceipt: () => false,
      countBooks: () async => 0,
      launcher: (uri) async {
        opened?.add(uri);
        return true;
      },
    );
    await rating.load();
    return rating;
  }

  Future<void> pump(
    WidgetTester tester, {
    UriLauncher? mailLauncher,
    AppRatingProvider? rating,
  }) async {
    final appRating = rating ?? await ratingFor();
    tester.view.physicalSize = const Size(390, 2400);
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
          ChangeNotifierProvider<AppRatingProvider>.value(value: appRating),
        ],
        child: MaterialApp.router(
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => mailLauncher == null
                    ? const HelpScreen()
                    : HelpScreen(mailLauncher: mailLauncher),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // The FAQ fills several screens; the list builds the quick actions below it
  // only once they scroll into view.
  Future<void> scrollToQuickActions(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text('Online guides'),
      400,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('section titles are headings', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    bool isHeader(String title) =>
        _dataOf(tester, find.text(title)).flagsCollection.isHeader;

    expect(isHeader('How can we help?'), isTrue);
    expect(isHeader('Frequently asked questions'), isTrue);
    await scrollToQuickActions(tester);
    expect(isHeader('Quick actions'), isTrue);
    handle.dispose();
  });

  testWidgets('quick action cards are buttons the keyboard can reach', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    await scrollToQuickActions(tester);

    for (final label in [
      'Quick tour',
      'Contact us',
      'Report a problem',
      'Import from another app',
      'Online guides',
    ]) {
      final data = _dataOf(tester, find.text(label));
      expect(data.flagsCollection.isButton, isTrue, reason: label);
      expect(data.hasAction(SemanticsAction.tap), isTrue, reason: label);
      // Tristate.none means the node cannot take focus at all.
      expect(
        data.flagsCollection.isFocused,
        isNot(Tristate.none),
        reason: label,
      );
    }
    expect(_dataOf(tester, find.text('Online guides')).hint, 'Open in browser');
    handle.dispose();
  });

  testWidgets('a store install gets a rating link that names the store', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final opened = <Uri>[];
    await pump(
      tester,
      rating: await ratingFor(
        installerStore: 'com.android.vending',
        opened: opened,
      ),
    );
    await scrollToQuickActions(tester);

    final data = _dataOf(tester, find.text('Rate BiblioGenius'));
    expect(data.flagsCollection.isLink, isTrue);
    expect(data.flagsCollection.isButton, isFalse);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(data.flagsCollection.isFocused, isNot(Tristate.none));
    expect(data.hint, 'Opens in Google Play');

    await tester.tap(find.text('Rate BiblioGenius'));
    await tester.pumpAndSettle();
    expect(opened, [appUpdatePageUri('android')]);
    handle.dispose();
  });

  testWidgets('an App Store install gets the link to the App Store', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      rating: await ratingFor(platform: 'ios', installerStore: 'com.apple'),
    );
    await scrollToQuickActions(tester);

    expect(
      _dataOf(tester, find.text('Rate BiblioGenius')).hint,
      'Opens in App Store',
    );
    handle.dispose();
  });

  testWidgets('an install outside a store gets no rating link', (tester) async {
    for (final rating in [
      await ratingFor(),
      await ratingFor(platform: 'ios', installerStore: 'com.apple.testflight'),
      await ratingFor(platform: 'windows'),
      await ratingFor(platform: 'linux'),
    ]) {
      await pump(tester, rating: rating);
      await scrollToQuickActions(tester);
      expect(find.text('Online guides'), findsOneWidget);
      expect(find.text('Rate BiblioGenius'), findsNothing);
    }
  });

  testWidgets('a FAQ entry says whether it is open', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    final faqTitle = find
        .descendant(of: find.byType(ListView), matching: find.byType(Text))
        .at(3);
    var data = _dataOf(tester, faqTitle);
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.flagsCollection.isExpanded, Tristate.isFalse);

    await tester.tap(faqTitle);
    await tester.pumpAndSettle();
    data = _dataOf(tester, faqTitle);
    expect(data.flagsCollection.isExpanded, Tristate.isTrue);
    handle.dispose();
  });

  testWidgets('white labels clear AA on every gradient they sit on', (
    tester,
  ) async {
    await pump(tester);

    final gradientBox = find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).gradient != null,
    );
    void expectReadable(String label) {
      final box = tester.widget<Container>(
        find.ancestor(of: find.text(label), matching: gradientBox).first,
      );
      final gradient = (box.decoration! as BoxDecoration).gradient!;
      // The colour actually painted: a translucent white reads lower than
      // white itself once blended onto the card.
      final ink = tester.widget<Text>(find.text(label)).style?.color;
      for (final color in gradient.colors) {
        expect(
          contrastRatio(Color.alphaBlend(ink ?? Colors.white, color), color),
          greaterThanOrEqualTo(4.5),
          reason: '$label on $color',
        );
      }
    }

    expectReadable('Answers and shortcuts');
    await scrollToQuickActions(tester);
    for (final label in [
      'Quick tour',
      'Contact us',
      'Report a problem',
      'Import from another app',
      'Online guides',
    ]) {
      expectReadable(label);
    }
  });

  testWidgets('the rating link clears AA on its gradient', (tester) async {
    await pump(
      tester,
      rating: await ratingFor(installerStore: 'com.android.vending'),
    );
    await scrollToQuickActions(tester);

    final box = tester.widget<Container>(
      find
          .ancestor(
            of: find.text('Rate BiblioGenius'),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Container &&
                  w.decoration is BoxDecoration &&
                  (w.decoration! as BoxDecoration).gradient != null,
            ),
          )
          .first,
    );
    for (final color in (box.decoration! as BoxDecoration).gradient!.colors) {
      expect(
        contrastRatio(Colors.white, color),
        greaterThanOrEqualTo(4.5),
        reason: 'Rate BiblioGenius on $color',
      );
    }
  });

  testWidgets('contact us without a mail app shows the address to copy', (
    tester,
  ) async {
    final launched = <Uri>[];
    String? clipboard;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String?;
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await pump(
      tester,
      mailLauncher: (uri) async {
        launched.add(uri);
        return false;
      },
    );
    await scrollToQuickActions(tester);
    await tester.tap(find.text('Contact us'));
    await tester.pumpAndSettle();

    expect(launched.single.path, supportEmail);
    expect(launched.single.query, 'subject=BiblioGenius%20Contact');
    expect(find.text(supportEmail), findsOneWidget);

    await tester.tap(find.text('Copy the address and the text'));
    await tester.pumpAndSettle();
    expect(clipboard, '$supportEmail\n\nBiblioGenius Contact');
    expect(find.text('Address and text copied'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
