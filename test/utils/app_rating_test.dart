import 'package:bibliogenius/utils/app_rating.dart';
import 'package:bibliogenius/utils/app_update.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('appRatingPageUri', () {
    test('an Android install from Google Play gets the Play page', () {
      expect(
        appRatingPageUri('android', installerStore: 'com.android.vending'),
        appUpdatePageUri('android'),
      );
    });

    test('an Android install from anywhere else gets nothing', () {
      for (final installer in [
        null,
        '',
        'org.fdroid.fdroid',
        'com.google.android.packageinstaller',
        'com.amazon.venezia',
      ]) {
        expect(
          appRatingPageUri('android', installerStore: installer),
          isNull,
          reason: '$installer',
        );
      }
    });

    test('an iOS install from the App Store gets the App Store page', () {
      expect(
        appRatingPageUri('ios', installerStore: 'com.apple'),
        appUpdatePageUri('ios'),
      );
    });

    test('TestFlight, the simulator and an unknown source get nothing', () {
      for (final installer in [
        null,
        'com.apple.testflight',
        'com.apple.simulator',
      ]) {
        expect(
          appRatingPageUri('ios', installerStore: installer),
          isNull,
          reason: '$installer',
        );
      }
    });

    test('macOS goes by the Mac App Store receipt', () {
      expect(
        appRatingPageUri('macos', hasMacAppStoreReceipt: true),
        appUpdatePageUri('macos'),
      );
      expect(appRatingPageUri('macos'), isNull);
      // The installer name says nothing on macOS.
      expect(appRatingPageUri('macos', installerStore: 'com.apple'), isNull);
    });

    test('Windows, Linux and the web never get a page', () {
      for (final platform in ['windows', 'linux', null, '']) {
        expect(
          appRatingPageUri(
            platform,
            installerStore: 'com.android.vending',
            hasMacAppStoreReceipt: true,
          ),
          isNull,
          reason: '$platform',
        );
      }
    });
  });

  group('appRatingStoreName', () {
    test('names the store of each platform that has a page', () {
      expect(appRatingStoreName('android'), 'Google Play');
      expect(appRatingStoreName('ios'), 'App Store');
      expect(appRatingStoreName('macos'), 'App Store');
      expect(appRatingStoreName('windows'), isNull);
      expect(appRatingStoreName('linux'), isNull);
      expect(appRatingStoreName(null), isNull);
    });
  });

  group('macAppStoreReceiptPath', () {
    test('sits in the bundle, next to the folder of the executable', () {
      expect(
        macAppStoreReceiptPath(
          '/Applications/BiblioGenius.app/Contents/MacOS/BiblioGenius',
        ),
        '/Applications/BiblioGenius.app/Contents/_MASReceipt/receipt',
      );
    });
  });

  group('appRatingCardDue', () {
    final now = DateTime(2026, 12, 19, 12);

    test('needs ten books and seven days', () {
      expect(
        appRatingCardDue(
          bookCount: 10,
          installTime: now.subtract(const Duration(days: 7)),
          now: now,
        ),
        isTrue,
      );
    });

    test('nine books are not enough, however old the install', () {
      expect(
        appRatingCardDue(
          bookCount: 9,
          installTime: now.subtract(const Duration(days: 400)),
          now: now,
        ),
        isFalse,
      );
    });

    test('six days are not enough, however large the library', () {
      expect(
        appRatingCardDue(
          bookCount: 300,
          installTime: now.subtract(const Duration(days: 6, hours: 23)),
          now: now,
        ),
        isFalse,
      );
    });

    test('without an install date, ten books are enough', () {
      expect(
        appRatingCardDue(bookCount: 10, installTime: null, now: now),
        isTrue,
      );
      expect(
        appRatingCardDue(bookCount: 9, installTime: null, now: now),
        isFalse,
      );
    });

    test('an install date in the future is not seven days old', () {
      expect(
        appRatingCardDue(
          bookCount: 50,
          installTime: now.add(const Duration(days: 30)),
          now: now,
        ),
        isFalse,
      );
    });
  });
}
