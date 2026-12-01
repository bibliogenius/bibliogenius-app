import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/data/repositories/book_repository.dart';
import 'package:bibliogenius/data/repositories/copy_repository.dart';
import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/providers/book_completion_provider.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/flash_message_provider.dart';
import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/scan_screen.dart';
import 'package:bibliogenius/services/api_service.dart';

import '../helpers/book_completion.dart';
import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// The batch scan looks each book up under the short wait and saves the
/// answers with nobody reviewing them one by one. Every book it creates is
/// therefore handed to the engine, which asks the slow sources afterwards
/// (ADR-040). A book already in the library is not: it only gains a copy.
class _QuietHubDirectoryProvider extends HubDirectoryProvider {
  @override
  void markCatalogDirty() {}

  @override
  Future<void> syncCatalogIfDirty() async {}
}

/// Gives each created book an id of its own, derived from its ISBN.
class _IdPerIsbnRepository extends MockBookRepository {
  @override
  Future<Book> createBook(Map<String, dynamic> bookData) async {
    await super.createBook(bookData);
    return Book(id: 'id-${bookData['isbn']}', title: bookData['title'] ?? '');
  }
}

void main() {
  const connectivityChannel = MethodChannel(
    'dev.fluttercommunity.plus/connectivity',
  );

  late MockApiService api;
  late _IdPerIsbnRepository bookRepo;
  late FakeBookFillFfi ffi;
  late BookCompletionProvider completion;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    api = MockApiService();
    bookRepo = _IdPerIsbnRepository();
    ffi = FakeBookFillFfi();
    completion = testBookCompletionProvider(ffi);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(connectivityChannel, (call) async {
          return call.method == 'check' ? <String>['wifi'] : null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(connectivityChannel, null);
  });

  Future<void Function(BarcodeCapture)> pumpScanner(WidgetTester tester) async {
    late void Function(BarcodeCapture) onDetect;
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(
          path: '/scan',
          builder: (_, _) => ScanScreen(
            batchMode: true,
            controller: MockMobileScannerController(),
            scannerBuilder: (ctx, ctrl, detect) {
              onDetect = detect;
              return const SizedBox.expand(key: Key('mockScanner'));
            },
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ApiService>.value(value: api),
          Provider<BookRepository>.value(value: bookRepo),
          Provider<CopyRepository>.value(value: MockCopyRepository()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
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
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/scan');
    await tester.pumpAndSettle();
    return onDetect;
  }

  Future<void> scan(
    WidgetTester tester,
    void Function(BarcodeCapture) onDetect, {
    required String isbn,
    required String title,
  }) async {
    api.lookupResult = {'title': title, 'author': 'Albert Camus'};
    onDetect(BarcodeCapture(barcodes: [Barcode(rawValue: isbn)]));
    await tester.pumpAndSettle();
  }

  testWidgets('every book the batch creates is handed to the engine', (
    tester,
  ) async {
    final onDetect = await pumpScanner(tester);
    await scan(tester, onDetect, isbn: '9782070612918', title: 'La Peste');
    await scan(tester, onDetect, isbn: '9782070360024', title: "L'Exil");
    // Each scan leaves a toast over the save button: press the button
    // itself rather than the spot it occupies.
    tester
        .widget<ElevatedButton>(
          find.ancestor(
            of: find.byIcon(Icons.save),
            matching: find.byWidgetPredicate((w) => w is ElevatedButton),
          ),
        )
        .onPressed!();
    await tester.pumpAndSettle();

    expect(bookRepo.calls, contains('createBook:9782070612918'));
    expect(ffi.asked, ['id-9782070612918', 'id-9782070360024']);
    completion.dispose();
  });
}
