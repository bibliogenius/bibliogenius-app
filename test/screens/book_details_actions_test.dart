import 'dart:async';
import 'dart:math' as math;

import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/audio/models/audio_resource.dart';
import 'package:bibliogenius/audio/providers/audio_provider.dart';
import 'package:bibliogenius/audio/services/audiobook_service.dart';
import 'package:bibliogenius/data/repositories/book_repository.dart';
import 'package:bibliogenius/data/repositories/collection_repository.dart';
import 'package:bibliogenius/data/repositories/contact_repository.dart';
import 'package:bibliogenius/data/repositories/copy_repository.dart';
import 'package:bibliogenius/data/repositories/loan_repository.dart';
import 'package:bibliogenius/data/repositories/recommendation_repository.dart';
import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/models/book_sequence.dart';
import 'package:bibliogenius/models/copy.dart';
import 'package:bibliogenius/models/discovery.dart';
import 'package:bibliogenius/models/loan.dart';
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
import 'package:bibliogenius/utils/book_filters.dart';
import 'package:bibliogenius/widgets/publisher_link.dart';
import 'package:bibliogenius/widgets/status_label_pill.dart';

import '../helpers/book_completion.dart';
import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// Action-area cover for the book detail page.
///
/// What it pins, all of it lost or wrong before: the reading cycle has a
/// button at all (its handlers were dead code and the only way in was the
/// status picker), that button is ALONE and follows the book's state, lending
/// stays reachable beside it without depending on the reading status, and the
/// destructive and fine-print controls left the page body for the app bar
/// menu. It also pins the tap-target floor on what remains in the body.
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

/// An ISBN lookup that comes back empty, as it does for an edition no source
/// has indexed yet.
class _NoMetadataApiService extends MockApiService {
  @override
  Future<Map<String, String?>?> lookupBookMetadata(
    String isbn, {
    String? lang,
  }) async => null;
}

const _catalogue = {
  'en': {
    'start_reading': 'Start Reading',
    'mark_as_finished': 'Mark as Finished',
    'give_back_book_btn': 'Give this book back',
    'borrow_from_contact_btn': 'Borrow from a contact',
    'lend_book_btn': 'Lend',
    'borrow': 'Borrow',
    'return_book_btn': 'Return',
    'menu_edit': 'Edit',
    'menu_copies_short': 'Copies',
    'menu_manage_copies': 'Manage copies',
    'read_more': 'Read more',
    'read_less': 'Show less',
    'book_summary': 'Summary',
    'book_not_found': 'Book not found',
    'retry': 'Retry',
    'started_on': 'Started',
    'finished_on': 'Finished',
    'menu_delete': 'Delete',
    'refresh_metadata_title': 'Update',
    'refresh_metadata_not_found': 'No data found for this ISBN',
    'cover_search_by_title_short': 'By title',
    'book_visibility': 'Visibility',
    'book_visibility_public': 'Public',
    'book_visibility_public_desc': 'Visible to your contacts',
    'book_visibility_not_lendable': 'Public, not for loan',
    'book_visibility_not_lendable_desc': 'Never offered for loan',
    'book_private': 'Private book',
    'own_this_book': 'I own this book',
    'book_ownership': 'Ownership',
    'book_ownership_not_owned': 'I do not own this book',
    'book_ownership_delete_copies': 'Its {count} copies will be deleted.',
    'book_ownership_leaves_wishlist': 'The book will leave your wishlist.',
    'book_ownership_release_blocked': 'A copy is out.',
    'book_private_desc': 'Hidden from the network',
    'coming_soon': 'Coming soon',
    'more_actions': 'More',
    'back': 'Back',
    'book_nav_previous': 'Previous book',
    'book_nav_previous_titled': 'Previous book: {title}',
    'book_nav_next': 'Next book',
    'book_nav_next_titled': 'Next book: {title}',
    'currently_reading': 'Reading',
    'to_read_status': 'To read',
    'read_status': 'Read',
    'wishlist_status': 'Wanted',
    'no_reading_status': 'No status',
    'reading_status_abandoned': 'Abandoned',
    'date_select_option_today': 'Today',
    'date_select_option_pick': 'Pick a date',
    'date_select_option_none': 'No date',
    'status_updated': 'Status updated',
    'status_change_ownership_title': 'Is this book on your shelves?',
    'status_change_ownership_yes_desc': 'It joins "All my books".',
    'status_change_ownership_no_desc': 'It stays under its reading status.',
    'status_change_ownership_show_all': 'Show everything in my library',
    'status_change_ownership_show_all_desc': 'Owned or not, together.',
    'audio_available': 'Audiobook Available',
    'audio_go_to_player': 'Listen to the audiobook',
    'audio_wifi_required': 'Wi-Fi required',
    'audio_open': 'Open',
  },
};

/// An audiobook search the test answers when it chooses, counting the
/// requests it receives.
class _FakeAudiobookService extends Fake implements AudiobookService {
  final _pending = Completer<AudioResource?>();
  int calls = 0;

  void answer(AudioResource? result) => _pending.complete(result);

  @override
  Future<AudioResource?> searchByTitleAndAuthor({
    required String bookId,
    required String title,
    String? author,
    String? preferredLanguage,
  }) {
    calls++;
    return _pending.future;
  }

  @override
  Future<List<AudioResource>> searchAllLanguages({
    required String bookId,
    required String title,
    String? author,
    required List<String> languages,
  }) async {
    calls++;
    final result = await _pending.future;
    return result == null ? [] : [result];
  }
}

/// Offline, so the audio section shows its Wi-Fi notice rather than the
/// streaming player, which needs a platform audio plugin.
class _OfflineConnectivity extends Fake implements Connectivity {
  @override
  Future<List<ConnectivityResult>> checkConnectivity() async =>
      [ConnectivityResult.none];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream.empty();
}

AudioResource _audiobook() => AudioResource(
  bookId: 'b1',
  source: AudioSource.librivox,
  sourceId: 'lv-1',
  title: 'The Anomaly',
);

Copy _copy(String id, String status) => Copy(
  id: id,
  bookId: 'b1',
  libraryId: 1,
  status: status,
  isTemporary: false,
);

/// WCAG 2.1 contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  double channel(double c) =>
      c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  double luminance(Color c) =>
      0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
  final la = luminance(a);
  final lb = luminance(b);
  final light = la > lb ? la : lb;
  final dark = la > lb ? lb : la;
  return (light + 0.05) / (dark + 0.05);
}

void main() {
  late ThemeProvider theme;
  late MockBookRepository books;
  late MockCopyRepository copies;
  late MockCollectionRepository collections;
  late MockContactRepository contacts;
  late MockLoanRepository loans;
  late OwnershipPreferenceProvider ownershipPrefs;

  Widget _wrap(Widget child, {AudioProvider? audio}) {
    final favorites = FavoritesProvider(collections, BookRefreshNotifier());
    final recommendations = RecommendationProvider(
      _FakeRecommendationRepository(),
      BookRefreshNotifier(),
    );

    // The providers sit ABOVE MaterialApp on purpose, as they do in
    // main.dart: a modal bottom sheet is pushed on the root navigator, so a
    // provider scoped under `home` is not visible from inside the sheet.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: theme),
        ChangeNotifierProvider<OwnershipPreferenceProvider>.value(
          value: ownershipPrefs,
        ),
        ChangeNotifierProvider<FavoritesProvider>.value(value: favorites),
        ChangeNotifierProvider<RecommendationProvider>.value(
          value: recommendations,
        ),
        Provider<ApiService>.value(value: _NoMetadataApiService()),
        Provider<BookRepository>.value(value: books),
        Provider<CopyRepository>.value(value: copies),
        Provider<CollectionRepository>.value(value: collections),
        Provider<ContactRepository>.value(value: contacts),
        Provider<LoanRepository>.value(value: loans),
        Provider<RecommendationRepository>.value(
          value: _FakeRecommendationRepository(),
        ),
        // Two sections of the page own their state: the audio module and
        // the reading notes. Neither is under test here, both must be able
        // to build.
        if (audio != null)
          ChangeNotifierProvider<AudioProvider>.value(value: audio)
        else
          ChangeNotifierProvider<AudioProvider>(create: (_) => AudioProvider()),
        ChangeNotifierProvider<BookNoteProvider>(
          create: (_) => BookNoteProvider(),
        ),
        // The page listens for a completion of its book; none is asked here.
        ChangeNotifierProvider<BookCompletionProvider>(
          create: (_) => testBookCompletionProvider(FakeBookFillFfi()),
        ),
        // A wished book renders the acquisition cards, which reach for the
        // hub directory. The FFI is not up under test, so they render
        // nothing, which is all this suite needs from them.
        ChangeNotifierProvider<HubDirectoryProvider>(
          create: (_) => HubDirectoryProvider(ffi: FfiService()),
        ),
      ],
      child: MaterialApp(home: child),
    );
  }

  /// The page reached by id alone, as a deep link or a loan row does it.
  Widget harnessById(String bookId) => _wrap(BookDetailsScreen(bookId: bookId));

  Widget harness(Book book, {AudioProvider? audio}) {
    // The screen re-fetches on open; without this the mock throws and the
    // page never leaves its spinner.
    books.mockBook = book;
    return _wrap(BookDetailsScreen(book: book, bookId: book.id!), audio: audio);
  }



  /// Settles without `pumpAndSettle`: the page carries lazy discovery sections
  /// whose futures never complete under test, and the header animates.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({'languageCode': 'en'});
    theme = ThemeProvider()..setLocaleSync(const Locale('en'));
    books = MockBookRepository();
    copies = MockCopyRepository();
    collections = MockCollectionRepository();
    contacts = MockContactRepository();
    loans = MockLoanRepository();
    ownershipPrefs = OwnershipPreferenceProvider();
    TranslationService.setPoTranslationsForTest(_catalogue);
  });

  tearDown(() {
    TranslationService.setPoTranslationsForTest({});
  });

  Book book({
    String? readingStatus,
    bool owned = true,
    bool private = false,
    String? summary,
    DateTime? startedAt,
    DateTime? finishedAt,
    String? isbn,
    String? publisher,
  }) => Book(
    id: 'b1',
    title: 'The Anomaly',
    author: 'Herve Le Tellier',
    isbn: isbn,
    readingStatus: readingStatus,
    owned: owned,
    private: private,
    summary: summary,
    startedReadingAt: startedAt,
    finishedReadingAt: finishedAt,
    publisher: publisher,
  );

  testWidgets('the publisher is a link to the publisher page', (tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(publisher: 'Gallimard')));
    await settle(tester);

    expect(find.widgetWithText(PublisherLink, 'Gallimard'), findsOneWidget);
  });

  // The cataloguing vocabulary describes a copy and the engine refuses it on
  // a book: with inventory statuses on, the page shows no status pill rather
  // than one that opens a picker whose every choice fails.
  testWidgets('inventory statuses leave the status pill out', (tester) async {
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'read')));
    await settle(tester);
    expect(find.byType(StatusLabelPill), findsOneWidget);

    await theme.setInventoryStatusesEnabled(true);
    await tester.pumpWidget(harness(book(readingStatus: '')));
    await settle(tester);
    expect(find.byType(StatusLabelPill), findsNothing);
  });

  // No reading status is shown there, so no button moves it either.
  for (final status in ['to_read', 'reading']) {
    testWidgets('inventory statuses leave the reading step out ($status)', (
      tester,
    ) async {
      copies.mockCopies = [_copy('c1', 'available')];
      await theme.setInventoryStatusesEnabled(true);
      await tester.pumpWidget(harness(book(readingStatus: status)));
      await settle(tester);

      expect(find.byKey(const Key('bookPrimaryActionButton')), findsNothing);
      expect(find.text('Start Reading'), findsNothing);
      expect(find.text('Mark as Finished'), findsNothing);
    });
  }

  testWidgets('an unread book offers to start reading, and only that', (
    tester,
  ) async {
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'to_read')));
    await settle(tester);

    expect(find.byKey(const Key('bookPrimaryActionButton')), findsOneWidget);
    expect(find.text('Start Reading'), findsOneWidget);
    expect(find.text('Mark as Finished'), findsNothing);
  });

  testWidgets('a book being read offers to finish it', (tester) async {
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'reading')));
    await settle(tester);

    expect(find.text('Mark as Finished'), findsOneWidget);
    expect(find.text('Start Reading'), findsNothing);
  });

  testWidgets('a finished book has no primary button at all', (tester) async {
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'read')));
    await settle(tester);

    expect(find.byKey(const Key('bookPrimaryActionButton')), findsNothing);
  });

  testWidgets('lending is offered whatever the reading status, and unrated', (
    tester,
  ) async {
    // The rating never enters the ranking: an unrated finished book must still
    // offer the loan, beside a page that has no primary button left.
    for (final status in ['to_read', 'reading', 'read']) {
      copies.mockCopies = [_copy('c1', 'available')];
      await tester.pumpWidget(harness(book(readingStatus: status)));
      await settle(tester);

      expect(
        find.text('Lend'),
        findsOneWidget,
        reason: 'lending disappeared on status $status',
      );
    }
  });

  testWidgets('a borrowed copy outranks the reading step', (tester) async {
    copies.mockCopies = [_copy('c1', 'borrowed')];
    await tester.pumpWidget(harness(book(readingStatus: 'reading')));
    await settle(tester);

    expect(find.text('Give this book back'), findsOneWidget);
    expect(find.text('Mark as Finished'), findsNothing);
  });

  testWidgets('a borrow recorded by hand names its lender on the page', (
    tester,
  ) async {
    copies.mockCopies = [
      Copy(
        id: 'c1',
        bookId: 'b1',
        libraryId: 1,
        status: 'borrowed',
        lenderDisplayName: 'Médiathèque du centre',
        borrowDueDate: '2026-11-15',
        borrowSource: 'contact',
      ),
    ];
    await tester.pumpWidget(harness(book(readingStatus: 'reading')));
    await settle(tester);

    expect(find.textContaining('Médiathèque du centre'), findsOneWidget);
  });

  testWidgets('a borrow that has a loan row is not named twice', (
    tester,
  ) async {
    copies.mockCopies = [
      Copy(
        id: 'c1',
        bookId: 'b1',
        libraryId: 1,
        status: 'borrowed',
        lenderDisplayName: 'Alice Martin',
        borrowSource: 'peer',
      ),
    ];
    loans.mockLoans = [
      Loan(
        copyId: 'c1',
        contactId: 'p1',
        libraryId: 1,
        loanDate: '2026-10-01',
        dueDate: '2026-11-15',
        status: 'active',
        contactName: 'Alice Martin',
        bookTitle: 'Book',
      ),
    ];
    await tester.pumpWidget(harness(book(readingStatus: 'reading')));
    await settle(tester);

    expect(find.textContaining('Alice Martin'), findsOneWidget);
  });

  testWidgets('delete and update left the page body for the bar menu', (
    tester,
  ) async {
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'to_read')));
    await settle(tester);

    // Nothing in the body: they used to be two ~28px text buttons pressed
    // against each other, one of them destructive.
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Update'), findsNothing);

    await tester.tap(find.byTooltip('More'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);
  });

  testWidgets('edit stays on the page and is also in the bar menu', (
    tester,
  ) async {
    // The bar is pinned and the edit button is not: further down the page
    // (summary, notes, loans), the menu is the way to edit without scrolling
    // back up.
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'to_read')));
    await settle(tester);

    expect(find.byKey(const Key('editBookButton')), findsOneWidget);
    expect(find.byKey(const Key('editBookMenuItem')), findsNothing);

    await tester.tap(find.byTooltip('More'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final item = find.byKey(const Key('editBookMenuItem'));
    expect(item, findsOneWidget);
    expect(
      find.descendant(of: item, matching: find.text('Edit')),
      findsOneWidget,
    );
  });

  testWidgets('a page opened alone offers no stepping', (tester) async {
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'to_read')));
    await settle(tester);

    expect(find.byKey(const Key('previousBookButton')), findsNothing);
    expect(find.byKey(const Key('nextBookButton')), findsNothing);
  });

  testWidgets('a page opened from a list names its neighbours, and the first '
      'one has no previous', (tester) async {
    // The swipe and the arrow keys reach neither a screen reader nor a
    // switch user: the buttons are the way in, so they name where they go.
    copies.mockCopies = [_copy('c1', 'available')];
    final current = book(readingStatus: 'to_read');
    books.mockBook = current;
    var stepped = false;
    await tester.pumpWidget(
      _wrap(
        BookDetailsScreen(
          book: current,
          bookId: current.id!,
          stepper: BookStepper(
            next: Book(id: 'b2', title: 'Dune'),
            onNext: () => stepped = true,
            carriedChanges: false,
            onChanged: () {},
          ),
        ),
      ),
    );
    await settle(tester);

    final previous = tester.widget<IconButton>(
      find.byKey(const Key('previousBookButton')),
    );
    expect(previous.onPressed, isNull);
    expect(previous.tooltip, 'Previous book');

    expect(find.byTooltip('Next book: Dune'), findsOneWidget);
    await tester.tap(find.byKey(const Key('nextBookButton')));
    expect(stepped, isTrue);
  });

  testWidgets('the cover starts below the bar buttons, not between them', (
    tester,
  ) async {
    // Centred on the whole band, the cover reached up into the bar, and the
    // stepping buttons widen the bar's row of buttons over its top edge.
    copies.mockCopies = [_copy('c1', 'available')];
    final current = book(readingStatus: 'to_read');
    books.mockBook = current;
    await tester.pumpWidget(
      _wrap(
        BookDetailsScreen(
          book: current,
          bookId: current.id!,
          stepper: BookStepper(
            next: Book(id: 'b2', title: 'Dune'),
            onNext: () {},
            carriedChanges: false,
            onChanged: () {},
          ),
        ),
      ),
    );
    await settle(tester);

    final cover = tester.getRect(
      find.byWidgetPredicate(
        (w) => w is Hero && w.tag == 'book_cover_${current.id}',
      ),
    );
    final button = tester.getRect(find.byKey(const Key('nextBookButton')));
    expect(cover.top, greaterThanOrEqualTo(button.bottom + 16));
  });

  testWidgets('the menu icons are legible on the menu, not on the app bar', (
    tester,
  ) async {
    // PopupMenuButton captures the inherited themes of the button's context,
    // and this button lives in the app bar, whose IconTheme is white. Icons
    // left to inherit came out white on the menu's light surface.
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'to_read')));
    await settle(tester);

    await tester.tap(find.byTooltip('More'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final surface = theme.themeData.colorScheme.surface;
    for (final glyph in [
      Icons.library_books_outlined,
      Icons.refresh_outlined,
      Icons.visibility,
      Icons.delete_outline,
    ]) {
      final icon = tester.widget<Icon>(find.byIcon(glyph).first);
      expect(icon.color, isNotNull, reason: '$glyph inherits its colour');
      expect(
        _contrast(icon.color!, surface),
        greaterThanOrEqualTo(3.0),
        reason: '$glyph is not legible on the menu surface',
      );
    }
  });

  testWidgets('visibility is a ladder whose third rung is not ready yet', (
    tester,
  ) async {
    // allowPrivateBooks already defaults to true; calling its setter here
    // would drag ApiService and dotenv into a widget test.
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'to_read')));
    await settle(tester);

    await tester.tap(find.byTooltip('More'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Visibility'));
    // The menu dismisses before the sheet opens: two animations back to back.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Public'), findsOneWidget);
    expect(find.text('Private book'), findsOneWidget);

    // Present and disabled: drawing this as a two-state switch today would
    // mean rebuilding the control when the hub learns to carry availability.
    final rung = tester.widget<ListTile>(
      find.ancestor(
        of: find.text('Public, not for loan'),
        matching: find.byType(ListTile),
      ),
    );
    expect(rung.enabled, isFalse);
  });

  testWidgets('copies are navigation, not one of the actions', (tester) async {
    // A single copy needs no management surface on the page at all; the entry
    // stays in the bar menu, with the other places to go.
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'to_read')));
    await settle(tester);

    expect(find.byKey(const Key('manageCopiesButton')), findsNothing);

    await tester.tap(find.byTooltip('More'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Manage copies'), findsOneWidget);
  });

  testWidgets('a second copy earns its own quiet line', (tester) async {
    copies.mockCopies = [_copy('c1', 'available'), _copy('c2', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'to_read')));
    await settle(tester);

    final line = find.byKey(const Key('manageCopiesButton'));
    expect(line, findsOneWidget);
    expect(find.text('2 copies'), findsOneWidget);
    expect(tester.getSize(line).height, greaterThanOrEqualTo(44));
  });

  testWidgets('the actions sit two per row, never one ragged per line', (
    tester,
  ) async {
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'to_read')));
    await settle(tester);

    final edit = tester.getRect(
      find.ancestor(
        of: find.text('Edit'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    final lend = tester.getRect(
      find.ancestor(
        of: find.text('Lend'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    expect(
      edit.top,
      closeTo(lend.top, 0.5),
      reason: 'Edit and Lend are both actions and belong on the same row',
    );
  });

  Future<void> openOwnership(WidgetTester tester) async {
    await tester.tap(find.byTooltip('More'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('I own this book'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('releasing ownership says what it will delete', (tester) async {
    copies.mockCopies = [_copy('c1', 'available'), _copy('c2', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'to_read')));
    await settle(tester);

    await openOwnership(tester);

    // The consequence is on the option, not discovered afterwards.
    expect(find.text('Its 2 copies will be deleted.'), findsOneWidget);
  });

  testWidgets('a lent copy blocks the release, with its reason', (
    tester,
  ) async {
    copies.mockCopies = [_copy('c1', 'loaned')];
    await tester.pumpWidget(harness(book(readingStatus: 'to_read')));
    await settle(tester);

    await openOwnership(tester);

    final rung = tester.widget<ListTile>(
      find.ancestor(
        of: find.text('I do not own this book'),
        matching: find.byType(ListTile),
      ),
    );
    expect(
      rung.enabled,
      isFalse,
      reason: 'deleting a lent copy leaves the loan pointing at nothing',
    );
    expect(find.text('A copy is out.'), findsOneWidget);
  });

  testWidgets('a borrowed copy blocks claiming ownership', (tester) async {
    copies.mockCopies = [_copy('c1', 'borrowed')];
    await tester.pumpWidget(harness(book(readingStatus: 'reading', owned: false)));
    await settle(tester);

    await openOwnership(tester);

    final rung = tester.widget<ListTile>(
      find.ancestor(
        of: find.text('I own this book').last,
        matching: find.byType(ListTile),
      ),
    );
    expect(rung.enabled, isFalse);
  });

  testWidgets('a wished book is told it will leave the wishlist', (
    tester,
  ) async {
    copies.mockCopies = [];
    await tester.pumpWidget(
      harness(book(readingStatus: 'wanting', owned: false)),
    );
    await settle(tester);

    await openOwnership(tester);

    expect(find.text('The book will leave your wishlist.'), findsOneWidget);
  });

  /// Starts reading through the primary button and picks today's date, which
  /// is where the possession question fires, or must not.
  Future<void> startReadingToday(WidgetTester tester) async {
    await tester.tap(find.text('Start Reading'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Today'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('a book the reader does not have is asked about possession', (
    tester,
  ) async {
    // A wish marked read used to leave "All my books" silently: the status
    // never touched `owned`, and the default view is possession (ADR-063).
    copies.mockCopies = [];
    await tester.pumpWidget(
      harness(book(readingStatus: 'to_read', owned: false)),
    );
    await settle(tester);

    await startReadingToday(tester);

    expect(find.text('Is this book on your shelves?'), findsOneWidget);
    expect(
      books.lastUpdate,
      isNull,
      reason: 'the question comes before the write, so the two land together',
    );

    await tester.tap(find.byKey(const Key('ownershipAfterStatusYes')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(books.lastUpdate!['reading_status'], 'reading');
    expect(books.lastUpdate!['owned'], isTrue);
    expect(copies.createdCopies, hasLength(1));
  });

  testWidgets('declining possession still applies the status', (tester) async {
    copies.mockCopies = [];
    await tester.pumpWidget(
      harness(book(readingStatus: 'to_read', owned: false)),
    );
    await settle(tester);

    await startReadingToday(tester);
    await tester.tap(find.byKey(const Key('ownershipAfterStatusNo')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(books.lastUpdate!['reading_status'], 'reading');
    expect(books.lastUpdate!.containsKey('owned'), isFalse);
    expect(copies.createdCopies, isEmpty);
  });

  testWidgets('the first question is about the book alone', (tester) async {
    copies.mockCopies = [];
    await tester.pumpWidget(
      harness(book(readingStatus: 'to_read', owned: false)),
    );
    await settle(tester);

    await startReadingToday(tester);

    // One book read without owning it is an anecdote, not a habit: the
    // row that widens the whole library is not offered yet.
    expect(find.byKey(const Key('ownershipAfterStatusShowAll')), findsNothing);

    await tester.tap(find.byKey(const Key('ownershipAfterStatusNo')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(ownershipPrefs.hasDeclinedOwnership, isTrue);
  });

  testWidgets('from the second declined book on, widening the view is offered', (
    tester,
  ) async {
    copies.mockCopies = [];
    await ownershipPrefs.markOwnershipDeclined();
    await tester.pumpWidget(
      harness(book(readingStatus: 'to_read', owned: false)),
    );
    await settle(tester);

    await startReadingToday(tester);
    await tester.tap(find.byKey(const Key('ownershipAfterStatusShowAll')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(ownershipPrefs.scope, OwnershipScope.all);
    // The book itself is untouched: the status lands, possession does not.
    expect(books.lastUpdate!['reading_status'], 'reading');
    expect(books.lastUpdate!.containsKey('owned'), isFalse);
    expect(copies.createdCopies, isEmpty);
  });

  testWidgets('a view that shows everything is never asked', (tester) async {
    copies.mockCopies = [];
    await ownershipPrefs.setScope(OwnershipScope.all);
    await tester.pumpWidget(
      harness(book(readingStatus: 'to_read', owned: false)),
    );
    await settle(tester);

    await startReadingToday(tester);

    expect(find.text('Is this book on your shelves?'), findsNothing);
    expect(books.lastUpdate!['reading_status'], 'reading');
  });

  testWidgets('an owned book is not asked about possession', (tester) async {
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'to_read')));
    await settle(tester);

    await startReadingToday(tester);

    expect(find.text('Is this book on your shelves?'), findsNothing);
    expect(books.lastUpdate!['reading_status'], 'reading');
    expect(books.lastUpdate!.containsKey('owned'), isFalse);
  });

  testWidgets('a long summary is clamped until the reader asks for more', (
    tester,
  ) async {
    // A fifteen-line blurb used to render in full and push the notes and the
    // suggestions far below the fold on every book that had one.
    copies.mockCopies = [_copy('c1', 'available')];
    final long = List.filled(60, 'Une phrase de resume assez longue.').join(' ');
    await tester.pumpWidget(
      harness(book(readingStatus: 'to_read', summary: long)),
    );
    await settle(tester);

    final toggle = find.byKey(const Key('summaryToggleButton'));
    expect(toggle, findsOneWidget);
    expect(find.text('Read more'), findsOneWidget);

    final clamped = tester.widget<Text>(find.text(long));
    expect(clamped.maxLines, 4);

    await tester.ensureVisible(toggle);
    await tester.pump();
    await tester.tap(toggle, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.widget<Text>(find.text(long)).maxLines, isNull);
    expect(find.text('Show less'), findsOneWidget);
  });

  testWidgets('a short summary carries no toggle at all', (tester) async {
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(
      harness(book(readingStatus: 'to_read', summary: 'Two words.')),
    );
    await settle(tester);

    expect(find.byKey(const Key('summaryToggleButton')), findsNothing);
  });

  testWidgets('the two reading dates share one row', (tester) async {
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(
      harness(
        book(
          readingStatus: 'read',
          startedAt: DateTime(2026, 8, 14),
          finishedAt: DateTime(2026, 8, 22),
        ),
      ),
    );
    await settle(tester);

    expect(
      tester.getRect(find.text('STARTED')).top,
      closeTo(tester.getRect(find.text('FINISHED')).top, 0.5),
      reason: 'a pair of dates costs one row, not two',
    );
  });

  testWidgets('a book that never loads says so, and offers a way out', (
    tester,
  ) async {
    // Reached from a deep link, a loan row or the statistics: the id is
    // known, the book is not. A failed fetch used to spin for ever in a
    // Scaffold with no app bar, so there was not even a way back.
    books.mockBook = null;
    await tester.pumpWidget(harnessById('missing'));
    await settle(tester);

    expect(find.text('Book not found'), findsOneWidget);
    expect(find.byKey(const Key('bookRetryButton')), findsOneWidget);
    expect(find.byTooltip('Back'), findsOneWidget);
  });

  testWidgets('the collapsed bar is opaque and its title is not white', (
    tester,
  ) async {
    // FlexibleSpaceBar fades its background out as the bar collapses. With a
    // transparent bar behind it the page scrolled under the toolbar and the
    // white title sat on top of the buttons going past.
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'to_read')));
    await settle(tester);

    final bar = tester.widget<SliverAppBar>(find.byType(SliverAppBar));
    expect(bar.backgroundColor, isNotNull);
    expect(
      bar.backgroundColor!.a,
      1.0,
      reason: 'a see-through bar lets the page scroll under the title',
    );

    final title = tester.widget<Text>(find.text('The Anomaly').last);
    expect(
      title.style?.color,
      isNot(Colors.white),
      reason: 'the title only ever shows on the bar surface, never on a cover',
    );
  });

  testWidgets('every control left in the action area clears 44px', (
    tester,
  ) async {
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(harness(book(readingStatus: 'reading')));
    await settle(tester);

    for (final label in ['Mark as Finished', 'Edit', 'Lend']) {
      final button = find.ancestor(
        of: find.text(label),
        // byType matches the exact runtime type; these are subclasses.
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      );
      expect(button, findsOneWidget, reason: '"$label" is missing');
      expect(
        tester.getSize(button).height,
        greaterThanOrEqualTo(44),
        reason: '"$label" is under the tap target floor',
      );
    }
  });

  testWidgets('the ISBN dead end expires instead of following the reader', (
    tester,
  ) async {
    // The bar offers "By title", and Flutter pins any bar that carries an
    // action: its duration goes inert and, the messenger sitting above the
    // navigator, it stays on screen through the search it sends the reader
    // to. It has to say `persist: false` to expire like the others.
    copies.mockCopies = [_copy('c1', 'available')];
    await tester.pumpWidget(
      harness(book(readingStatus: 'to_read', isbn: '9782072895098')),
    );
    await settle(tester);

    await tester.tap(find.byTooltip('More'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Update'));
    await settle(tester);

    expect(find.text('No data found for this ISBN'), findsOneWidget);
    expect(find.text('By title'), findsOneWidget);

    // The dismissal timer is armed once the entrance animation has finished,
    // then the bar's own eight seconds have to run out.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 9));
    await settle(tester);
    expect(find.text('No data found for this ISBN'), findsNothing);
  });
  group('the audiobook shortcut in the header', () {
    late _FakeAudiobookService service;
    late AudioProvider audio;

    Future<void> open(WidgetTester tester, {required bool enabled}) async {
      SharedPreferences.setMockInitialValues({
        'languageCode': 'en',
        'audioEnabled': enabled,
      });
      service = _FakeAudiobookService();
      audio = AudioProvider(
        service: service,
        connectivity: _OfflineConnectivity(),
      );
      copies.mockCopies = [_copy('c1', 'available')];
      await tester.pumpWidget(harness(book(), audio: audio));
      await settle(tester);
    }

    Finder shortcut() => find.byTooltip('Listen to the audiobook');

    testWidgets('appears once the page search finds an audiobook', (
      tester,
    ) async {
      await open(tester, enabled: true);
      // The search the page started is still running: nothing to offer yet.
      expect(shortcut(), findsNothing);

      service.answer(_audiobook());
      await settle(tester);

      expect(shortcut(), findsOneWidget);
      // The shortcut reads the page's search result, it asks for nothing.
      expect(service.calls, 1);
    });

    testWidgets('stays away when no audiobook exists', (tester) async {
      await open(tester, enabled: true);
      service.answer(null);
      await settle(tester);

      expect(shortcut(), findsNothing);
      expect(service.calls, 1);
    });

    testWidgets('stays away when the audio module is off', (tester) async {
      await open(tester, enabled: false);

      expect(shortcut(), findsNothing);
      expect(service.calls, 0);
    });

    testWidgets('brings the audio section on screen, under the bar', (
      tester,
    ) async {
      await open(tester, enabled: true);
      service.answer(_audiobook());
      await settle(tester);

      final section = find.text('Audiobook Available');
      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(tester.getTopLeft(section).dy, greaterThan(screenHeight));

      await tester.tap(shortcut());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final top = tester.getTopLeft(section).dy;
      expect(top, greaterThanOrEqualTo(kToolbarHeight));
      expect(top, lessThan(screenHeight));
    });

    testWidgets('hands the focus to the audio section and says so', (
      tester,
    ) async {
      await open(tester, enabled: true);
      service.answer(_audiobook());
      await settle(tester);
      tester.takeAnnouncements();

      await tester.tap(shortcut());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Like a skip link: the next key press or swipe goes on from the
      // section, not from the top of the page.
      expect(Focus.of(tester.element(find.text('Open'))).hasPrimaryFocus, isTrue);
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        ['Audiobook Available'],
      );
    });

    testWidgets('leaves the audio section as screen readers saw it', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, enabled: true);
      service.answer(_audiobook());
      await settle(tester);

      // The focus hand-over is wired in code only: it must not turn the
      // section into one focusable node for screen readers.
      final data = tester
          .getSemantics(find.text('Audiobook Available'))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.focus), isFalse);
      handle.dispose();
    });

    testWidgets('is a named button with a 48 x 48 target', (tester) async {
      await open(tester, enabled: true);
      service.answer(_audiobook());
      await settle(tester);

      final button = find.ancestor(
        of: shortcut(),
        matching: find.byType(IconButton),
      );
      final size = tester.getSize(button);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));

      final handle = tester.ensureSemantics();
      expect(
        tester.getSemantics(button),
        // An IconButton names itself through its tooltip, which screen
        // readers announce.
        matchesSemantics(
          tooltip: 'Listen to the audiobook',
          isButton: true,
          hasTapAction: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('its arrival moves nothing else on the page', (tester) async {
      await open(tester, enabled: true);
      final favorite = find.byKey(const Key('favoriteToggleButton'));
      // The author line of the identity block, under the header.
      final title = find.text('Herve Le Tellier').last;
      final favoriteBefore = tester.getTopLeft(favorite);
      final titleBefore = tester.getTopLeft(title);

      service.answer(_audiobook());
      await settle(tester);

      expect(shortcut(), findsOneWidget);
      expect(tester.getTopLeft(favorite), favoriteBefore);
      expect(tester.getTopLeft(title), titleBefore);
    });
  });
}
