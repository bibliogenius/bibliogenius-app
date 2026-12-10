import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/data/repositories/book_repository.dart';
import 'package:bibliogenius/data/repositories/collection_repository.dart';
import 'package:bibliogenius/data/repositories/copy_repository.dart';
import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/models/copy.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/edit_book_screen.dart';
import 'package:bibliogenius/services/api_service.dart';

import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

/// The edit form's "I own this book" switch and the availability section
/// under it.
///
/// Availability (available, lent, borrowed, lost) describes a copy, and a
/// book that is not owned has none: the section goes as soon as the switch
/// is off. Releasing ownership deletes the copies, so a copy that is out
/// (lent, or borrowed from someone) locks the switch, as the book page does:
/// deleting it would leave a live loan pointing at nothing.
class _QuietHubDirectoryProvider extends HubDirectoryProvider {
  @override
  void markCatalogDirty() {}

  @override
  Future<void> syncCatalogIfDirty() async {}
}

/// Answers the copies only when the test says so, to act on the form
/// before they arrive.
class _SlowCopyRepository extends MockCopyRepository {
  final copiesLoaded = Completer<List<Copy>>();

  @override
  Future<List<Copy>> getBookCopies(String bookId) => copiesLoaded.future;
}

const _availabilityIcon = Icons.inventory_2_outlined;
const _blockedKey = 'book_ownership_release_blocked';

void main() {
  late MockBookRepository bookRepo;
  late MockCopyRepository copyRepo;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    bookRepo = MockBookRepository();
    copyRepo = MockCopyRepository();
  });

  Future<void> pumpEdit(WidgetTester tester, Book book) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    bookRepo.mockBook = book;
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(
          path: '/edit',
          builder: (_, _) => EditBookScreen(book: book),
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
          Provider<BookRepository>.value(value: bookRepo),
          Provider<CollectionRepository>.value(
            value: MockCollectionRepository(),
          ),
          Provider<CopyRepository>.value(value: copyRepo),
          Provider<ApiService>.value(value: MockApiService()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/edit');
    await tester.pumpAndSettle();
  }

  Finder ownershipSwitch() => find.byWidgetPredicate(
    (w) => w is Switch && w.key == const ValueKey('ownershipSwitch'),
  );

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.check).first);
    await tester.pumpAndSettle();
  }

  testWidgets('turning ownership off hides availability, back on shows it', (
    tester,
  ) async {
    copyRepo.mockCopies = [Copy(id: 'c1', bookId: 'b1', libraryId: 1)];
    await pumpEdit(tester, Book(id: 'b1', title: 'La Peste', owned: true));

    expect(find.byIcon(_availabilityIcon), findsOneWidget);

    await tester.tap(ownershipSwitch());
    await tester.pumpAndSettle();
    expect(find.byIcon(_availabilityIcon), findsNothing);

    await tester.tap(ownershipSwitch());
    await tester.pumpAndSettle();
    expect(find.byIcon(_availabilityIcon), findsOneWidget);
  });

  testWidgets('a lent copy locks the switch and says why', (tester) async {
    final semantics = tester.ensureSemantics();
    copyRepo.mockCopies = [
      Copy(id: 'c1', bookId: 'b1', libraryId: 1, status: 'loaned'),
    ];
    await pumpEdit(tester, Book(id: 'b1', title: 'La Peste', owned: true));

    expect(tester.widget<Switch>(ownershipSwitch()).onChanged, isNull);
    expect(find.text(_blockedKey), findsOneWidget);
    // A screen reader hears the title once, then why it is locked, on a
    // switch announced as dimmed.
    final tile = tester.getSemantics(find.text(_blockedKey));
    expect(tile.label, 'own_this_book\n$_blockedKey');
    expect(tile, containsSemantics(hasEnabledState: true, isEnabled: false));

    // Neither the switch nor the tile around it lets go of the book.
    await tester.tap(ownershipSwitch(), warnIfMissed: false);
    await tester.tap(find.text(_blockedKey));
    await tester.pumpAndSettle();
    expect(find.byIcon(_availabilityIcon), findsOneWidget);

    await save(tester);
    expect(bookRepo.lastUpdate!['owned'], isTrue);
    expect(copyRepo.deletedCopyIds, isEmpty);
    semantics.dispose();
  });

  testWidgets('a switch turned off before a lent copy loads is put back', (
    tester,
  ) async {
    final slow = _SlowCopyRepository();
    copyRepo = slow;
    await pumpEdit(tester, Book(id: 'b1', title: 'La Peste', owned: true));

    await tester.tap(ownershipSwitch());
    await tester.pumpAndSettle();
    slow.copiesLoaded.complete([
      Copy(id: 'c1', bookId: 'b1', libraryId: 1, status: 'loaned'),
    ]);
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(ownershipSwitch()).value, isTrue);
    await save(tester);
    expect(bookRepo.lastUpdate!['owned'], isTrue);
  });

  testWidgets('picking "available" on a lent copy does not unlock the switch', (
    tester,
  ) async {
    copyRepo.mockCopies = [
      Copy(id: 'c1', bookId: 'b1', libraryId: 1, status: 'loaned'),
    ];
    await pumpEdit(tester, Book(id: 'b1', title: 'La Peste', owned: true));

    await tester.tap(find.text('availability_available'));
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(ownershipSwitch()).onChanged, isNull);
  });

  testWidgets('a borrowed book keeps the switch locked and no availability', (
    tester,
  ) async {
    copyRepo.mockCopies = [
      Copy(id: 'c1', bookId: 'b1', libraryId: 1, status: 'borrowed'),
    ];
    await pumpEdit(tester, Book(id: 'b1', title: 'La Peste', owned: false));

    expect(find.byIcon(_availabilityIcon), findsNothing);
    expect(tester.widget<Switch>(ownershipSwitch()).onChanged, isNull);
    expect(find.text(_blockedKey), findsOneWidget);

    await tester.tap(find.text(_blockedKey));
    await tester.pumpAndSettle();
    await save(tester);
    expect(bookRepo.lastUpdate!['owned'], isFalse);
    // Saving the book (to fix a typo, say) must not take the lender's copy
    // with it: it is not ours, and the loan points at it.
    expect(copyRepo.deletedCopyIds, isEmpty);
  });
}
