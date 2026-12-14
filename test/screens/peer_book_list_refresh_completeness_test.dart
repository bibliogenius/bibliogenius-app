import 'package:flutter_test/flutter_test.dart';

import 'package:bibliogenius/screens/peer_book_list_screen.dart';

void main() {
  group('isCompleteCatalogueRefresh (full background refresh)', () {
    test('every announced book arrived: the refresh is a full snapshot', () {
      expect(
        isCompleteCatalogueRefresh(receivedCount: 120, announcedTotal: 120),
        isTrue,
      );
    });

    test('a page that came back empty mid-loop is not a full snapshot', () {
      // A failed page answers "no books, nothing more" without an error. The
      // loop stops there: caching the first pages as the whole catalogue
      // would prune every book of the pages that never arrived.
      expect(
        isCompleteCatalogueRefresh(receivedCount: 50, announcedTotal: 120),
        isFalse,
      );
    });

    test('more books than announced is not trusted either', () {
      // The catalogue moved under the page offsets (a book added on the peer
      // while the loop ran): some rows may be doubled and others skipped.
      expect(
        isCompleteCatalogueRefresh(receivedCount: 121, announcedTotal: 120),
        isFalse,
      );
    });

    test('an empty library is a complete, empty snapshot', () {
      expect(
        isCompleteCatalogueRefresh(receivedCount: 0, announcedTotal: 0),
        isTrue,
      );
    });
  });
}
