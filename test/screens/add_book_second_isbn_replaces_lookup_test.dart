import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/data/repositories/book_repository.dart';
import 'package:bibliogenius/data/repositories/collection_repository.dart';
import 'package:bibliogenius/data/repositories/copy_repository.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/add_book_screen.dart';
import 'package:bibliogenius/services/api_service.dart';

import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// Looking up a second ISBN in the same form used to fill only the fields
/// still empty: the form kept the first book's title, author and publisher
/// under the second book's ISBN.
void main() {
  late MockApiService api;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dotenv.testLoad();
    api = MockApiService();
  });

  Future<void> pumpAddScreen(WidgetTester tester, {String? isbn}) async {
    // The form is a ListView: fields below the fold are not built at the
    // default test size, so the assertions could not find them.
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      initialLocation: '/add',
      routes: [
        GoRoute(path: '/add', builder: (_, _) => AddBookScreen(isbn: isbn)),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<BookRefreshNotifier>(
            create: (_) => BookRefreshNotifier(),
          ),
          Provider<BookRepository>.value(value: MockBookRepository()),
          Provider<CollectionRepository>.value(
            value: MockCollectionRepository(),
          ),
          Provider<CopyRepository>.value(value: MockCopyRepository()),
          Provider<ApiService>.value(value: api),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, String key) {
    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(TextField),
        matchRoot: true,
      ),
    );
    return field.controller?.text ?? '';
  }

  /// Types another ISBN and waits past the lookup debounce.
  Future<void> typeIsbn(WidgetTester tester, String isbn) async {
    await tester.enterText(find.byKey(const Key('isbnField')), isbn);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
  }

  const first = {
    'title': 'Das Neinhorn',
    'authors': ['Marc-Uwe Kling'],
    'publisher': 'Carlsen',
    'year': 2019,
    'summary': 'First summary',
    'page_count': 48,
  };

  testWidgets('a second ISBN replaces what the first lookup filled', (
    tester,
  ) async {
    api.lookupResult = first;
    await pumpAddScreen(tester, isbn: '9783551518415');
    expect(textOf(tester, 'titleField'), 'Das Neinhorn');

    api.lookupResult = {
      'title': 'Manolito Gafotas',
      'authors': ['Elvira Lindo'],
      'publisher': 'Alfaguara',
    };
    await typeIsbn(tester, '9788420464534');

    expect(api.lookups, contains('lookupBook:9788420464534'));
    expect(textOf(tester, 'titleField'), 'Manolito Gafotas');
    expect(textOf(tester, 'publisherField'), 'Alfaguara');
    expect(find.text('Elvira Lindo'), findsOneWidget);
    expect(find.text('Marc-Uwe Kling'), findsNothing);
    // The second record has none of these: the first book's must not stay.
    expect(textOf(tester, 'yearField'), '');
    expect(textOf(tester, 'summaryField'), '');
    expect(textOf(tester, 'pageCountField'), '');
  });

  testWidgets('a field corrected by hand survives the second lookup', (
    tester,
  ) async {
    api.lookupResult = first;
    await pumpAddScreen(tester, isbn: '9783551518415');

    await tester.enterText(find.byKey(const Key('summaryField')), 'My notes');
    await tester.pump();

    api.lookupResult = {'title': 'Manolito Gafotas', 'summary': 'Other'};
    await typeIsbn(tester, '9788420464534');

    expect(textOf(tester, 'titleField'), 'Manolito Gafotas');
    expect(textOf(tester, 'summaryField'), 'My notes');
  });

  testWidgets('an ISBN no source knows empties what the first lookup filled', (
    tester,
  ) async {
    api.lookupResult = first;
    await pumpAddScreen(tester, isbn: '9783551518415');

    api.lookupResult = null;
    await typeIsbn(tester, '9788420464534');

    expect(textOf(tester, 'titleField'), '');
    expect(textOf(tester, 'publisherField'), '');
    expect(find.text('Marc-Uwe Kling'), findsNothing);
  });

  testWidgets('a lookup failing again for the same ISBN keeps the form', (
    tester,
  ) async {
    api.lookupResult = first;
    await pumpAddScreen(tester, isbn: '9783551518415');

    // No network any more, and the search button is pressed again.
    api.lookupResult = null;
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('isbnField')),
        matching: find.byIcon(Icons.search),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      api.lookups.where((l) => l == 'lookupBook:9783551518415').length,
      2,
    );
    expect(textOf(tester, 'titleField'), 'Das Neinhorn');
    expect(textOf(tester, 'publisherField'), 'Carlsen');
    expect(find.text('Marc-Uwe Kling'), findsOneWidget);
  });

  test('a lookup writes over an empty field or a value a source wrote', () {
    expect(AddBookScreen.lookupMayReplace('', null), isTrue);
    expect(AddBookScreen.lookupMayReplace('Carlsen', 'Carlsen'), isTrue);
    expect(AddBookScreen.lookupMayReplace('Mine', 'Carlsen'), isFalse);
    expect(AddBookScreen.lookupMayReplace('Mine', null), isFalse);
  });
}
