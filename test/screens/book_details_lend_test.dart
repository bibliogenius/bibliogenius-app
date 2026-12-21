import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:bibliogenius/models/contact.dart';
import 'package:bibliogenius/models/copy.dart';
import 'package:bibliogenius/models/discovery.dart';
import 'package:bibliogenius/models/loan_recipient.dart';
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

import '../helpers/book_completion.dart';
import '../helpers/fake_returns.dart';
import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// Pins what "Lend" does from the book page: to a contact, to a peer, and
/// when the core answers that no copy is left. Then what "Return" does.
class _NoRecommendations implements RecommendationRepository {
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

class _PeerApi extends MockApiService with IncomingRequests, GivenBack {
  final List<String> deletedBooks = [];

  @override
  Future<Response> deleteBook(String id) async {
    deletedBooks.add(id);
    return Response(
      requestOptions: RequestOptions(path: '/api/books'),
      statusCode: 200,
    );
  }

  _PeerApi(this.requestLoans);

  @override
  final RecordingLoans requestLoans;

  int offerStatus = 200;
  bool notified = true;
  final List<(int, String?, String?)> offers = [];

  @override
  Future<Response> getPeers() async => Response(
    requestOptions: RequestOptions(path: '/api/peers'),
    statusCode: 200,
    data: {
      'data': [
        {'id': 7, 'name': 'Zoe Library', 'connection_status': 'accepted'},
        {'id': 8, 'name': 'Pending', 'connection_status': 'pending'},
      ],
    },
  );

  @override
  Future<Response> offerLoanToPeer(
    int peerId, {
    String? bookId,
    String? isbn,
  }) async {
    offers.add((peerId, bookId, isbn));
    return Response(
      requestOptions: RequestOptions(path: '/offer-loan'),
      statusCode: offerStatus,
      data: {'notification_sent': notified},
    );
  }
}

Copy _copy(String id, String status) =>
    Copy(id: id, bookId: 'b1', libraryId: 1, status: status);

void main() {
  late ThemeProvider theme;
  late MockBookRepository books;
  late MockCopyRepository copies;
  late MockContactRepository contacts;
  late RecordingLoans loans;
  late _PeerApi api;

  setUp(() {
    SharedPreferences.setMockInitialValues({'languageCode': 'en'});
    theme = ThemeProvider()..setLocaleSync(const Locale('en'));
    books = MockBookRepository()
      ..mockBook = Book(
        id: 'b1',
        title: 'The Anomaly',
        isbn: '9782072895098',
        owned: true,
      );
    copies = MockCopyRepository()..mockCopies = [_copy('c1', 'available')];
    contacts = MockContactRepository()
      ..mockContacts = [
        Contact(id: 'p1', type: 'borrower', name: 'Martin', firstName: 'Ana'),
      ];
    loans = RecordingLoans();
    api = _PeerApi(loans);
  });

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final refresh = BookRefreshNotifier();
    final collections = MockCollectionRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: theme),
          ChangeNotifierProvider<BookRefreshNotifier>.value(value: refresh),
          ChangeNotifierProvider(create: (_) => OwnershipPreferenceProvider()),
          ChangeNotifierProvider(
            create: (_) => FavoritesProvider(collections, refresh),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                RecommendationProvider(_NoRecommendations(), refresh),
          ),
          Provider<ApiService>.value(value: api),
          Provider<BookRepository>.value(value: books),
          Provider<CopyRepository>.value(value: copies),
          Provider<CollectionRepository>.value(value: collections),
          Provider<ContactRepository>.value(value: contacts),
          Provider<LoanRepository>.value(value: loans),
          Provider<RecommendationRepository>.value(value: _NoRecommendations()),
          ChangeNotifierProvider(create: (_) => AudioProvider()),
          ChangeNotifierProvider(create: (_) => BookNoteProvider()),
          ChangeNotifierProvider<BookCompletionProvider>(
            create: (_) => testBookCompletionProvider(FakeBookFillFfi()),
          ),
          ChangeNotifierProvider(
            create: (_) => HubDirectoryProvider(ffi: FfiService()),
          ),
        ],
        child: MaterialApp(
          // Two routes: giving a book back closes the page.
          initialRoute: '/book',
          routes: {
            '/': (_) => const Scaffold(body: Text('home')),
            '/book': (_) =>
                BookDetailsScreen(book: books.mockBook, bookId: 'b1'),
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  /// "Lend" on the page, [name] in the list, then the confirm button.
  Future<void> lendTo(WidgetTester tester, String name) async {
    await pumpPage(tester);
    await tester.tap(find.byIcon(Icons.handshake_outlined));
    await settle(tester);
    await tester.tap(find.byType(DropdownButtonFormField<LoanRecipient>));
    await settle(tester);
    await tester.tap(find.text(name).last);
    await settle(tester);
    await tester.tap(find.byType(ElevatedButton).last);
    await settle(tester);
  }

  testWidgets('a contact gets the available copy, for three weeks', (
    tester,
  ) async {
    copies.mockCopies = [_copy('c0', 'loaned'), _copy('c1', 'available')];
    await lendTo(tester, 'Ana Martin');

    final loan = loans.createdLoans.single;
    expect(loan['copy_id'], 'c1');
    expect(loan['contact_id'], 'p1');
    final start = DateTime.parse(loan['loan_date'] as String);
    final due = DateTime.parse(loan['due_date'] as String);
    expect((due.difference(start).inHours / 24).round(), 21);
    expect(api.offers, isEmpty);
    expect(find.text('book_lent_to Ana Martin'), findsOneWidget);
  });

  testWidgets('a peer is offered the book, and the core picks the copy', (
    tester,
  ) async {
    await lendTo(tester, 'Zoe Library');

    expect(api.offers, [(7, 'b1', '9782072895098')]);
    expect(loans.createdLoans, isEmpty);
    expect(find.text('book_lent_to Zoe Library'), findsOneWidget);
  });

  testWidgets('a peer that could not be notified is said to be pending', (
    tester,
  ) async {
    api.notified = false;
    await lendTo(tester, 'Zoe Library');

    expect(
      find.text('book_lent_to Zoe Library (loan_notification_pending)'),
      findsOneWidget,
    );
  });

  testWidgets('a 409 from the core says that no copy is available', (
    tester,
  ) async {
    api.offerStatus = 409;
    await lendTo(tester, 'Zoe Library');

    expect(find.text('no_available_copies'), findsOneWidget);
    expect(find.textContaining('book_lent_to'), findsNothing);
  });

  testWidgets('a contact is never lent a copy already out', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.byIcon(Icons.handshake_outlined));
    await settle(tester);
    // Lent from another device while the dialog is open.
    copies.mockCopies = [_copy('c1', 'loaned')];
    await tester.tap(find.byType(DropdownButtonFormField<LoanRecipient>));
    await settle(tester);
    await tester.tap(find.text('Ana Martin').last);
    await settle(tester);
    await tester.tap(find.byType(ElevatedButton).last);
    await settle(tester);

    expect(loans.createdLoans, isEmpty);
    expect(find.text('no_available_copies'), findsOneWidget);
  });

  testWidgets('cancelling lends nothing', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.byIcon(Icons.handshake_outlined));
    await settle(tester);
    await tester.tap(find.text('cancel'));
    await settle(tester);

    expect(loans.createdLoans, isEmpty);
    expect(api.offers, isEmpty);
  });

  group('Return', () {
    setUp(() => copies.mockCopies = [_copy('c1', 'loaned')]);

    Future<void> giveBack(WidgetTester tester) async {
      await pumpPage(tester);
      await tester.tap(find.byIcon(Icons.assignment_return_outlined));
      await settle(tester);
    }

    testWidgets('closes the loan of a contact', (tester) async {
      loans.mockLoans = [activeLoan('l1')];
      await giveBack(tester);

      expect(loans.returned, ['l1']);
      expect(api.updates, isEmpty);
      expect(find.text('book_returned'), findsOneWidget);
    });

    testWidgets('goes through the request of a connected library', (
      tester,
    ) async {
      loans.mockLoans = [activeLoan('l1', contact: 'Zoe Library')];
      api.requests = [acceptedRequest('r1')];
      contacts.mockContact = Contact(
        id: 'z',
        type: 'Library',
        name: 'Zoe Library',
      );
      await giveBack(tester);

      expect(api.updates, [('r1', 'returned')]);
      expect(loans.returned, isEmpty);
      expect(loans.mockLoans, isEmpty);
      expect(find.text('book_returned'), findsOneWidget);
    });

    testWidgets('closes the loan alone when requests cannot be read', (
      tester,
    ) async {
      loans.mockLoans = [activeLoan('l1', contact: 'Zoe Library')];
      api.requestsUnreadable = true;
      await giveBack(tester);

      expect(loans.returned, ['l1']);
      expect(find.text('book_returned'), findsOneWidget);
    });

    testWidgets('asks which one when several copies are out', (tester) async {
      loans.mockLoans = [
        activeLoan('l1'),
        activeLoan('l2', copyId: 'c2', contact: 'Bob'),
      ];
      await giveBack(tester);
      expect(loans.returned, isEmpty);
      await tester.tap(find.widgetWithText(ListTile, 'Bob'));
      await settle(tester);

      expect(loans.returned, ['l2']);
    });

    testWidgets('announces no return when no loan is found', (tester) async {
      await giveBack(tester);

      expect(find.text('scan_return_not_lent'), findsOneWidget);
      expect(find.text('book_returned'), findsNothing);
    });
  });

  group('Give back', () {
    setUp(() {
      copies.mockCopies = [_copy('c1', 'borrowed')];
      books.mockBook = Book(id: 'b1', title: 'The Anomaly', owned: false);
    });

    Future<void> giveBack(WidgetTester tester, String answer) async {
      await pumpPage(tester);
      await tester.tap(find.byIcon(Icons.keyboard_return_outlined));
      await settle(tester);
      expect(find.text('confirm_return_borrowed'), findsOneWidget);
      await tester.tap(find.text(answer));
      await settle(tester);
    }

    testWidgets('tells the lender, offers to remove, closes the page', (
      tester,
    ) async {
      await giveBack(tester, 'confirm');

      expect(api.givenBack, ['c1']);
      expect(find.text('book_returned_success'), findsOneWidget);
      await tester.tap(find.text('return_remove_action'));
      await settle(tester);
      expect(api.deletedBooks, ['b1']);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('of an owned book offers no removal', (tester) async {
      books.mockBook = Book(id: 'b1', title: 'The Anomaly', owned: true);
      copies.mockCopies = [_copy('c1', 'borrowed'), _copy('c2', 'available')];
      await giveBack(tester, 'confirm');

      expect(api.givenBack, ['c1']);
      expect(find.text('return_kept_title'), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('says when it failed, and stays', (tester) async {
      api.giveBackFails = true;
      await giveBack(tester, 'confirm');

      expect(find.textContaining('error_giving_back_book'), findsOneWidget);
      expect(find.text('home'), findsNothing);
    });

    testWidgets('does nothing when cancelled', (tester) async {
      await giveBack(tester, 'cancel');
      expect(api.givenBack, isEmpty);
    });
  });
}
