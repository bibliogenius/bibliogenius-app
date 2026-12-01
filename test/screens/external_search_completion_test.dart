import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bibliogenius/data/repositories/copy_repository.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/flash_message_provider.dart';
import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/providers/notification_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/external_search_screen.dart';
import 'package:bibliogenius/services/api_service.dart';
import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';
import 'package:bibliogenius/providers/book_completion_provider.dart';
import '../helpers/book_completion.dart';

/// A book added from the external search is created from the search result
/// alone, which carries less than the sources know about it. The engine is
/// asked to add what is missing once the book exists (ADR-040).
class _SearchStub extends MockApiService {
  _SearchStub(this.results);

  final List<Map<String, dynamic>> results;

  @override
  Future<ExternalSearchResult> searchBooksWithNotices({
    String? query,
    String? title,
    String? author,
    String? publisher,
    String? subject,
    String? lang,
    String? source,
    bool autocomplete = false,
  }) async => ExternalSearchResult(results: results, notices: const []);

  @override
  Future<Response> getUserStatus() async => Response(
    requestOptions: RequestOptions(path: '/api/user/status'),
    statusCode: 200,
    data: const {'config': {}},
  );
}

class _QuietHubDirectoryProvider extends HubDirectoryProvider {
  @override
  void markCatalogDirty() {}

  @override
  Future<void> syncCatalogIfDirty() async {}
}

void main() {
  late _SearchStub api;
  late FakeBookFillFfi ffi;
  late BookCompletionProvider completion;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    api = _SearchStub([
      <String, dynamic>{
        'title': 'Retour en Afrique',
        'author': 'Chester Himes',
        'publisher': '10/18',
        'publication_year': 1984,
        'isbn': '9782264005564',
        'source': 'inventaire',
      },
    ]);
    ffi = FakeBookFillFfi();
    completion = testBookCompletionProvider(ffi);
  });

  testWidgets('a book added from the search is handed to the engine', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(
          path: '/search/external',
          builder: (_, _) => const ExternalSearchScreen(),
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
          ChangeNotifierProvider<NotificationProvider>(
            create: (_) => NotificationProvider(),
          ),
          ChangeNotifierProvider<BookCompletionProvider>.value(
            value: completion,
          ),
          Provider<CopyRepository>.value(value: MockCopyRepository()),
          Provider<ApiService>.value(value: api),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    router.push('/search/external?q=Retour+en+Afrique');
    // The loading shimmer animates forever: pump fixed frames.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    final add = find.byWidgetPredicate(
      (w) =>
          w is Icon &&
          (w.icon == Icons.add || w.icon == Icons.add_circle_outline),
    );
    await tester.ensureVisible(add.first);
    await tester.pump();
    await tester.tap(add.first);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(api.createdBooks.single['isbn'], '9782264005564');
    // The id the engine answered the creation with.
    expect(ffi.asked, ['123']);

    completion.dispose();
    // Let the "+1" animation and the toast run out.
    await tester.pump(const Duration(seconds: 5));
  });
}
