import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/data/repositories/book_repository.dart';
import 'package:bibliogenius/data/repositories/collection_repository.dart';
import 'package:bibliogenius/data/repositories/copy_repository.dart';
import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/providers/book_completion_provider.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/flash_message_provider.dart';
import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/add_book_screen.dart';
import 'package:bibliogenius/screens/edit_book_screen.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/utils/book_status.dart';

import '../helpers/book_completion.dart';
import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// With inventory statuses on (the librarian preset), the book forms must
/// only ever send a reading status the engine stores. The cataloguing
/// vocabulary (`available`, `checked_out`...) describes a copy, and the
/// engine's write gate refuses it on a book: a form that sent `available`
/// made every creation and every edit fail.
class _QuietHubDirectoryProvider extends HubDirectoryProvider {
  @override
  void markCatalogDirty() {}

  @override
  Future<void> syncCatalogIfDirty() async {}
}

/// Every value `books.reading_status` may hold.
final _storableStatuses = individualStatuses.map((s) => s.value).toSet();

void main() {
  late MockBookRepository bookRepo;
  late BookCompletionProvider completion;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dotenv.testLoad();
    bookRepo = MockBookRepository();
    completion = testBookCompletionProvider(FakeBookFillFfi());
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    bool inventory = true,
  }) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(path: '/form', builder: (_, _) => screen),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(
            create: (_) =>
                ThemeProvider()..setInventoryStatusesEnabled(inventory),
          ),
          ChangeNotifierProvider<HubDirectoryProvider>(
            create: (_) => _QuietHubDirectoryProvider(),
          ),
          ChangeNotifierProvider<BookRefreshNotifier>(
            create: (_) => BookRefreshNotifier(),
          ),
          ChangeNotifierProvider<FlashMessageProvider>(
            create: (_) => FlashMessageProvider(),
          ),
          ChangeNotifierProvider<BookCompletionProvider>.value(
            value: completion,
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
    router.push('/form');
    await tester.pumpAndSettle();
  }

  /// Put the provider away before the body returns: a wait it started would
  /// otherwise be a timer still pending when the binding checks.
  void testForm(String description, Future<void> Function(WidgetTester) body) {
    testWidgets(description, (tester) async {
      await body(tester);
      completion.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testForm('the add form creates the book without a reading status', (
    tester,
  ) async {
    await pumpScreen(tester, const AddBookScreen());

    await tester.enterText(find.byKey(const Key('titleField')), 'La Peste');
    await tester.tap(find.byKey(const Key('saveBookButton')).first);
    await tester.pumpAndSettle();

    expect(bookRepo.lastCreate, isNotNull);
    expect(bookRepo.lastCreate!['reading_status'], noReadingStatus);
  });

  // The section is looked for by its heading, in both modes: the same finder
  // that proves it gone with inventory statuses on proves it there without.
  final statusSection = find.text('status_label');

  for (final inventory in [false, true]) {
    final expected = inventory ? findsNothing : findsOneWidget;

    testForm('the add form shows the status section to a reader only '
        '(inventory: $inventory)', (tester) async {
      await pumpScreen(tester, const AddBookScreen(), inventory: inventory);

      expect(statusSection, expected);
    });

    testForm('the edit form shows the status section to a reader only '
        '(inventory: $inventory)', (tester) async {
      final book = Book(id: 'b1', title: 'La Peste', readingStatus: 'read');
      bookRepo.mockBook = book;
      await pumpScreen(
        tester,
        EditBookScreen(book: book),
        inventory: inventory,
      );

      expect(statusSection, expected);
    });
  }

  testForm('a reader still creates the book as "to read"', (tester) async {
    await pumpScreen(tester, const AddBookScreen(), inventory: false);

    await tester.enterText(find.byKey(const Key('titleField')), 'La Peste');
    await tester.tap(find.byKey(const Key('saveBookButton')).first);
    await tester.pumpAndSettle();

    expect(bookRepo.lastCreate!['reading_status'], 'to_read');
  });

  for (final stored in ['read', noReadingStatus]) {
    testForm('the edit form sends back the stored status "$stored" untouched', (
      tester,
    ) async {
      final book = Book(id: 'b1', title: 'La Peste', readingStatus: stored);
      bookRepo.mockBook = book;
      await pumpScreen(tester, EditBookScreen(book: book));

      await tester.tap(find.byIcon(Icons.check).first);
      await tester.pumpAndSettle();

      expect(bookRepo.lastUpdate, isNotNull);
      expect(bookRepo.lastUpdate!['reading_status'], stored);
    });
  }

  testForm('the edit form never sends a value the engine refuses', (
    tester,
  ) async {
    // A value outside every vocabulary, as an older build could have left.
    final book = Book(id: 'b1', title: 'La Peste', readingStatus: 'available');
    bookRepo.mockBook = book;
    await pumpScreen(tester, EditBookScreen(book: book));

    await tester.tap(find.byIcon(Icons.check).first);
    await tester.pumpAndSettle();

    expect(_storableStatuses, contains(bookRepo.lastUpdate!['reading_status']));
  });
}
