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
import 'package:bibliogenius/data/repositories_impl/loan_repository_impl.dart';
import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/models/contact.dart';
import 'package:bibliogenius/models/copy.dart';
import 'package:bibliogenius/models/loan.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/utils/return_outcome.dart';
import 'package:bibliogenius/utils/scan_to_return.dart';
import 'package:bibliogenius/widgets/quick_actions_sheet.dart';

import '../helpers/fake_returns.dart';
import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

const _isbn = '9782070368228';
const _library = 'Zoe Library';

class _Api extends MockApiService with IncomingRequests, GivenBack {
  _Api(this.requestLoans);

  @override
  final RecordingLoans requestLoans;
}

class _FailingLoansApi extends MockApiService {
  @override
  Future<Response> getLoans({String? status, int? contactId}) async => Response(
    requestOptions: RequestOptions(path: '/api/loans'),
    statusCode: 400,
    data: {'error': 'locked'},
  );
}

class _UnreadableLoans extends RecordingLoans {
  @override
  Future<List<Loan>> getActiveLoans() async => throw Exception('locked');
}

/// Every contact is a library or a friend, by name.
class _Contacts extends MockContactRepository {
  final Set<String> libraries = {'contact-$_library'};

  @override
  Future<Contact> getContact(String uuid) async => Contact(
    id: uuid,
    type: libraries.contains(uuid) ? 'Library' : 'borrower',
    name: uuid,
  );
}

void main() {
  late MockBookRepository books;
  late MockCopyRepository copies;
  late _Contacts contacts;
  late RecordingLoans loans;
  late _Api api;
  late ThemeProvider theme;
  late BookRefreshNotifier refresh;
  Object? scanned;
  bool? result;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    books = MockBookRepository()
      ..mockBooks = [
        Book(id: 'b1', title: 'Candide', isbn: _isbn, owned: true),
      ];
    copies = MockCopyRepository()
      ..mockCopies = [
        Copy(id: 'c1', bookId: 'b1', libraryId: 1, status: 'available'),
      ];
    contacts = _Contacts();
    loans = RecordingLoans();
    api = _Api(loans);
    theme = ThemeProvider()..setLocaleSync(const Locale('en'));
    refresh = BookRefreshNotifier();
    scanned = _isbn;
    result = null;
  });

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
                  onPressed: () async => result = await scanToReturn(context),
                  child: const Text('start'),
                ),
                TextButton(
                  onPressed: () async => result = await scanToGiveBack(context),
                  child: const Text('give back'),
                ),
                TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const QuickActionsSheet(),
                  ),
                  child: const Text('actions'),
                ),
              ],
            ),
          ),
        ),
        GoRoute(
          path: '/scan',
          builder: (_, _) => Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => context.pop(scanned),
                child: const Text('scan'),
              ),
            ),
          ),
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

  Future<void> scan(WidgetTester tester, {String from = 'start'}) async {
    await pumpApp(tester);
    await tap(tester, find.text(from));
    await tap(tester, find.text('scan'));
  }

  Future<void> scanAndConfirm(WidgetTester tester) async {
    await scan(tester);
    await tap(tester, find.text('record_return'));
  }

  testWidgets('one loan: shows book and borrower, then closes it', (
    tester,
  ) async {
    loans.mockLoans = [activeLoan('l1')];
    await scan(tester);
    expect(find.text('Candide'), findsOneWidget);
    expect(find.textContaining('lent_to: Ana'), findsOneWidget);
    expect(loans.returned, isEmpty);
    await tap(tester, find.text('record_return'));

    expect(loans.returned, ['l1']);
    expect(find.text('book_returned'), findsOneWidget);
    expect(result, isTrue);
    expect(refresh.refreshCount, 1);
  });

  testWidgets('declining to confirm changes nothing', (tester) async {
    loans.mockLoans = [activeLoan('l1')];
    await scan(tester);
    await tap(tester, find.text('cancel'));

    expect(loans.returned, isEmpty);
    expect(result, isFalse);
  });

  testWidgets('a cancelled scan does nothing', (tester) async {
    scanned = null;
    await scan(tester);

    expect(find.byType(AlertDialog), findsNothing);
    expect(result, isFalse);
  });

  testWidgets('several loans: asks which, and closes only that one', (
    tester,
  ) async {
    loans.mockLoans = [
      activeLoan('l1', copyId: 'c1', loanDate: '2026-11-02'),
      activeLoan('l2', copyId: 'c2', contactId: 'other-ana'),
    ];
    await scan(tester);
    expect(find.text('which_loan_returned'), findsOneWidget);
    expect(find.text('Nov 2, 2026'), findsOneWidget);
    await tap(tester, find.text('Dec 1, 2026'));
    await tap(tester, find.text('record_return'));

    expect(loans.returned, ['l2']);
    expect(loans.mockLoans.single.id, 'l1');
  });

  testWidgets('finds the loan on any record of the ISBN', (tester) async {
    books.mockBooks = [
      Book(id: 'b1', title: 'Here', isbn: _isbn, owned: true),
      Book(id: 'b2', title: 'Out', isbn: '2-07-036822-X', owned: true),
    ];
    loans.mockLoans = [activeLoan('l2', bookId: 'b2')];
    await scanAndConfirm(tester);

    expect(loans.returned, ['l2']);
  });

  group('nothing to give back', () {
    testWidgets('not lent: says so and opens the page', (tester) async {
      loans.mockLoans = [activeLoan('l9', bookId: 'another')];
      await scan(tester);
      expect(find.text('scan_return_not_lent'), findsOneWidget);
      await tap(tester, find.text('open_book_page'));

      expect(find.text('page b1'), findsOneWidget);
      expect(result, isFalse);
    });

    testWidgets('missing from the library: says so, offers nothing', (
      tester,
    ) async {
      books.mockBooks = [];
      await scan(tester);

      expect(find.text('scan_lend_missing_title'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
      await tap(tester, find.text('close'));
      expect(result, isFalse);
    });

    testWidgets('unreadable loans are not taken for no loan', (tester) async {
      loans = _UnreadableLoans();
      await scan(tester);

      expect(find.text('error_loading_library'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });

  test('the repository tells unreadable loans from none', () async {
    final repo = LoanRepositoryImpl(_FailingLoansApi());
    expect(await repo.getLoans(status: 'active'), isEmpty);
    await expectLater(repo.getActiveLoans(), throwsException);
  });

  group('a connected library', () {
    testWidgets('is told, and its loan is closed once', (tester) async {
      loans.mockLoans = [activeLoan('l1', contact: _library)];
      api.requests = [acceptedRequest('r1')];
      await scanAndConfirm(tester);

      expect(api.updates, [('r1', 'returned')]);
      expect(loans.mockLoans, isEmpty);
      expect(loans.returned, isEmpty);
      expect(result, isTrue);
    });

    testWidgets('is left alone when a friend returns the same book', (
      tester,
    ) async {
      loans.mockLoans = [
        activeLoan('l1', copyId: 'c1'),
        activeLoan('l2', copyId: 'c2', contact: _library),
      ];
      api.requests = [acceptedRequest('r1')];
      await scan(tester);
      await tap(tester, find.text('Ana'));
      await tap(tester, find.text('record_return'));

      expect(api.updates, isEmpty);
      expect(loans.returned, ['l1']);
      expect(loans.mockLoans.single.id, 'l2');
    });

    testWidgets('is not told for a friend, by an old request or its name', (
      tester,
    ) async {
      contacts.libraries.clear();
      loans.mockLoans = [activeLoan('l1', contact: _library)];
      api.requests = [acceptedRequest('r1')];
      await scanAndConfirm(tester);

      expect(api.updates, isEmpty);
      expect(loans.returned, ['l1']);
    });

    testWidgets('renamed since: is told, and the loan is closed here', (
      tester,
    ) async {
      loans.mockLoans = [activeLoan('l1', contact: _library)];
      api.requests = [acceptedRequest('r1', peer: 'New name')];
      await scanAndConfirm(tester);

      expect(api.updates, [('r1', 'returned')]);
      expect(loans.returned, ['l1']);
    });

    testWidgets('in doubt between two others, none is told', (tester) async {
      loans.mockLoans = [activeLoan('l1', contact: _library)];
      api.requests = [
        acceptedRequest('r1', peer: 'New name'),
        acceptedRequest('r2', peer: 'Someone else'),
      ];
      await scanAndConfirm(tester);

      expect(api.updates, isEmpty);
      expect(loans.returned, ['l1']);
    });

    testWidgets('with two copies, one return closes one loan', (tester) async {
      loans.mockLoans = [
        activeLoan('l1', copyId: 'c1', contact: _library),
        activeLoan(
          'l2',
          copyId: 'c2',
          contact: _library,
          loanDate: '2026-11-02',
        ),
      ];
      api.requests = [acceptedRequest('r1'), acceptedRequest('r2')];
      await scan(tester);
      await tap(tester, find.text('Nov 2, 2026'));
      await tap(tester, find.text('record_return'));

      expect(api.updates, hasLength(1));
      expect(loans.mockLoans, hasLength(1));
      expect(loans.returned, isEmpty);
    });

    testWidgets('unreachable request: the loan is closed all the same', (
      tester,
    ) async {
      loans.mockLoans = [activeLoan('l1', contact: _library)];
      api
        ..requests = [acceptedRequest('r1')]
        ..updateFails = true;
      await scanAndConfirm(tester);

      expect(loans.returned, ['l1']);
      expect(result, isTrue);
    });
  });

  testWidgets('a loan closed meanwhile is not announced as returned', (
    tester,
  ) async {
    loans.mockLoans = [activeLoan('l1')];
    await scan(tester);
    loans.mockLoans = [];
    await tap(tester, find.text('record_return'));

    expect(find.text('error_returning_book'), findsOneWidget);
    expect(find.text('book_returned'), findsNothing);
    expect(result, isFalse);
  });

  group('giving a borrowed book back', () {
    Copy borrowed(String id, String lender) => Copy(
      id: id,
      bookId: 'b1',
      libraryId: 1,
      status: 'borrowed',
      lenderDisplayName: lender,
      acquisitionDate: '2026-12-01',
    );

    setUp(() {
      books.mockBooks = [
        Book(id: 'b1', title: 'Candide', isbn: _isbn, owned: true),
      ];
      copies.mockCopies = [borrowed('c1', 'Bob')];
      loans.mockBorrowedCopies = [borrowed('c1', 'Bob')];
    });

    testWidgets('shows book and lender, then tells the lender', (
      tester,
    ) async {
      await scan(tester, from: 'give back');
      expect(find.text('Candide'), findsOneWidget);
      expect(find.textContaining('borrowed_from: Bob'), findsOneWidget);
      expect(api.givenBack, isEmpty);
      await tap(tester, find.text('record_return'));

      expect(api.givenBack, ['c1']);
      expect(find.text('book_returned_success'), findsOneWidget);
      expect(find.text('return_kept_title'), findsNothing);
      expect(result, isTrue);
      expect(refresh.refreshCount, 1);
    });

    testWidgets('offers to remove a book that is not owned', (tester) async {
      books.mockBooks = [
        Book(id: 'b1', title: 'Candide', isbn: _isbn, owned: false),
      ];
      await scan(tester, from: 'give back');
      await tap(tester, find.text('record_return'));
      expect(find.text('return_kept_title'), findsOneWidget);
      await tap(tester, find.text('return_keep_action'));

      expect(result, isTrue);
    });

    testWidgets('says when the lender could not be told', (tester) async {
      api.returnOutcome = ReturnOutcome.lenderNotNotified;
      await scan(tester, from: 'give back');
      await tap(tester, find.text('record_return'));

      expect(find.text('book_returned_lender_not_notified'), findsOneWidget);
    });

    testWidgets('a failure is not announced as a return', (tester) async {
      api.giveBackFails = true;
      await scan(tester, from: 'give back');
      await tap(tester, find.text('record_return'));

      expect(find.text('error_giving_back_book'), findsOneWidget);
      expect(result, isFalse);
    });

    testWidgets('asks to whom when two people lent it', (tester) async {
      loans.mockBorrowedCopies = [borrowed('c1', 'Bob'), borrowed('c2', 'Eve')];
      await scan(tester, from: 'give back');
      expect(find.text('which_lender_returned'), findsOneWidget);
      await tap(tester, find.text('Eve'));
      await tap(tester, find.text('record_return'));

      expect(api.givenBack, ['c2']);
    });

    testWidgets('not borrowed: says so', (tester) async {
      loans.mockBorrowedCopies = [];
      await scan(tester, from: 'give back');

      expect(find.text('scan_return_not_borrowed'), findsOneWidget);
    });

    testWidgets('each action handles the book of the other', (tester) async {
      await scan(tester);
      await tap(tester, find.text('record_return'));
      expect(api.givenBack, ['c1']);

      loans
        ..mockBorrowedCopies = []
        ..mockLoans = [activeLoan('l1')];
      await tap(tester, find.text('give back'));
      await tap(tester, find.text('scan'));
      await tap(tester, find.text('record_return'));
      expect(loans.returned, ['l1']);
    });

    testWidgets('a copy both lent and borrowed: each action does its own', (
      tester,
    ) async {
      loans.mockLoans = [activeLoan('l1')];
      await scan(tester, from: 'give back');
      await tap(tester, find.text('record_return'));

      expect(api.givenBack, ['c1']);
      expect(loans.returned, isEmpty);
    });
  });

  group('the Actions sheet', () {
    testWidgets('finds the action and runs it once closed', (tester) async {
      loans.mockLoans = [activeLoan('l1')];
      await pumpApp(tester);
      await tap(tester, find.text('actions'));
      await tester.enterText(find.byType(TextField), 'retour');
      await tester.pumpAndSettle();
      await tap(tester, find.text('quick_return_book'));
      await tap(tester, find.text('scan'));
      await tap(tester, find.text('record_return'));

      expect(loans.returned, ['l1']);
      expect(find.byType(QuickActionsSheet), findsNothing);
    });

    testWidgets('hides it once lending is off', (tester) async {
      SharedPreferences.setMockInitialValues({
        'quick_action_custom_slot': 'return_book',
      });
      await pumpApp(tester);
      await tap(tester, find.text('actions'));
      expect(find.text('quick_return_book'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      await theme.setCanLendBooks(false);
      await tap(tester, find.text('actions'));
      expect(find.text('quick_return_book'), findsNothing);
      await tester.enterText(find.byType(TextField), 'retour');
      await tester.pumpAndSettle();
      expect(find.text('quick_return_book'), findsNothing);
    });
  });
}
