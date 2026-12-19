import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/providers/app_rating_provider.dart';
import 'package:bibliogenius/providers/flash_message_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/utils/app_update.dart';
import 'package:bibliogenius/widgets/rate_app_card.dart';

/// The one-time rating card, under the flash provider that remembers it was
/// closed: either button closes it for good, and only "Rate" opens the store.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Uri> opened;

  Future<AppRatingProvider> playInstall() async {
    final rating = AppRatingProvider(
      platform: () => 'android',
      readInstallSource: () async =>
          (installerStore: 'com.android.vending', installTime: null),
      hasMacAppStoreReceipt: () => false,
      countBooks: () async => 12,
      launcher: (uri) async {
        opened.add(uri);
        return true;
      },
      now: () => DateTime(2026, 12, 19),
    );
    await rating.load();
    return rating;
  }

  FlashMessageProvider flashes() {
    return FlashMessageProvider()..register(
      FlashMessageDefinition(
        key: kRateAppFlashKey,
        textKey: 'flash_rate_app_text',
        condition: (ctx) =>
            ctx.select<AppRatingProvider, bool>((rating) => rating.cardDue),
        contentBuilder: (ctx, dismiss) => RateAppCard(dismiss: dismiss),
      ),
    );
  }

  Widget harness(AppRatingProvider rating, FlashMessageProvider flash) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: ThemeProvider()),
        ChangeNotifierProvider<AppRatingProvider>.value(value: rating),
        ChangeNotifierProvider<FlashMessageProvider>.value(value: flash),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Consumer<FlashMessageProvider>(
            builder: (context, provider, _) =>
                provider.isDismissed(kRateAppFlashKey)
                ? const SizedBox.shrink()
                : RateAppCard(
                    dismiss: () => provider.dismiss(kRateAppFlashKey),
                  ),
          ),
        ),
      ),
    );
  }

  setUp(() {
    opened = [];
    SharedPreferences.setMockInitialValues({});
    TranslationService.setPoTranslationsForTest({
      'en': {
        'flash_rate_app_text':
            'Your rating on Google Play helps other readers find BiblioGenius.',
        'flash_rate_app_action': 'Rate',
        'flash_rate_app_decline': 'No thanks',
      },
    });
  });

  tearDown(() => TranslationService.setPoTranslationsForTest({}));

  testWidgets('"Rate" opens the Play page and closes the card for good', (
    tester,
  ) async {
    final rating = await playInstall();
    final flash = flashes();
    await tester.pumpWidget(harness(rating, flash));

    await tester.tap(find.text('Rate'));
    await tester.pumpAndSettle();

    expect(opened, [appUpdatePageUri('android')]);
    expect(find.text('Rate'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('${kRateAppFlashKey}_dismissed'), isTrue);
  });

  testWidgets('"No thanks" closes the card for good and opens nothing', (
    tester,
  ) async {
    final rating = await playInstall();
    final flash = flashes();
    await tester.pumpWidget(harness(rating, flash));

    await tester.tap(find.text('No thanks'));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
    expect(find.text('No thanks'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('${kRateAppFlashKey}_dismissed'), isTrue);
  });

  testWidgets('a card closed on an earlier launch is not offered again', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      '${kRateAppFlashKey}_dismissed': true,
    });
    final rating = await playInstall();
    final flash = flashes();
    await flash.loadDismissedFlags();
    await tester.pumpWidget(harness(rating, flash));

    expect(rating.cardDue, isTrue);
    expect(flash.isDismissed(kRateAppFlashKey), isTrue);
    expect(find.text('Rate'), findsNothing);
  });

  testWidgets('both answers are buttons a screen reader can name', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final rating = await playInstall();
    await tester.pumpWidget(harness(rating, flashes()));

    for (final label in ['Rate', 'No thanks']) {
      final data = tester.getSemantics(find.text(label)).getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue, reason: label);
      expect(data.label, label);
    }
    handle.dispose();
  });
}
