import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/data/repositories/collection_repository.dart';
import 'package:bibliogenius/data/repositories/copy_repository.dart';
import 'package:bibliogenius/models/book_sequence.dart';
import 'package:bibliogenius/models/collection.dart';
import 'package:bibliogenius/models/collection_book.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/notification_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/collection/collection_detail_screen.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/widgets/series_frieze_widget.dart';

import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// A book opened from a collection, or from the series timeline of a book
/// page, steps through that collection in the order it is shown.

Collection _collection({bool series = false}) => Collection(
  id: 'c1',
  name: 'Les Rougon-Macquart',
  source: series ? 'series' : 'manual',
  createdAt: '2026-01-01T00:00:00Z',
  updatedAt: '2026-01-01T00:00:00Z',
);

CollectionBook _member(String id, String title, {int? volume}) =>
    CollectionBook(
      bookId: id,
      title: title,
      isOwned: true,
      volumeNumber: volume,
    );

void main() {
  late MockCollectionRepository collectionRepo;

  setUp(() {
    SharedPreferences.setMockInitialValues({'languageCode': 'en'});
    TranslationService.setPoTranslationsForTest({'en': {}});
    collectionRepo = MockCollectionRepository()
      ..mockCollectionBooks = [
        _member('b1', 'La Fortune des Rougon', volume: 1),
        _member('b2', 'La Curée', volume: 2),
        _member('b3', 'Le Ventre de Paris', volume: 3),
      ];
  });

  tearDown(() => TranslationService.setPoTranslationsForTest({}));

  Future<void> pump(
    WidgetTester tester,
    Widget home,
    void Function(Object? extra) onBookRoute,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => home),
        GoRoute(
          path: '/books/:id',
          builder: (_, state) {
            onBookRoute(state.extra);
            return const Scaffold();
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(
            create: (_) => ThemeProvider()..setLocaleSync(const Locale('en')),
          ),
          ChangeNotifierProvider<BookRefreshNotifier>(
            create: (_) => BookRefreshNotifier(),
          ),
          ChangeNotifierProvider<NotificationProvider>(
            create: (_) => NotificationProvider(),
          ),
          Provider<CollectionRepository>.value(value: collectionRepo),
          Provider<CopyRepository>.value(value: MockCopyRepository()),
          Provider<ApiService>.value(value: MockApiService()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectSequenceAroundTheCuree(Object? extra) {
    expect(extra, isA<BookSequence>());
    final sequence = extra as BookSequence;
    expect(sequence.current.id, 'b2');
    expect(sequence.previous?.id, 'b1');
    expect(sequence.next?.id, 'b3');
    // Members are summaries: the page loads the whole book itself.
    expect(sequence.prefill, isNull);
  }

  testWidgets('a book opened from a collection steps through it', (
    tester,
  ) async {
    Object? extra;
    await pump(
      tester,
      CollectionDetailScreen(collection: _collection()),
      (e) => extra = e,
    );

    await tester.tap(find.text('La Curée'));
    await tester.pumpAndSettle();

    expectSequenceAroundTheCuree(extra);
  });

  testWidgets('a volume opened from the series timeline steps through it', (
    tester,
  ) async {
    Object? extra;
    await pump(
      tester,
      Scaffold(
        body: SeriesFriezeWidget(
          collection: _collection(series: true),
          currentBookId: 'b1',
        ),
      ),
      (e) => extra = e,
    );

    await tester.tap(find.text('La Curée'));
    await tester.pumpAndSettle();

    expectSequenceAroundTheCuree(extra);
  });
}
