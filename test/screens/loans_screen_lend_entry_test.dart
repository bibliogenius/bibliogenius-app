import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/data/repositories/contact_repository.dart';
import 'package:bibliogenius/data/repositories/loan_repository.dart';
import 'package:bibliogenius/models/loan.dart';
import 'package:bibliogenius/models/contact.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/providers/pending_peers_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/borrow_requests_screen.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/services/translation_service.dart';

import '../helpers/fake_returns.dart';
import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// No peer request sent or pending.
class _QuietApi extends MockApiService with IncomingRequests, GivenBack {
  List<Map<String, dynamic>> borrowed = [];

  @override
  Future<Response> getBorrowedCopies() async => _answer({'loans': borrowed});

  _QuietApi(this.requestLoans);

  @override
  final RecordingLoans requestLoans;

  Response _answer(Object data) => Response(
    requestOptions: RequestOptions(path: '/api/peers'),
    statusCode: 200,
    data: data,
  );

  @override
  Future<Response> getOutgoingRequests() async => _answer(<dynamic>[]);

  @override
  Future<Response> getPendingPeers() async =>
      _answer({'requests': <dynamic>[]});
}

/// Lending and returning by scan start from the "Lent" tab (a return needs loans in it),
/// and only while the lending module is on.
void main() {
  late ThemeProvider theme;
  late RecordingLoans loans;
  late _QuietApi api;
  late MockContactRepository contacts;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    theme = ThemeProvider()..setLocaleSync(const Locale('en'));
    loans = RecordingLoans();
    api = _QuietApi(loans);
    contacts = MockContactRepository();
    // The longest labels among the eight languages.
    TranslationService.setPoTranslationsForTest({
      'en': {
        'quick_lend_book': 'Даване на книга назаем',
        'quick_return_book': 'Получаване на книга обратно',
      },
    });
  });

  tearDown(() => TranslationService.setPoTranslationsForTest({}));

  Future<void> pumpScreen(
    WidgetTester tester, {
    double textScale = 1,
    double width = 360,
    String filter = 'returned',
    String tab = 'lent',
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            // By default the one loan is active, so its card is filtered out: only the
            // bar above the list is laid out, the subject of these tests.
            body: LoansScreen(
              isTabView: true,
              initialTab: tab,
              initialStatusFilter: filter,
            ),
          ),
        ),
        GoRoute(
          path: '/scan',
          builder: (_, _) => const Scaffold(body: Text('scanner')),
        ),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: theme),
          ChangeNotifierProvider(
            create: (_) => HubDirectoryProvider(ffi: FfiService()),
          ),
          ChangeNotifierProvider(create: (_) => PendingPeersProvider(api)),
          ChangeNotifierProvider(create: (_) => BookRefreshNotifier()),
          Provider<ApiService>.value(value: api),
          Provider<LoanRepository>.value(value: loans),
          Provider<ContactRepository>.value(value: contacts),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  Future<void> expectScannerOpens(WidgetTester tester, Finder button) async {
    await tester.tap(button);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('scanner'), findsOneWidget);
    await close(tester);
  }

  testWidgets('an empty tab offers to lend', (tester) async {
    await theme.setCanBorrowBooks(false);
    await pumpScreen(tester);
    await expectScannerOpens(tester, find.text('Даване на книга назаем'));
  });

  testWidgets('a tab with loans offers it too, at 44 px at least', (
    tester,
  ) async {
    await theme.setCanBorrowBooks(false);
    loans.mockLoans = [activeLoan('l1')];
    await pumpScreen(tester);
    final button = find.byKey(const Key('scanToLendButton'));
    expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
    await expectScannerOpens(tester, button);
  });

  List<Loan> fiveOut() => [
    for (var i = 0; i < 5; i++) activeLoan('l$i', copyId: 'c$i'),
  ];

  testWidgets('no return scan with few loans out', (tester) async {
    await theme.setCanBorrowBooks(false);
    loans.mockLoans = [
      ...fiveOut().take(4),
      Loan(
        id: 'old',
        copyId: 'c9',
        contactId: 'x',
        libraryId: 1,
        loanDate: '2026-01-01',
        dueDate: '2026-02-01',
        returnDate: '2026-01-20',
        status: 'returned',
        contactName: 'Ana',
        bookTitle: 'Candide',
      ),
    ];
    // No card shown: only the bar above the list is under test.
    await pumpScreen(tester, filter: 'overdue');
    expect(find.byKey(const Key('scanToLendButton')), findsOneWidget);
    expect(find.byKey(const Key('scanToReturnButton')), findsNothing);
    await close(tester);
  });

  testWidgets('and to scan a return from five out, at 44 px at least', (
    tester,
  ) async {
    await theme.setCanBorrowBooks(false);
    loans.mockLoans = fiveOut();
    await pumpScreen(tester);
    final button = find.byKey(const Key('scanToReturnButton'));
    expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
    await expectScannerOpens(tester, button);
  });

  for (final (platform, icon) in [
    (TargetPlatform.iOS, CupertinoIcons.barcode),
    (TargetPlatform.windows, Icons.keyboard_outlined),
  ]) {
    testWidgets('the icon tells camera from typing on $platform', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      await theme.setCanBorrowBooks(false);
      loans.mockLoans = fiveOut();
      await pumpScreen(tester);
      expect(find.byIcon(icon), findsNWidgets(2));
      await close(tester);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('lending stands out, clearing the history is in a menu', (
    tester,
  ) async {
    await theme.setCanBorrowBooks(false);
    loans.mockLoans = [activeLoan('l1')];
    await pumpScreen(tester);
    expect(
      find.byWidgetPredicate(
        (w) => w is FilledButton && w.key == const Key('scanToLendButton'),
      ),
      findsOneWidget,
    );
    expect(find.text('clean_returned_loans'), findsNothing);
    await tester.tap(find.byKey(const Key('lentTabMenu')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('clean_returned_loans'), findsOneWidget);
    await close(tester);
  });

  testWidgets('long labels in twice larger text do not overflow a phone', (
    tester,
  ) async {
    await theme.setCanBorrowBooks(false);
    loans.mockLoans = fiveOut();
    await pumpScreen(tester, textScale: 2);
    expect(find.byKey(const Key('scanToLendButton')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('no entry once the lending module is off', (tester) async {
    await theme.setCanLendBooks(false);
    loans.mockLoans = [activeLoan('l1')];
    await pumpScreen(tester);
    expect(find.text('Даване на книга назаем'), findsNothing);
    expect(find.text('Получаване на книга обратно'), findsNothing);
    await close(tester);
  });

  group('"Mark returned" on a loan', () {
    Future<void> markReturned(WidgetTester tester) async {
      await pumpScreen(tester, width: 1000, filter: 'active');
      await tester.tap(find.text('btn_mark_returned'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    testWidgets('closes the loan of a contact', (tester) async {
      loans.mockLoans = [activeLoan('l1')];
      await markReturned(tester);

      expect(loans.returned, ['l1']);
      expect(find.text('snack_loan_returned'), findsOneWidget);
      await close(tester);
    });

    testWidgets('tells a connected library', (tester) async {
      loans.mockLoans = [activeLoan('l1', contact: 'Zoe Library')];
      api.requests = [acceptedRequest('r1')];
      contacts.mockContact = Contact(
        id: 'z',
        type: 'Library',
        name: 'Zoe Library',
      );
      await markReturned(tester);

      expect(api.updates, [('r1', 'returned')]);
      expect(loans.mockLoans, isEmpty);
      expect(find.text('snack_loan_returned'), findsOneWidget);
      await close(tester);
    });
  });

  group('the "Borrowed" tab', () {
    setUp(
      () => api.borrowed = [
        {
          'id': 'c7',
          'book_id': 'b7',
          'title': 'Zadig',
          'status': 'borrowed',
          'lender_display_name': 'Bob',
        },
      ],
    );

    testWidgets('"Give back" gives the copy back, once confirmed', (
      tester,
    ) async {
      await pumpScreen(tester, width: 1000, tab: 'borrowed');
      expect(find.byKey(const Key('scanToGiveBackButton')), findsNothing);
      await tester.tap(find.text('btn_give_back'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(api.givenBack, isEmpty);
      await tester.tap(find.text('confirm'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }

      expect(api.givenBack, ['c7']);
      expect(find.text('book_returned_success'), findsOneWidget);
      await close(tester);
    });
  });
}
