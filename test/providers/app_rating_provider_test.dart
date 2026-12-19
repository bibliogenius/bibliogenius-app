import 'package:bibliogenius/providers/app_rating_provider.dart';
import 'package:bibliogenius/utils/app_update.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 19, 12);

  late int counts;
  late List<Uri> opened;

  AppRatingProvider provider({
    String? platform = 'android',
    String? installerStore = 'com.android.vending',
    DateTime? installTime,
    bool noInstallTime = false,
    bool receipt = false,
    int books = 10,
    bool sourceFails = false,
    bool launches = true,
  }) {
    return AppRatingProvider(
      platform: () => platform,
      readInstallSource: () async {
        if (sourceFails) throw StateError('unreadable');
        return (
          installerStore: installerStore,
          installTime: noInstallTime
              ? null
              : installTime ?? now.subtract(const Duration(days: 30)),
        );
      },
      hasMacAppStoreReceipt: () => receipt,
      countBooks: () async {
        counts++;
        return books;
      },
      launcher: (uri) async {
        opened.add(uri);
        return launches;
      },
      now: () => now,
    );
  }

  setUp(() {
    counts = 0;
    opened = [];
  });

  test('nothing is offered before the device is read', () {
    final rating = provider();
    expect(rating.ratingPage, isNull);
    expect(rating.cardDue, isFalse);
  });

  test('a Play install offers the Play page and, past the threshold, '
      'the card', () async {
    final rating = provider();
    await rating.load();

    expect(rating.ratingPage, appUpdatePageUri('android'));
    expect(rating.storeName, 'Google Play');
    expect(rating.cardDue, isTrue);
  });

  test(
    'a Play install below the threshold keeps the link, not the card',
    () async {
      final few = provider(books: 9);
      await few.load();
      expect(few.ratingPage, isNotNull);
      expect(few.cardDue, isFalse);

      final recent = provider(
        installTime: now.subtract(const Duration(days: 2)),
      );
      await recent.load();
      expect(recent.ratingPage, isNotNull);
      expect(recent.cardDue, isFalse);
    },
  );

  test('without an install date, ten books are enough for the card', () async {
    final rating = provider(noInstallTime: true);
    await rating.load();
    expect(rating.cardDue, isTrue);
  });

  test('an APK installed outside Play gets neither link nor card, and the '
      'library is not counted', () async {
    final rating = provider(installerStore: null, books: 500);
    await rating.load();

    expect(rating.ratingPage, isNull);
    expect(rating.storeName, isNull);
    expect(rating.cardDue, isFalse);
    expect(counts, 0);
  });

  test('the App Store gets the link and never the card', () async {
    final ios = provider(
      platform: 'ios',
      installerStore: 'com.apple',
      books: 500,
    );
    await ios.load();
    expect(ios.ratingPage, appUpdatePageUri('ios'));
    expect(ios.storeName, 'App Store');
    expect(ios.cardDue, isFalse);

    final mac = provider(
      platform: 'macos',
      installerStore: null,
      receipt: true,
      books: 500,
    );
    await mac.load();
    expect(mac.ratingPage, appUpdatePageUri('macos'));
    expect(mac.cardDue, isFalse);
    expect(counts, 0);
  });

  test('TestFlight, a Mac build without receipt, Windows and Linux get '
      'nothing', () async {
    for (final rating in [
      provider(platform: 'ios', installerStore: 'com.apple.testflight'),
      provider(platform: 'macos', installerStore: null),
      provider(platform: 'windows', installerStore: null),
      provider(platform: 'linux', installerStore: null),
      provider(platform: null),
    ]) {
      await rating.load();
      expect(rating.ratingPage, isNull);
      expect(rating.cardDue, isFalse);
    }
  });

  test('an unreadable install source offers nothing', () async {
    final rating = provider(sourceFails: true);
    await rating.load();
    expect(rating.ratingPage, isNull);
    expect(rating.cardDue, isFalse);
  });

  test('opening the page hands the store address to the launcher', () async {
    final rating = provider();
    await rating.load();

    expect(await rating.openRatingPage(), isTrue);
    expect(opened, [appUpdatePageUri('android')]);
  });

  test('opening does nothing when there is no page', () async {
    final rating = provider(installerStore: null);
    await rating.load();

    expect(await rating.openRatingPage(), isFalse);
    expect(opened, isEmpty);
  });

  test('listeners hear the result of the load', () async {
    final rating = provider();
    var notified = 0;
    rating.addListener(() => notified++);
    await rating.load();
    expect(notified, 1);
  });
}
