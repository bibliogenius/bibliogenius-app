import 'package:bibliogenius/data/repositories/book_repository.dart';
import 'package:bibliogenius/data/repositories/collection_repository.dart';
import 'package:bibliogenius/data/repositories/recommendation_repository.dart';
import 'package:bibliogenius/data/repositories/tag_repository.dart';
import 'package:bibliogenius/models/discovery.dart';
import 'package:bibliogenius/models/recommendation.dart';
import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/favorites_provider.dart';
import 'package:bibliogenius/providers/ownership_preference_provider.dart';
import 'package:bibliogenius/providers/recommendation_provider.dart';
import 'package:bibliogenius/providers/sort_preference_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/book_list_screen.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/sync_service.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// No recommendation: the head of the list asks for some.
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

/// Answers the library settings the list reads on load.
class _OfflineApiService extends MockApiService {
  @override
  Future<Response> getLibraryConfig() async => Response(
    requestOptions: RequestOptions(path: '/api/config'),
    statusCode: 200,
    data: <String, dynamic>{},
  );
}

/// Never syncs: the list asks for peers on load.
class _QuietSyncService extends SyncService {
  _QuietSyncService(super.api) : super(isLanEnabled: () => false);

  @override
  Future<void> syncAllPeers() async {}
}

// The "to shelve" list opens armed for filing in bulk: filing one batch
// must leave it armed for the next, not drop the reader in a plain list.
void main() {
  setUpAll(() async {
    await TranslationService.loadTranslations();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({'languageCode': 'en'});
  });

  final selectAll = find.byKey(const Key('selectAllBooksButton'));
  final fileButton = find.byKey(const Key('bulkAssignButton'));
  final confirm = find.byKey(const Key('bulkAssignConfirmButton'));

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  late MockCollectionRepository collections;

  Future<void> openToShelve(WidgetTester tester) async {
    final refresh = BookRefreshNotifier();
    final api = _OfflineApiService();
    collections = MockCollectionRepository();
    final books = MockBookRepository()
      ..mockBooks = [
        Book(id: 'b1', title: 'The Anomaly', readingStatus: 'to_read'),
        Book(id: 'b2', title: 'Mrs Dalloway', readingStatus: 'read'),
      ];
    final router = GoRouter(
      initialLocation: '/to-shelve',
      routes: [
        GoRoute(
          path: '/to-shelve',
          builder: (_, _) => Scaffold(
            body: BookListScreen(
              isTabView: true,
              unshelvedOnly: true,
              showBackToShelves: true,
              startInSelection: true,
            ),
          ),
        ),
        GoRoute(path: '/shelves', builder: (_, _) => const Scaffold()),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(
            create: (_) => ThemeProvider()..setLocaleSync(const Locale('en')),
          ),
          ChangeNotifierProvider<BookRefreshNotifier>.value(value: refresh),
          Provider<BookRepository>.value(value: books),
          Provider<TagRepository>.value(value: MockTagRepository()),
          Provider<ApiService>.value(value: api),
          Provider<SyncService>.value(value: _QuietSyncService(api)),
          Provider<CollectionRepository>.value(value: collections),
          ChangeNotifierProvider<RecommendationProvider>(
            create: (_) =>
                RecommendationProvider(_NoRecommendations(), refresh),
          ),
          ChangeNotifierProvider<FavoritesProvider>(
            create: (_) => FavoritesProvider(collections, refresh),
          ),
          ChangeNotifierProvider<SortPreferenceProvider>(
            create: (_) => SortPreferenceProvider()..load(),
          ),
          ChangeNotifierProvider<OwnershipPreferenceProvider>(
            create: (_) => OwnershipPreferenceProvider(),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await settle(tester);
  }

  /// Ticks one book and files it in a new collection.
  Future<void> fileOneBook(WidgetTester tester) async {
    await tester.tap(find.text('The Anomaly'));
    await tester.pump();
    await tester.tap(fileButton);
    await settle(tester);
    await tester.enterText(find.byType(TextFormField), 'Polars');
    await tester.tap(find.byIcon(Icons.add));
    await settle(tester);
    await tester.tap(confirm);
    await settle(tester);
  }

  testWidgets('filing a batch keeps the list armed for the next one', (
    tester,
  ) async {
    await openToShelve(tester);
    expect(selectAll, findsOneWidget);

    await fileOneBook(tester);

    // Filed for real: a failed filing keeps the selection too.
    expect(collections.lastAssignment?['bookIds'], ['b1']);
    expect(selectAll, findsOneWidget);
    // Still armed, with nothing ticked: the action waits for the next batch.
    expect(tester.widget<ButtonStyleButton>(fileButton).onPressed, isNull);
  });
}
