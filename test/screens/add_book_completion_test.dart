import 'dart:async';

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
import 'package:bibliogenius/services/api_service.dart';

import '../helpers/book_completion.dart';
import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// The add form waits for the fast catalogs only, so the summary field is
/// often still empty when the lookup ends. The form then says the book can be
/// saved as it is, and saving hands the book to the engine, which asks the
/// slow sources and adds what is missing (ADR-040).
class _QuietHubDirectoryProvider extends HubDirectoryProvider {
  @override
  void markCatalogDirty() {}

  @override
  Future<void> syncCatalogIfDirty() async {}
}

/// An ISBN lookup the test can hold open.
class _HeldLookupApiService extends MockApiService {
  Completer<Map<String, dynamic>?>? hold;

  @override
  Future<Map<String, dynamic>?> lookupBook(
    String isbn, {
    Locale? locale,
    List<String>? languages,
    bool waitForEverySource = false,
  }) async {
    final gate = hold;
    if (gate != null) return gate.future;
    return lookupResult;
  }
}

const _isbn = '9782070368228';
const _hint = Key('summaryLaterHint');

void main() {
  late MockBookRepository bookRepo;
  late _HeldLookupApiService api;
  late FakeBookFillFfi ffi;
  late BookCompletionProvider completion;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dotenv.testLoad();
    bookRepo = MockBookRepository();
    api = _HeldLookupApiService()..lookupResult = {'title': 'La Peste'};
    ffi = FakeBookFillFfi();
    completion = testBookCompletionProvider(ffi);
  });

  Future<void> pumpForm(
    WidgetTester tester, {
    String? isbn,
    bool settle = true,
  }) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(
          path: '/form',
          builder: (_, _) => AddBookScreen(isbn: isbn),
        ),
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
          Provider<ApiService>.value(value: api),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/form');
    if (settle) return tester.pumpAndSettle().then((_) {});
    // A lookup held open spins forever: pump fixed frames instead.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
  }

  /// Lets the ISBN field's debounce pass and the lookup answer.
  Future<void> lookupSettles(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('saveBookButton')).first);
    await tester.pumpAndSettle();
  }

  /// Put the provider away before the body returns: the wait it started
  /// would otherwise be a timer still pending when the binding checks.
  void testForm(String description, Future<void> Function(WidgetTester) body) {
    testWidgets(description, (tester) async {
      await body(tester);
      completion.dispose();
    });
  }

  group('the hint under an empty summary', () {
    testForm('shows once the lookup ended without a summary', (tester) async {
      await pumpForm(tester, isbn: _isbn);
      await lookupSettles(tester);

      expect(find.byKey(_hint), findsOneWidget);
    });

    testForm('leaves as soon as a summary is typed', (tester) async {
      await pumpForm(tester, isbn: _isbn);
      await lookupSettles(tester);

      await tester.enterText(
        find.byKey(const Key('summaryField')),
        'A town under quarantine.',
      );
      await tester.pump();

      expect(find.byKey(_hint), findsNothing);
    });

    testForm('is absent when the lookup brought a summary', (tester) async {
      api.lookupResult = {'title': 'La Peste', 'summary': 'A town.'};
      await pumpForm(tester, isbn: _isbn);
      await lookupSettles(tester);

      expect(find.byKey(_hint), findsNothing);
    });

    testForm('is absent without an ISBN: nothing will be looked for', (
      tester,
    ) async {
      await pumpForm(tester);
      await tester.enterText(find.byKey(const Key('titleField')), 'La Peste');
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      expect(find.byKey(_hint), findsNothing);
    });

    testForm('waits for the lookup to end', (tester) async {
      api.hold = Completer<Map<String, dynamic>?>();
      await pumpForm(tester, isbn: _isbn, settle: false);
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.byKey(const Key('summaryField')), findsOneWidget);
      expect(find.byKey(_hint), findsNothing);

      api.hold!.complete({'title': 'La Peste'});
      await tester.pumpAndSettle();
      expect(find.byKey(_hint), findsOneWidget);
    });

    testForm('is absent when no source answered (offline, unknown book)', (
      tester,
    ) async {
      // The lookup answers nothing both offline and for an unknown ISBN.
      api.lookupResult = null;
      await pumpForm(tester, isbn: _isbn);
      await lookupSettles(tester);

      expect(find.byKey(const Key('summaryField')), findsOneWidget);
      expect(find.byKey(_hint), findsNothing);
    });

    testForm('is absent on a book already in the library', (tester) async {
      bookRepo.mockFindByIsbnResult = Book(id: 'dup', title: 'La Peste');
      await pumpForm(tester, isbn: _isbn);
      await lookupSettles(tester);

      expect(find.byKey(_hint), findsNothing);
    });
  });

  group('saving', () {
    testForm('hands a book with an ISBN to the engine', (tester) async {
      await pumpForm(tester, isbn: _isbn);
      await lookupSettles(tester);

      await save(tester);

      expect(bookRepo.lastCreate?['isbn'], _isbn);
      // The id the repository answered with for the created book.
      expect(ffi.asked, ['1']);
    });

    testForm('asks nothing for a book without an ISBN', (tester) async {
      await pumpForm(tester);
      await tester.enterText(find.byKey(const Key('titleField')), 'La Peste');
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      await save(tester);

      expect(bookRepo.lastCreate?['title'], 'La Peste');
      expect(ffi.asked, isEmpty);
    });
  });
}
