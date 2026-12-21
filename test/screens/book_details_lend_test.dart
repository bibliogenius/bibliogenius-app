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
import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// Pins what "Lend" does from the book page: to a contact, to a peer, and
/// when the core answers that no copy is left.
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

class _PeerApi extends MockApiService {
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
  late MockLoanRepository loans;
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
    loans = MockLoanRepository();
    api = _PeerApi();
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
          home: BookDetailsScreen(book: books.mockBook, bookId: 'b1'),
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
}
