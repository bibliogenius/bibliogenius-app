import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/widgets/book_cover_card.dart';
import 'package:bibliogenius/widgets/book_cover_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The covers grid builds its tiles three screens ahead of the visible area,
// so a cover has already been read and decoded when scrolling brings it in,
// and does not appear on screen as a fallback tile that the image then
// replaces.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // No reading status: grouped, they all fall in the "other" section, which
  // is shown in full.
  final books = [
    for (var i = 0; i < 90; i++)
      Book(id: '$i', title: 'Book $i', author: 'Author', owned: true),
  ];

  Future<Set<String?>> builtIds(
    WidgetTester tester, {
    required bool grouped,
  }) async {
    // A 375 pt phone: 3 columns of ~104 pt tiles, about 176 pt per row, so
    // the screen shows a little under five rows.
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider<ThemeProvider>(
        create: (_) => ThemeProvider(),
        child: MaterialApp(
          home: Scaffold(
            body: BookCoverGrid(
              books: books,
              onBookTap: (_) {},
              groupByReadingStatus: grouped,
            ),
          ),
        ),
      ),
    );
    return tester
        .widgetList<BookCoverCard>(
          find.byType(BookCoverCard, skipOffstage: false),
        )
        .map((card) => card.book.id)
        .toSet();
  }

  // Row 15 starts about 2500 pt down: past a single screen ahead of the
  // bottom edge, within the three the grid builds.
  const rowFifteen = '42';
  // Row 21 starts about 3550 pt down: more than three screens ahead.
  const rowTwentyOne = '60';

  testWidgets('the plain grid builds three screens of covers ahead', (
    tester,
  ) async {
    final ids = await builtIds(tester, grouped: false);

    expect(ids, contains(rowFifteen));
    expect(ids, isNot(contains(rowTwentyOne)));
  });

  testWidgets(
    'the grid grouped by status builds three screens of covers ahead',
    (tester) async {
      final ids = await builtIds(tester, grouped: true);

      expect(ids, contains(rowFifteen));
      expect(ids, isNot(contains(rowTwentyOne)));
    },
  );
}
