import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/data/repositories/book_repository.dart';
import 'package:bibliogenius/data/repositories/contact_repository.dart';
import 'package:bibliogenius/data/repositories/copy_repository.dart';
import 'package:bibliogenius/data/repositories/loan_repository.dart';
import 'package:bibliogenius/data/repositories/tag_repository.dart';
import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/models/contact.dart';
import 'package:bibliogenius/models/copy.dart';
import 'package:bibliogenius/models/loan_recipient.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/auth_service.dart';
import 'package:bibliogenius/services/milestone_celebration.dart';
import 'package:bibliogenius/utils/scan_to_lend.dart';
import 'package:bibliogenius/widgets/quick_actions_sheet.dart';

import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

const _isbn = '9782070368228';

class _UnreadableBooks extends MockBookRepository {
  @override
  Future<List<Book>> getBooks({
    String? status,
    String? author,
    String? title,
    String? tag,
  }) async => throw Exception('database locked');
}

/// Copies that differ from one book to the other.
class _CopiesPerBook extends MockCopyRepository {
  _CopiesPerBook(this.byBook);

  final Map<String, List<Copy>> byBook;

  @override
  Future<List<Copy>> getBookCopies(String bookId) async =>
      byBook[bookId] ?? const [];
}

class _PeerApi extends MockApiService {
  int offers = 0;

  @override
  Future<Response> getPeers() async => Response(
    requestOptions: RequestOptions(path: '/api/peers'),
    statusCode: 200,
    data: {
      'data': [
        {'id': 7, 'name': 'Zoe Library', 'connection_status': 'accepted'},
      ],
    },
  );

  @override
  Future<Response> offerLoanToPeer(
    int peerId, {
    String? bookId,
    String? isbn,
  }) async {
    offers++;
    return Response(
      requestOptions: RequestOptions(path: '/offer-loan'),
      statusCode: 200,
      data: {'notification_sent': true},
    );
  }
}

Copy _copy(String id, {String status = 'available', String? notes}) =>
    Copy(id: id, bookId: 'b1', libraryId: 1, status: status, notes: notes);

void main() {
  late MockBookRepository books;
  late MockCopyRepository copies;
  late MockContactRepository contacts;
  late MockLoanRepository loans;
  late _PeerApi api;
  late ThemeProvider theme;
  late BookRefreshNotifier refresh;
  Object? scanned;
  Object? addResult;
  List<Object?> addExtras = [];
  bool? result;
  int booksAdded = 0;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    books = MockBookRepository()
      ..mockBooks = [
        Book(id: 'b1', title: 'Candide', isbn: _isbn, owned: true),
      ];
    copies = MockCopyRepository()..mockCopies = [_copy('c1')];
    contacts = MockContactRepository()
      ..mockContacts = [Contact(id: 'p1', type: 'borrower', name: 'Ana')];
    loans = MockLoanRepository();
    api = _PeerApi();
    theme = ThemeProvider()..setLocaleSync(const Locale('en'));
    refresh = BookRefreshNotifier();
    scanned = _isbn;
    addResult = null;
    addExtras = [];
    result = null;
    booksAdded = 0;
  });

  Widget popper(String label, Object? Function() value) => Scaffold(
    body: Builder(
      builder: (context) =>
          TextButton(onPressed: () => context.pop(value()), child: Text(label)),
    ),
  );

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () async => result = await scanToLend(context),
                  child: const Text('start'),
                ),
                TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) =>
                        QuickActionsSheet(onBookAdded: () => booksAdded++),
                  ),
                  child: const Text('actions'),
                ),
              ],
            ),
          ),
        ),
        GoRoute(
          path: '/scan',
          builder: (_, _) => popper('scan', () => scanned),
        ),
        GoRoute(
          path: '/books/add',
          builder: (_, state) {
            addExtras.add(state.extra);
            return popper('save', () => addResult);
          },
        ),
        GoRoute(
          path: '/books/:id',
          builder: (_, state) =>
              Scaffold(body: Text('page ${state.pathParameters['id']}')),
        ),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: theme),
          ChangeNotifierProvider<BookRefreshNotifier>.value(value: refresh),
          Provider<ApiService>.value(value: api),
          Provider<AuthService>.value(value: MockAuthService()),
          Provider<BookRepository>.value(value: books),
          Provider<CopyRepository>.value(value: copies),
          Provider<ContactRepository>.value(value: contacts),
          Provider<LoanRepository>.value(value: loans),
          Provider<TagRepository>.value(value: MockTagRepository()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> scan(WidgetTester tester) async {
    await pumpApp(tester);
    await tap(tester, find.text('start'));
    await tap(tester, find.text('scan'));
  }

  final confirm = find.widgetWithText(ElevatedButton, 'lend_btn');

  Future<void> lendToKnown(WidgetTester tester, String name) async {
    await tap(tester, find.byType(DropdownButtonFormField<LoanRecipient>));
    await tap(tester, find.text(name).last);
    await tap(tester, confirm);
  }

  testWidgets('three taps after the scan lend the book to a contact', (
    tester,
  ) async {
    await scan(tester);
    expect(find.text('Candide'), findsOneWidget);
    await lendToKnown(tester, 'Ana');

    expect(loans.createdLoans.single['copy_id'], 'c1');
    expect(loans.createdLoans.single['contact_id'], 'p1');
    expect(find.text('book_lent_to Ana'), findsOneWidget);
    expect(result, isTrue);
    expect(refresh.refreshCount, 1);
  });

  testWidgets('a book recorded under its ISBN-10 is recognised', (
    tester,
  ) async {
    books.mockBooks = [
      Book(id: 'b1', title: 'Candide', isbn: '2-07-036822-X', owned: true),
    ];
    await scan(tester);

    expect(find.text('Candide'), findsOneWidget);
    expect(confirm, findsOneWidget);
  });

  testWidgets('a peer is offered the book, without any copy question', (
    tester,
  ) async {
    copies.mockCopies = [_copy('c1', notes: 'signed'), _copy('c2')];
    await scan(tester);
    await lendToKnown(tester, 'Zoe Library');

    expect(find.text('which_copy_to_lend'), findsNothing);
    expect(api.offers, 1);
    expect(result, isTrue);
  });

  testWidgets('a cancelled scan does nothing', (tester) async {
    scanned = null;
    await scan(tester);

    expect(find.byType(AlertDialog), findsNothing);
    expect(result, isFalse);
  });

  group('several available copies', () {
    testWidgets('one with a note: asks which, numbered as on their screen', (
      tester,
    ) async {
      copies.mockCopies = [
        _copy('c1', status: 'loaned', notes: 'worn'),
        _copy('c2'),
        _copy('c3', notes: 'signed'),
      ];
      await scan(tester);
      await lendToKnown(tester, 'Ana');

      expect(find.text('copy_label 1'), findsNothing);
      expect(find.text('copy_label 2'), findsOneWidget);
      expect(find.text('signed'), findsOneWidget);
      await tap(tester, find.text('copy_label 3'));

      expect(loans.createdLoans.single['copy_id'], 'c3');
    });

    testWidgets('no note among them: takes the first available', (
      tester,
    ) async {
      copies.mockCopies = [
        _copy('c1', status: 'loaned', notes: 'worn'),
        _copy('c2'),
        _copy('c3', notes: '  '),
      ];
      await scan(tester);
      await lendToKnown(tester, 'Ana');

      expect(find.text('which_copy_to_lend'), findsNothing);
      expect(loans.createdLoans.single['copy_id'], 'c2');
    });

    testWidgets('giving up on the copy creates neither loan nor contact', (
      tester,
    ) async {
      copies.mockCopies = [_copy('c1', notes: 'signed'), _copy('c2')];
      await scan(tester);
      await tester.enterText(find.byType(TextField), 'Marie');
      await tester.pump();
      await tap(tester, confirm);
      await tap(tester, find.text('cancel'));

      expect(contacts.createdContacts, isEmpty);
      expect(loans.createdLoans, isEmpty);
      expect(result, isFalse);
    });
  });

  group('a book that cannot be lent', () {
    testWidgets('no copy left: says so and opens its page', (tester) async {
      copies.mockCopies = [_copy('c1', status: 'loaned')];
      await scan(tester);

      expect(find.text('no_available_copies'), findsOneWidget);
      expect(confirm, findsNothing);
      await tap(tester, find.text('open_book_page'));
      expect(find.text('page b1'), findsOneWidget);
      expect(result, isFalse);
    });

    testWidgets('a wishlist entry is not lent', (tester) async {
      books.mockBooks = [
        Book(id: 'w1', title: 'Candide', isbn: _isbn, owned: false),
      ];
      await scan(tester);

      expect(find.text('scan_lend_not_owned'), findsOneWidget);
    });

    testWidgets('an owned book wins over a wishlist entry of the same ISBN', (
      tester,
    ) async {
      books.mockBooks.insert(
        0,
        Book(id: 'w1', title: 'Wished', isbn: _isbn, owned: false),
      );
      await scan(tester);

      expect(find.text('Candide'), findsOneWidget);
      expect(confirm, findsOneWidget);
    });
  });

  testWidgets('of two records of one ISBN, lends the one still on the shelf', (
    tester,
  ) async {
    books.mockBooks = [
      Book(id: 'out', title: 'Lent out', isbn: '207036822X', owned: true),
      Book(id: 'in', title: 'On the shelf', isbn: _isbn, owned: true),
    ];
    copies = _CopiesPerBook({
      'out': [_copy('c1', status: 'loaned')],
      'in': [_copy('c2')],
    });
    await scan(tester);

    expect(find.text('no_available_copies'), findsNothing);
    await lendToKnown(tester, 'Ana');
    expect(loans.createdLoans.single['copy_id'], 'c2');
  });

  group('a book missing from the library', () {
    setUp(() {
      books
        ..mockBooks = []
        ..mockBook = Book(id: 'new', title: 'Zadig', owned: true);
    });

    testWidgets('is added, then lent', (tester) async {
      addResult = 'new';
      await scan(tester);
      expect(find.text('scan_lend_missing_title'), findsOneWidget);
      await tap(tester, find.text('add_to_library'));
      expect(addExtras, [
        {'isbn': _isbn},
      ]);
      await tap(tester, find.text('save'));
      expect(find.text('Zadig'), findsOneWidget);
      await lendToKnown(tester, 'Ana');

      expect(loans.createdLoans, hasLength(1));
    });

    testWidgets('another edition added online: says the scanned one is not in', (
      tester,
    ) async {
      addResult = true;
      await scan(tester);
      await tap(tester, find.text('add_to_library'));
      await tester.tap(find.text('save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      expect(find.text('scan_lend_missing_title'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(result, isFalse);
    });

    testWidgets('an abandoned form ends there', (tester) async {
      await scan(tester);
      await tap(tester, find.text('add_to_library'));
      await tap(tester, find.text('save'));

      expect(find.byType(AlertDialog), findsNothing);
      expect(result, isFalse);
    });

    testWidgets('declining to add it opens no form', (tester) async {
      await scan(tester);
      await tap(tester, find.text('cancel'));

      expect(addExtras, isEmpty);
      expect(result, isFalse);
    });
  });

  testWidgets('an unreadable library is not taken for a missing book', (
    tester,
  ) async {
    books = _UnreadableBooks();
    await scan(tester);

    expect(find.text('error_loading_library'), findsOneWidget);
    expect(find.text('scan_lend_missing_title'), findsNothing);
  });

  group('typing a name', () {
    testWidgets('with nobody known, creates the contact and lends', (
      tester,
    ) async {
      contacts.mockContacts = [];
      await scan(tester);
      await tester.enterText(find.byType(TextField), '  Marie   Dupont ');
      await tester.pump();
      await tap(tester, confirm);

      expect(contacts.createdContacts.single, {
        'type': 'borrower',
        'name': 'Marie Dupont',
        'library_owner_id': 1,
        'is_active': true,
      });
      expect(loans.createdLoans, hasLength(1));
      expect(find.text('book_lent_to Marie Dupont'), findsOneWidget);
    });

    testWidgets('cancelling creates nobody', (tester) async {
      await scan(tester);
      await tester.enterText(find.byType(TextField), 'Marie');
      await tester.pump();
      await tap(tester, find.text('cancel'));

      expect(contacts.createdContacts, isEmpty);
      expect(loans.createdLoans, isEmpty);
    });

    testWidgets('a known name is proposed instead of created again', (
      tester,
    ) async {
      contacts.mockContacts = [
        Contact(id: 'p1', type: 'borrower', name: 'Léa', firstName: 'Zoé'),
      ];
      await scan(tester);
      await tester.enterText(find.byType(TextField), 'zoe lea');
      await tester.pump();

      expect(find.text('loan_person_known'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(confirm).onPressed, isNull);
      await tap(tester, find.widgetWithText(ListTile, 'Zoé Léa'));
      await tap(tester, confirm);

      expect(contacts.createdContacts, isEmpty);
      expect(loans.createdLoans.single['contact_id'], 'p1');
    });

    testWidgets('a library is read out apart from a contact of its name', (
      tester,
    ) async {
      contacts.mockContacts = [
        Contact(id: 'p1', type: 'borrower', name: 'Zoe Library'),
      ];
      await scan(tester);
      await tester.enterText(find.byType(TextField), 'zoe');
      await tester.pump();

      final rows = find.widgetWithText(ListTile, 'Zoe Library');
      expect(
        [for (var i = 0; i < 2; i++) tester.getSemantics(rows.at(i)).label],
        ['Zoe Library', 'library\nZoe Library'],
      );
    });

    testWidgets('typing after picking someone lends to the typed name', (
      tester,
    ) async {
      await scan(tester);
      await tap(tester, find.byType(DropdownButtonFormField<LoanRecipient>));
      await tap(tester, find.text('Ana').last);
      await tester.enterText(find.byType(TextField), 'Marie');
      await tester.pump();
      await tap(tester, confirm);

      expect(contacts.createdContacts.single['name'], 'Marie');
    });
  });

  group('the Actions sheet', () {
    testWidgets('finds the action and runs it once closed', (tester) async {
      await pumpApp(tester);
      await tap(tester, find.text('actions'));
      await tester.enterText(find.byType(TextField), 'prêt');
      await tester.pumpAndSettle();
      await tap(tester, find.text('quick_lend_book'));
      await tap(tester, find.text('scan'));
      await lendToKnown(tester, 'Ana');

      expect(loans.createdLoans, hasLength(1));
      expect(find.byType(QuickActionsSheet), findsNothing);
    });

    testWidgets('a book added on the way is reported even without a loan', (
      tester,
    ) async {
      books
        ..mockBooks = []
        ..mockBook = Book(id: 'new', title: 'Zadig', owned: true);
      addResult = 'new';
      await pumpApp(tester);
      await tap(tester, find.text('actions'));
      await tester.enterText(find.byType(TextField), 'lend');
      await tester.pumpAndSettle();
      await tap(tester, find.text('quick_lend_book'));
      await tap(tester, find.text('scan'));
      await tap(tester, find.text('add_to_library'));
      await tap(tester, find.text('save'));
      await tap(tester, find.text('cancel'));

      expect(loans.createdLoans, isEmpty);
      expect(booksAdded, 1);
    });

    testWidgets('a card set to it falls back once lending is off', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'quick_action_custom_slot': 'lend_book',
      });
      await pumpApp(tester);
      await tap(tester, find.text('actions'));
      expect(find.text('quick_lend_book'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      await theme.setCanLendBooks(false);
      await tap(tester, find.text('actions'));
      expect(find.text('quick_lend_book'), findsNothing);
      await tester.enterText(find.byType(TextField), 'lend');
      await tester.pumpAndSettle();
      expect(find.text('quick_lend_book'), findsNothing);
    });
  });

  testWidgets('a milestone can be celebrated from the root navigator', (
    tester,
  ) async {
    await pumpApp(tester);
    final root = tester.state<NavigatorState>(find.byType(Navigator).first);
    MilestoneCelebration.celebrate(root.context, {});
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
