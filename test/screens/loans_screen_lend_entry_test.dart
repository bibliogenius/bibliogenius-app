import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/data/repositories/loan_repository.dart';
import 'package:bibliogenius/models/loan.dart';
import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/providers/pending_peers_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/borrow_requests_screen.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/services/translation_service.dart';

import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// No peer request, received, sent or pending.
class _QuietApi extends MockApiService {
  Response _answer(Object data) => Response(
    requestOptions: RequestOptions(path: '/api/peers'),
    statusCode: 200,
    data: data,
  );

  @override
  Future<Response> getIncomingRequests() async => _answer(<dynamic>[]);

  @override
  Future<Response> getOutgoingRequests() async => _answer(<dynamic>[]);

  @override
  Future<Response> getPendingPeers() async =>
      _answer({'requests': <dynamic>[]});
}

/// Lending by scan starts from the "Lent" tab, with or without loans in it,
/// and only while the lending module is on.
void main() {
  late ThemeProvider theme;
  late MockLoanRepository loans;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    theme = ThemeProvider()..setLocaleSync(const Locale('en'));
    loans = MockLoanRepository();
    // The longest labels among the eight languages.
    TranslationService.setPoTranslationsForTest({
      'en': {
        'quick_lend_book': 'Даване на книга назаем',
        'clean_returned_loans': 'Zurückgegebene Ausleihen bereinigen',
      },
    });
  });

  tearDown(() => TranslationService.setPoTranslationsForTest({}));

  Loan loan() => Loan(
    id: 'l1',
    copyId: 'c1',
    contactId: 'p1',
    libraryId: 1,
    loanDate: '2026-12-01',
    dueDate: '2099-12-22',
    status: 'active',
    contactName: 'Ana',
    bookTitle: 'Candide',
  );

  Future<void> pumpScreen(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final api = _QuietApi();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            // The one loan is active, so its card is filtered out: only the
            // bar above the list is laid out, the subject of these tests.
            body: LoansScreen(
              isTabView: true,
              initialTab: 'lent',
              initialStatusFilter: 'returned',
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
          Provider<ApiService>.value(value: api),
          Provider<LoanRepository>.value(value: loans),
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
    loans.mockLoans = [loan()];
    await pumpScreen(tester);
    final button = find.byKey(const Key('scanToLendButton'));
    expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
    await expectScannerOpens(tester, button);
  });

  testWidgets('long labels in large text do not overflow a phone', (
    tester,
  ) async {
    await theme.setCanBorrowBooks(false);
    loans.mockLoans = [loan()];
    await pumpScreen(tester, textScale: 1.5);
    expect(find.byKey(const Key('scanToLendButton')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('no entry once the lending module is off', (tester) async {
    await theme.setCanLendBooks(false);
    loans.mockLoans = [loan()];
    await pumpScreen(tester);
    expect(find.text('Даване на книга назаем'), findsNothing);
    await close(tester);
  });
}
