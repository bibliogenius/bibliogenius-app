import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/data/repositories/book_repository.dart';
import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/models/book_sequence.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/publisher_screen.dart';
import 'package:bibliogenius/services/translation_service.dart';

import '../helpers/mock_repositories.dart';

/// The publisher page: the library's own books from one publisher, opened
/// from a book page. What is pinned here: the selection happens app-side
/// (no publisher filter crosses the FFI) with the key the publisher field's
/// suggestions use, so spellings that differ only by case, accents or
/// spacing land on the same page, and a book opened here steps through the
/// publisher's books.
void main() {
  late ThemeProvider theme;
  late MockBookRepository books;
  late BookRefreshNotifier refresh;

  Book book(String id, String title, String? publisher) =>
      Book(id: id, title: title, author: 'Someone', publisher: publisher);

  Widget harness(String publisherName, {void Function(Object?)? onBookRoute}) {
    final page = MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: theme),
        Provider<BookRepository>.value(value: books),
        ChangeNotifierProvider<BookRefreshNotifier>.value(value: refresh),
      ],
      child: PublisherScreen(publisherName: publisherName),
    );
    return MaterialApp.router(
      routerConfig: GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => page),
          GoRoute(
            path: '/books/:id',
            builder: (_, state) {
              onBookRoute?.call(state.extra);
              return const Scaffold();
            },
          ),
        ],
      ),
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    theme = ThemeProvider();
    refresh = BookRefreshNotifier();
    books = MockBookRepository()
      ..mockBooks = [
        book('b1', 'La Modification', 'Éditions de Minuit'),
        book('b2', "L'Etranger", 'Gallimard'),
        book('b3', 'Molloy', ' editions  de minuit '),
        book('b4', 'Sans éditeur', null),
        book('b5', 'Le Petit Prince', 'Gallimard Jeunesse'),
      ];
    TranslationService.setPoTranslationsForTest({
      'en': {
        'publisher_page_in_library': 'In your library ({count})',
        'publisher_page_no_local_books':
            'No book from this publisher in your library.',
        'untitled_book': 'Untitled',
      },
    });
  });

  testWidgets('lists the publisher books, every spelling of the name', (
    tester,
  ) async {
    await tester.pumpWidget(harness('Éditions de Minuit'));
    await tester.pumpAndSettle();

    expect(find.text('Éditions de Minuit'), findsOneWidget);
    expect(find.text('In your library (2)'), findsOneWidget);
    expect(find.text('La Modification'), findsOneWidget);
    expect(find.text('Molloy'), findsOneWidget);
    expect(find.text("L'Etranger"), findsNothing);
    expect(find.text('Sans éditeur'), findsNothing);
  });

  testWidgets('a longer name is another publisher', (tester) async {
    await tester.pumpWidget(harness('Gallimard'));
    await tester.pumpAndSettle();

    expect(find.text('In your library (1)'), findsOneWidget);
    expect(find.text("L'Etranger"), findsOneWidget);
    expect(find.text('Le Petit Prince'), findsNothing);
  });

  testWidgets('the page title is a heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(harness('Gallimard'));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.text('Gallimard')),
      matchesSemantics(label: 'Gallimard', isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('a book opened here steps through the publisher books', (
    tester,
  ) async {
    Object? extra;
    await tester.pumpWidget(
      harness('Éditions de Minuit', onBookRoute: (e) => extra = e),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Molloy'));
    await tester.pumpAndSettle();

    expect(extra, isA<BookSequence>());
    final sequence = extra as BookSequence;
    expect(sequence.current.id, 'b3');
    expect(sequence.previous?.id, 'b1');
    expect(sequence.next, isNull);
  });

  testWidgets('says so when no book of the library has this publisher', (
    tester,
  ) async {
    await tester.pumpWidget(harness('Seuil'));
    await tester.pumpAndSettle();

    expect(find.text('In your library (0)'), findsOneWidget);
    expect(
      find.text('No book from this publisher in your library.'),
      findsOneWidget,
    );
  });

  testWidgets('a book changed elsewhere is shown changed on return', (
    tester,
  ) async {
    await tester.pumpWidget(harness('Gallimard'));
    await tester.pumpAndSettle();
    expect(find.text("L'Etranger"), findsOneWidget);

    // The book page saves an edit, then signals it on the way back.
    books.mockBooks = [
      book('b2', "L'Étranger (Folio)", 'Gallimard'),
      book('b6', 'La Peste', 'Gallimard'),
    ];
    refresh.refresh();
    await tester.pumpAndSettle();

    expect(find.text("L'Etranger"), findsNothing);
    expect(find.text("L'Étranger (Folio)"), findsOneWidget);
    expect(find.text('La Peste'), findsOneWidget);
    expect(find.text('In your library (2)'), findsOneWidget);
  });

  testWidgets('a book deleted elsewhere leaves the page', (tester) async {
    await tester.pumpWidget(harness('Gallimard'));
    await tester.pumpAndSettle();

    books.mockBooks = [];
    refresh.refresh();
    await tester.pumpAndSettle();

    expect(find.text("L'Etranger"), findsNothing);
    expect(find.text('In your library (0)'), findsOneWidget);
  });
}
