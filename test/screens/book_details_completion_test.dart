import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/audio/providers/audio_provider.dart';
import 'package:bibliogenius/data/repositories/book_repository.dart';
import 'package:bibliogenius/data/repositories/collection_repository.dart';
import 'package:bibliogenius/data/repositories/contact_repository.dart';
import 'package:bibliogenius/data/repositories/copy_repository.dart';
import 'package:bibliogenius/data/repositories/loan_repository.dart';
import 'package:bibliogenius/data/repositories/recommendation_repository.dart';
import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/models/discovery.dart';
import 'package:bibliogenius/models/recommendation.dart';
import 'package:bibliogenius/providers/book_completion_provider.dart';
import 'package:bibliogenius/providers/book_note_provider.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/favorites_provider.dart';
import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/providers/ownership_preference_provider.dart';
import 'package:bibliogenius/providers/recommendation_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/book_details_screen.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/services/translation_service.dart';

import '../helpers/book_completion.dart';
import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// A book is saved before the slow sources answered, and the engine adds its
/// summary afterwards (ADR-040). The book page is the one place that says so:
/// it shows the wait where the summary will land, shows the summary the
/// moment it arrives without being reopened, and lets the reader take the
/// addition back while they are still on the page.
class _FakeRecommendationRepository implements RecommendationRepository {
  @override
  Future<List<Recommendation>> getBookRecommendations(
    String bookId, {
    int? limit,
  }) async => const [];

  @override
  Future<PersonalRecommendations?> getPersonalRecommendations({
    int? limit,
  }) async => null;

  @override
  Future<DiscoveryLookupInputs?> getDiscoveryLookupInputs() async => null;
}

const _catalogue = {
  'en': {
    'book_summary': 'Summary',
    'menu_edit': 'Edit',
    'book_summary_searching': 'Looking for a summary…',
    'book_auto_added_label': 'Added automatically',
    'action_undo': 'Undo',
    'book_summary_added_announcement': 'Summary added automatically.',
    'book_auto_added_undone': 'Automatic addition undone.',
    'completeness_undo_kept': 'Your entries were kept',
  },
};

const _isbn = '9782070368228';

Book _book({String? summary, String? publisher}) => Book(
  id: 'b1',
  title: 'The Anomaly',
  author: 'Herve Le Tellier',
  isbn: _isbn,
  summary: summary,
  publisher: publisher,
);

void main() {
  late MockBookRepository books;
  late MockCollectionRepository collections;
  late FakeBookFillFfi ffi;
  late BookCompletionProvider completion;
  late List<String> announcements;

  Widget harness(Book book) {
    books.mockBook = book;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider()..setLocaleSync(const Locale('en')),
        ),
        ChangeNotifierProvider<OwnershipPreferenceProvider>(
          create: (_) => OwnershipPreferenceProvider(),
        ),
        ChangeNotifierProvider<FavoritesProvider>(
          create: (_) => FavoritesProvider(collections, BookRefreshNotifier()),
        ),
        ChangeNotifierProvider<RecommendationProvider>(
          create: (_) => RecommendationProvider(
            _FakeRecommendationRepository(),
            BookRefreshNotifier(),
          ),
        ),
        ChangeNotifierProvider<BookCompletionProvider>.value(value: completion),
        Provider<ApiService>.value(value: MockApiService()),
        Provider<BookRepository>.value(value: books),
        Provider<CopyRepository>.value(value: MockCopyRepository()),
        Provider<CollectionRepository>.value(value: collections),
        Provider<ContactRepository>.value(value: MockContactRepository()),
        Provider<LoanRepository>.value(value: MockLoanRepository()),
        Provider<RecommendationRepository>.value(
          value: _FakeRecommendationRepository(),
        ),
        ChangeNotifierProvider<AudioProvider>(create: (_) => AudioProvider()),
        ChangeNotifierProvider<BookNoteProvider>(
          create: (_) => BookNoteProvider(),
        ),
        ChangeNotifierProvider<HubDirectoryProvider>(
          create: (_) => HubDirectoryProvider(ffi: FfiService()),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) =>
                  BookDetailsScreen(book: book, bookId: book.id!),
            ),
            // Stands for the edit form: one button that saves and returns.
            GoRoute(
              path: '/books/:id/edit',
              builder: (context, _) => Scaffold(
                body: TextButton(
                  onPressed: () => context.pop(true),
                  child: const Text('save-edit'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Settles without `pumpAndSettle`: the page carries lazy sections whose
  /// futures never complete under test, and the wait line spins.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> open(WidgetTester tester, Book book) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        final data = (message as Map)['data'] as Map?;
        final text = data?['message'];
        if (message['type'] == 'announce' && text is String) {
          announcements.add(text);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(
            SystemChannels.accessibility,
            null,
          ),
    );
    await tester.pumpWidget(harness(book));
    await settle(tester);
  }

  /// The engine answers, and the stored book now carries what it added.
  Future<void> fillArrives(
    WidgetTester tester,
    List<String> fields,
    Book stored,
  ) async {
    books.mockBook = stored;
    ffi.answer('b1', fields);
    await settle(tester);
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({'languageCode': 'en'});
    books = MockBookRepository();
    collections = MockCollectionRepository();
    ffi = FakeBookFillFfi();
    completion = testBookCompletionProvider(ffi);
    announcements = [];
    TranslationService.setPoTranslationsForTest(_catalogue);
  });

  tearDown(() {
    TranslationService.setPoTranslationsForTest({});
  });

  /// A test whose provider is put away before the body returns: its waiting
  /// timer would otherwise still be pending when the binding checks.
  void testPage(String description, Future<void> Function(WidgetTester) body) {
    testWidgets(description, (tester) async {
      await body(tester);
      completion.dispose();
    });
  }

  testPage('a book with no summary and nothing pending shows no summary '
      'section', (tester) async {
    await open(tester, _book());

    expect(find.text('Summary'), findsNothing);
    expect(find.text('Looking for a summary…'), findsNothing);
  });

  testPage('while the engine looks, the page says so where the summary '
      'will land', (tester) async {
    completion.request('b1', isbn: _isbn);
    await open(tester, _book());

    expect(find.text('Summary'), findsOneWidget);
    expect(find.text('Looking for a summary…'), findsOneWidget);
    expect(find.text('Added automatically'), findsNothing);
  });

  testPage('a book that already has a summary shows no wait', (tester) async {
    completion.request('b1', isbn: _isbn);
    await open(tester, _book(summary: 'Typed by the reader.'));

    expect(find.text('Typed by the reader.'), findsOneWidget);
    expect(find.text('Looking for a summary…'), findsNothing);
  });

  testPage('the summary appears on the open page, with its notice, and is '
      'announced', (tester) async {
    completion.request('b1', isbn: _isbn);
    await open(tester, _book());

    await fillArrives(tester, [
      'summary',
      'publisher',
    ], _book(summary: 'A plane lands twice.', publisher: 'Gallimard'));

    expect(find.text('A plane lands twice.'), findsOneWidget);
    expect(find.text('Looking for a summary…'), findsNothing);
    expect(find.text('Added automatically'), findsOneWidget);
    expect(find.byKey(const Key('autoAddedUndoButton')), findsOneWidget);
    expect(announcements, ['Summary added automatically.']);
  });

  testPage('nothing found: the wait leaves without a word', (tester) async {
    completion.request('b1', isbn: _isbn);
    await open(tester, _book());

    await fillArrives(tester, const [], _book());

    expect(find.text('Summary'), findsNothing);
    expect(find.text('Looking for a summary…'), findsNothing);
    expect(find.text('Added automatically'), findsNothing);
    expect(announcements, isEmpty);
  });

  testPage('a fill that added no summary stays silent on the page', (
    tester,
  ) async {
    completion.request('b1', isbn: _isbn);
    await open(tester, _book(summary: 'Typed by the reader.'));

    await fillArrives(tester, [
      'publisher',
    ], _book(summary: 'Typed by the reader.', publisher: 'Gallimard'));

    expect(find.text('Added automatically'), findsNothing);
    expect(announcements, isEmpty);
    // The page still picked up the new field.
    expect(find.text('Gallimard'), findsWidgets);
  });

  testPage('undo takes the addition back and says so', (tester) async {
    completion.request('b1', isbn: _isbn);
    await open(tester, _book());
    await fillArrives(tester, [
      'summary',
    ], _book(summary: 'A plane lands twice.'));
    announcements.clear();

    books.mockBook = _book();
    await tester.tap(find.byKey(const Key('autoAddedUndoButton')));
    await settle(tester);

    expect(ffi.undone.single, (batchId: 'batch-b1', bookId: 'b1'));
    expect(find.text('A plane lands twice.'), findsNothing);
    expect(find.text('Added automatically'), findsNothing);
    expect(find.text('Summary'), findsNothing);
    expect(announcements, ['Automatic addition undone.']);
  });

  testPage('a failed undo leaves the notice, to be tried again', (
    tester,
  ) async {
    completion.request('b1', isbn: _isbn);
    await open(tester, _book());
    await fillArrives(tester, [
      'summary',
    ], _book(summary: 'A plane lands twice.'));
    announcements.clear();

    ffi.undoAnswer = null;
    await tester.tap(find.byKey(const Key('autoAddedUndoButton')));
    await settle(tester);

    expect(find.text('A plane lands twice.'), findsOneWidget);
    expect(find.byKey(const Key('autoAddedUndoButton')), findsOneWidget);
    expect(announcements, isEmpty);
  });

  testPage('an undo that reverted nothing says the entries were kept', (
    tester,
  ) async {
    completion.request('b1', isbn: _isbn);
    await open(tester, _book());
    await fillArrives(tester, [
      'summary',
    ], _book(summary: 'A plane lands twice.'));
    announcements.clear();

    ffi.undoAnswer = 0;
    await tester.tap(find.byKey(const Key('autoAddedUndoButton')));
    await settle(tester);

    expect(find.text('Your entries were kept'), findsOneWidget);
    expect(find.text('Added automatically'), findsNothing);
    expect(announcements, isEmpty);
  });

  testPage('a summary rewritten by the reader loses the notice', (
    tester,
  ) async {
    completion.request('b1', isbn: _isbn);
    await open(tester, _book());
    await fillArrives(tester, [
      'summary',
    ], _book(summary: 'A plane lands twice.'));
    expect(find.text('Added automatically'), findsOneWidget);

    // The reader rewrites the summary in the edit form; the page, still
    // mounted underneath, reloads its book on return.
    books.mockBook = _book(summary: 'My own words.');
    await tester.tap(find.text('Edit').first);
    await settle(tester);
    await tester.tap(find.text('save-edit'));
    await settle(tester);

    expect(find.text('My own words.'), findsOneWidget);
    expect(find.text('Added automatically'), findsNothing);
  });

  testPage('a fill that landed before the page opened is shown, not '
      'announced', (tester) async {
    completion.request('b1', isbn: _isbn);
    await tester.pump();
    ffi.answer('b1', const ['summary']);
    await tester.pump();

    await open(tester, _book(summary: 'A plane lands twice.'));

    expect(find.text('Added automatically'), findsOneWidget);
    expect(announcements, isEmpty);
  });

  testPage('the notice does not outlive the page', (tester) async {
    completion.request('b1', isbn: _isbn);
    await open(tester, _book());
    await fillArrives(tester, [
      'summary',
    ], _book(summary: 'A plane lands twice.'));

    await tester.pumpWidget(const SizedBox());
    await tester.pump();

    expect(completion.addedTo('b1'), isNull);
  });
}
