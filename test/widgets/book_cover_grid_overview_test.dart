import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/theme/app_design.dart';
import 'package:bibliogenius/utils/book_status.dart';
import 'package:bibliogenius/widgets/book_cover_card.dart';
import 'package:bibliogenius/widgets/book_cover_grid.dart';
import 'package:bibliogenius/widgets/dashboard_section.dart';
import 'package:bibliogenius/widgets/status_icon_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The library overview: one row of covers per state, a link to the full list
// when the row cannot show it all, the bare count when it does.
void main() {
  Book book(String id, String? status) => Book(
    id: id,
    title: 'Book $id',
    author: 'Author',
    owned: true,
    readingStatus: status,
  );

  group('shouldShowOverview', () {
    bool shows({
      bool chosen = true,
      bool inventoryStatuses = false,
      bool selecting = false,
      bool statusFiltered = false,
      bool searching = false,
      bool shelfFiltered = false,
    }) => shouldShowOverview(
      chosen: chosen,
      inventoryStatuses: inventoryStatuses,
      selecting: selecting,
      statusFiltered: statusFiltered,
      searching: searching,
      shelfFiltered: shelfFiltered,
    );

    test('shows while browsing the whole library', () {
      expect(shows(), isTrue);
    });

    test('never when the reader chose every book', () {
      expect(shows(chosen: false), isFalse);
    });

    test('never with inventory statuses, which replace the reading ones', () {
      expect(shows(inventoryStatuses: true), isFalse);
    });

    test('never in selection mode, where "select all" takes every book', () {
      expect(shows(selecting: true), isFalse);
    });

    test('never under a status filter, a search or a shelf', () {
      expect(shows(statusFiltered: true), isFalse);
      expect(shows(searching: true), isFalse);
      expect(shows(shelfFiltered: true), isFalse);
    });
  });

  Future<void> pumpOverview(
    WidgetTester tester,
    List<MapEntry<String, List<Book>>> sections, {
    Size size = const Size(800, 3000),
    double textScale = 1,
    void Function(String status)? onSeeAll,
    void Function(Book book, String status)? onStatusChanged,
  }) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider<ThemeProvider>.value(
        value: ThemeProvider(),
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
            ),
            child: Scaffold(
              body: BookCoverGrid(
                books: [for (final s in sections) ...s.value],
                overviewSections: sections,
                onBookTap: (_) {},
                onStatusChanged: onStatusChanged,
                onSeeAllStatus: onSeeAll ?? (_) {},
              ),
            ),
          ),
        ),
      ),
    );
  }

  Finder header(String status) =>
      find.byKey(ValueKey('statusSectionHeader:$status'));

  testWidgets('one header per section, the title alone', (tester) async {
    await pumpOverview(tester, [
      MapEntry('reading', [book('a', 'reading')]),
      MapEntry('read', [book('b', 'read')]),
    ]);

    // No translations loaded in tests: the header shows the key.
    expect(find.text('reading_status_reading'), findsOneWidget);
    expect(find.text('reading_status_read'), findsOneWidget);
    expect(find.text('Book a'), findsOneWidget);
    expect(find.text('Book b'), findsOneWidget);
  });

  testWidgets('a section shows one row, its link opens the rest', (
    tester,
  ) async {
    final seeAll = <String>[];
    // 800 px wide at the default cover size fits 5 columns.
    await pumpOverview(tester, [
      MapEntry('reading', [
        for (var i = 0; i < 12; i++) book('r$i', 'reading'),
      ]),
    ], onSeeAll: seeAll.add);

    expect(find.byType(BookCoverCard), findsNWidgets(5));
    expect(find.text('Book r4'), findsOneWidget);
    expect(find.text('Book r5'), findsNothing);

    await tester.tap(find.text('overview_see_all_books'));
    expect(seeAll, ['reading']);
  });

  testWidgets('the row follows the grid columns on a narrow phone', (
    tester,
  ) async {
    // A 360 dp phone: medium covers take 3 columns there.
    await pumpOverview(tester, [
      MapEntry('reading', [
        for (var i = 0; i < 12; i++) book('r$i', 'reading'),
      ]),
    ], size: const Size(360, 3000));

    expect(find.byType(BookCoverCard), findsNWidgets(3));
  });

  testWidgets('a row that shows every book says the count, with no link', (
    tester,
  ) async {
    await pumpOverview(tester, [
      MapEntry('wanting', [book('w1', 'wanting'), book('w2', 'wanting')]),
    ]);

    expect(find.byType(SeeAllLink), findsNothing);
    expect(
      find.descendant(
        of: header('wanting'),
        matching: find.text('dashboard_books_count_plural'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the link is the plain text one, named for its section', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpOverview(tester, [
      MapEntry('to_read', [for (var i = 0; i < 6; i++) book('t$i', 'to_read')]),
    ]);

    final link = tester.widget<SeeAllLink>(find.byType(SeeAllLink));
    expect(link.pill, isFalse);
    expect(
      find.bySemanticsLabel('overview_see_all_books, reading_status_to_read'),
      findsOneWidget,
    );
    // The header is heard once, title and size together.
    expect(
      find.bySemanticsLabel(
        'reading_status_to_read, dashboard_books_count_plural',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('each header wears the pill of its state', (tester) async {
    await pumpOverview(tester, [
      MapEntry('reading', [book('a', 'reading')]),
      MapEntry('lent', [book('l', 'read')]),
      MapEntry('uncategorized', [book('n', null)]),
    ]);

    StatusIconPill headerPill(String status) => tester.widget<StatusIconPill>(
      find.descendant(
        of: header(status),
        matching: find.byType(StatusIconPill),
      ),
    );

    expect(headerPill('reading').status?.value, 'reading');
    expect(headerPill('reading').onTap, isNull);
    expect(headerPill('lent').status, lentStatus);
    expect(headerPill('uncategorized').status?.value, noReadingStatus);
  });

  testWidgets('covers drop the pill of a reading state, keep it on loan', (
    tester,
  ) async {
    await pumpOverview(tester, [
      MapEntry('reading', [book('r', 'reading')]),
      MapEntry('lent', [book('l', 'read')]),
    ], onStatusChanged: (_, _) {});

    Finder coverPill(String title) => find.descendant(
      of: find.ancestor(
        of: find.text(title),
        matching: find.byType(BookCoverCard),
      ),
      matching: find.byType(StatusIconPill),
    );

    // "Reading" is said by the header; a lent book may be read or not, its
    // cover keeps telling.
    expect(coverPill('Book r'), findsNothing);
    expect(coverPill('Book l'), findsOneWidget);
  });

  testWidgets('a header without the link stands as tall as one with it', (
    tester,
  ) async {
    await pumpOverview(tester, [
      MapEntry('reading', [for (var i = 0; i < 6; i++) book('r$i', 'reading')]),
      MapEntry('read', [book('d', 'read')]),
    ]);

    expect(tester.getSize(header('reading')).height, greaterThanOrEqualTo(44));
    expect(
      tester.getSize(header('read')).height,
      tester.getSize(header('reading')).height,
    );
  });

  testWidgets('at 200 % text on a phone the link drops below the title', (
    tester,
  ) async {
    await pumpOverview(
      tester,
      [
        MapEntry('to_read', [
          for (var i = 0; i < 6; i++) book('t$i', 'to_read'),
        ]),
      ],
      size: const Size(360, 3000),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    final title = tester.getRect(find.text('reading_status_to_read'));
    final link = tester.getRect(find.byType(SeeAllLink));
    expect(link.top, greaterThanOrEqualTo(title.bottom));
  });

  testWidgets('the first header sits close under the filter, the others '
      'keep their gap', (tester) async {
    await pumpOverview(tester, [
      MapEntry('reading', [book('a', 'reading')]),
      MapEntry('read', [book('b', 'read')]),
    ]);

    final gridTop = tester.getTopLeft(find.byType(BookCoverGrid)).dy;
    final firstHeaderTop = tester.getTopLeft(header('reading')).dy;
    // The filter bar above already pads itself: a full section gap on top
    // of it left a hole between the filter and the first row.
    expect(firstHeaderTop - gridTop, AppDesign.spacingXs);

    final firstRowBottom = tester
        .getBottomLeft(find.byType(BookCoverCard).first)
        .dy;
    final secondHeaderTop = tester.getTopLeft(header('read')).dy;
    // Between two sections: the row's bottom inset plus the section gap.
    expect(secondHeaderTop - firstRowBottom, 8 + AppDesign.spacingLg);
  });

  testWidgets('no section at all shows the empty state', (tester) async {
    await pumpOverview(tester, const []);

    expect(find.text('no_books_found'), findsOneWidget);
  });
}
