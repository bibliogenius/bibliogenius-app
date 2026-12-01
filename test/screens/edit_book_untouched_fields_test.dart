import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/data/repositories/book_repository.dart';
import 'package:bibliogenius/data/repositories/collection_repository.dart';
import 'package:bibliogenius/data/repositories/copy_repository.dart';
import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/edit_book_screen.dart';
import 'package:bibliogenius/services/api_service.dart';

import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// The engine can write to a book while its edit form is open: a summary, a
/// publisher, a year or a page count found after the book was saved (ADR-040).
/// The form was loaded before that, so sending back a field the reader never
/// touched would overwrite what just arrived with the old, often empty,
/// value. An untouched field is therefore left out of the update, which
/// keeps the stored value; a field the reader changed, emptied included, is
/// sent.
class _QuietHubDirectoryProvider extends HubDirectoryProvider {
  @override
  void markCatalogDirty() {}

  @override
  Future<void> syncCatalogIfDirty() async {}
}

const _lateFields = [
  'summary',
  'publisher',
  'publication_year',
  'page_count',
  'cover_url',
];

void main() {
  late MockBookRepository bookRepo;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    bookRepo = MockBookRepository();
  });

  Future<void> pumpEdit(WidgetTester tester, Book book) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    bookRepo.mockBook = book;
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(path: '/edit', builder: (_, _) => EditBookScreen(book: book)),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<HubDirectoryProvider>(
            create: (_) => _QuietHubDirectoryProvider(),
          ),
          ChangeNotifierProvider<BookRefreshNotifier>(
            create: (_) => BookRefreshNotifier(),
          ),
          Provider<BookRepository>.value(value: bookRepo),
          Provider<CollectionRepository>.value(
            value: MockCollectionRepository(),
          ),
          Provider<CopyRepository>.value(value: MockCopyRepository()),
          Provider<ApiService>.value(value: MockApiService()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/edit');
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.check).first);
    await tester.pumpAndSettle();
  }

  testWidgets('fields the reader did not touch are left out of the update', (
    tester,
  ) async {
    await pumpEdit(tester, Book(id: 'b1', title: 'La Peste'));

    await save(tester);

    final update = bookRepo.lastUpdate!;
    expect(update['title'], 'La Peste');
    for (final field in _lateFields) {
      expect(update.containsKey(field), isFalse, reason: field);
    }
  });

  testWidgets('a field the reader filled in is sent', (tester) async {
    await pumpEdit(tester, Book(id: 'b1', title: 'La Peste'));

    await tester.enterText(
      find.byKey(const Key('summaryField')),
      'A town under quarantine.',
    );
    await save(tester);

    final update = bookRepo.lastUpdate!;
    expect(update['summary'], 'A town under quarantine.');
    expect(update.containsKey('publisher'), isFalse);
  });

  testWidgets('a field the reader emptied is sent empty', (tester) async {
    await pumpEdit(
      tester,
      Book(
        id: 'b1',
        title: 'La Peste',
        summary: 'A town under quarantine.',
        publisher: 'Gallimard',
        publicationYear: 1947,
        pageCount: 320,
        coverUrl: 'https://inventaire.io/img/entities/abc',
      ),
    );

    await tester.enterText(find.byKey(const Key('summaryField')), '');
    await save(tester);

    final update = bookRepo.lastUpdate!;
    expect(update.containsKey('summary'), isTrue);
    expect(update['summary'], '');
    // The others were shown and left alone.
    expect(update.containsKey('cover_url'), isFalse);
    expect(update.containsKey('publisher'), isFalse);
    expect(update.containsKey('publication_year'), isFalse);
    expect(update.containsKey('page_count'), isFalse);
  });
}
