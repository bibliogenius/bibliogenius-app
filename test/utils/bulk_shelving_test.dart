import 'package:bibliogenius/data/repositories/collection_repository.dart';
import 'package:bibliogenius/data/repositories/tag_repository.dart';
import 'package:bibliogenius/models/tag.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/utils/bulk_shelving.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mock_repositories.dart';

// The bulk filing flow: pick shelves and/or collections for a selection of
// books, optionally take the books out of where they were selected, and send
// it all as ONE repository call.
void main() {
  late MockCollectionRepository collections;
  late BookRefreshNotifier refreshNotifier;
  late MockTagRepository tags;
  bool? outcome;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    collections = MockCollectionRepository();
    refreshNotifier = BookRefreshNotifier();
    tags = MockTagRepository()
      ..mockTags = [
        Tag(id: 'hist', name: 'Histoire', count: 3),
        // No `path`: the core sends a flat list, the selection and the
        // recent shelves hold bare names.
        Tag(
          id: 'rev',
          name: 'Révolution française',
          parentId: 'hist',
          count: 0,
        ),
        Tag(id: 'socio', name: 'Sociologie', count: 1),
      ];
    outcome = null;
    TranslationService.setPoTranslationsForTest({
      'en': {
        'bulk_assign_done_plural': '{count} books filed',
        'bulk_assign_nothing_changed': 'Already there',
        'bulk_assign_remove_from': 'Remove from {name}',
        'bulk_assign_confirm': 'Add',
        'bulk_assign_confirm_move': 'Move',
        'add_shelf_named': 'Add the shelf {name}',
        'recent_shelves': 'Recent',
        'sub_shelves_of': 'Sub-shelves of “{name}”',
        'done': 'Done',
        'error_save_failed': 'Save failed',
      },
    });
  });

  tearDown(() => TranslationService.setPoTranslationsForTest({}));

  Future<void> openFlow(
    WidgetTester tester, {
    BulkShelvingSource? source,
    List<String> bookIds = const ['a', 'b'],
  }) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<CollectionRepository>.value(value: collections),
          Provider<TagRepository>.value(value: tags),
          ChangeNotifierProvider<BookRefreshNotifier>.value(
            value: refreshNotifier,
          ),
          // TranslationService reads the locale from it.
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  outcome = await showBulkShelvingFlow(
                    context,
                    bookIds: bookIds,
                    source: source,
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  /// Types a collection name and adds it: the mock has no collection, so
  /// the selector creates one (id '1').
  Future<void> pickNewCollection(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField), 'Polars');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
  }

  final confirm = find.byKey(const Key('bulkAssignConfirmButton'));

  Finder recentChip(String name) => find.byKey(ValueKey('recentShelf:$name'));
  Finder subShelfChip(String name) => find.byKey(ValueKey('subShelf:$name'));

  Future<List<String>> recentNames() async =>
      (await SharedPreferences.getInstance()).getStringList(
        'recent_shelf_names',
      ) ??
      const [];

  /// Picks [name] in the full shelf picker, the long way.
  Future<void> pickShelfInPicker(WidgetTester tester, String name) async {
    await tester.tap(find.byKey(const Key('addShelfChip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('shelfRow:$name')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
  }

  const fromHistory = BulkShelvingSource.shelf(
    label: 'Histoire',
    shelfPaths: ['Histoire'],
    shelfId: 'hist',
  );

  testWidgets('nothing can be confirmed before a destination is picked', (
    tester,
  ) async {
    await openFlow(tester);

    expect(tester.widget<ButtonStyleButton>(confirm).onPressed, isNull);
    expect(collections.lastAssignment, isNull);
  });

  testWidgets('adding is the default: the source is left untouched', (
    tester,
  ) async {
    await openFlow(
      tester,
      source: const BulkShelvingSource.collection(
        label: 'Source',
        collectionId: 'src',
      ),
    );
    await pickNewCollection(tester);
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(collections.lastAssignment, {
      'bookIds': ['a', 'b'],
      'addShelves': <String>[],
      'addCollectionIds': ['1'],
      'removeShelves': <String>[],
      'removeCollectionIds': <String>[],
    });
    expect(outcome, isTrue);
    expect(refreshNotifier.refreshCount, 1);
    expect(find.text('2 books filed'), findsOneWidget);
  });

  testWidgets('ticking the option moves the books out of the source', (
    tester,
  ) async {
    await openFlow(
      tester,
      source: const BulkShelvingSource.shelf(
        label: 'Roman',
        shelfPaths: ['Genre > Roman', 'Roman'],
      ),
    );
    await pickNewCollection(tester);
    await tester.tap(find.text('Remove from Roman'));
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(collections.lastAssignment?['removeShelves'], [
      'Genre > Roman',
      'Roman',
    ]);
    expect(collections.lastAssignment?['removeCollectionIds'], isEmpty);
  });

  testWidgets('books that were already there are reported as such', (
    tester,
  ) async {
    collections.mockAssignedCount = 0;
    await openFlow(tester);
    await pickNewCollection(tester);
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(find.text('Already there'), findsOneWidget);
  });

  testWidgets('a failed call says so and reports nothing filed', (
    tester,
  ) async {
    collections.assignError = Exception('boom');
    await openFlow(tester);
    await pickNewCollection(tester);
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(outcome, isFalse);
    expect(refreshNotifier.refreshCount, 0);
    expect(find.text('Save failed'), findsOneWidget);
  });

  testWidgets('cancelling sends nothing', (tester) async {
    await openFlow(tester);
    await pickNewCollection(tester);
    await tester.tap(find.text('cancel'));
    await tester.pumpAndSettle();

    expect(outcome, isFalse);
    expect(collections.lastAssignment, isNull);
  });

  group('recent shelves', () {
    testWidgets('a filed selection offers its shelf as recent next time', (
      tester,
    ) async {
      await openFlow(tester);
      await pickShelfInPicker(tester, 'Sociologie');
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(await recentNames(), ['Sociologie']);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(recentChip('Sociologie'), findsOneWidget);
      // One tap, then confirm.
      await tester.tap(recentChip('Sociologie'));
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(collections.lastAssignment?['addShelves'], ['Sociologie']);
    });

    testWidgets('cancelling records nothing', (tester) async {
      await openFlow(tester);
      await pickShelfInPicker(tester, 'Sociologie');
      await tester.tap(find.text('cancel'));
      await tester.pumpAndSettle();

      expect(await recentNames(), isEmpty);
    });

    testWidgets('a failed call records nothing', (tester) async {
      collections.assignError = Exception('boom');
      await openFlow(tester);
      await pickShelfInPicker(tester, 'Sociologie');
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(await recentNames(), isEmpty);
    });
  });

  group('sub-shelves of the shelf the selection comes from', () {
    testWidgets('are offered above the recent ones, one tap each', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'recent_shelf_names': ['Sociologie'],
      });
      final handle = tester.ensureSemantics();
      await openFlow(tester, source: fromHistory);

      final title = find.text('Sub-shelves of “Histoire”');
      expect(title, findsOneWidget);
      expect(
        tester.getTopLeft(title).dy,
        lessThan(tester.getTopLeft(find.text('Recent')).dy),
      );
      expect(tester.getSemantics(title), containsSemantics(isHeader: true));
      expect(
        tester.getSemantics(subShelfChip('Révolution française')),
        containsSemantics(
          isButton: true,
          label: 'Add the shelf Révolution française',
        ),
      );

      await tester.tap(subShelfChip('Révolution française'));
      await tester.pumpAndSettle();
      // Picked, so no longer offered.
      expect(title, findsNothing);
      await tester.tap(find.text('Remove from Histoire'));
      await tester.pumpAndSettle();
      expect(find.text('Move'), findsOneWidget);
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(collections.lastAssignment?['addShelves'], [
        'Révolution française',
      ]);
      expect(collections.lastAssignment?['removeShelves'], ['Histoire']);
      handle.dispose();
    });

    testWidgets('a recent sub-shelf shows in one row only', (tester) async {
      SharedPreferences.setMockInitialValues({
        'recent_shelf_names': ['Révolution française'],
      });
      await openFlow(tester, source: fromHistory);

      expect(subShelfChip('Révolution française'), findsOneWidget);
      expect(recentChip('Révolution française'), findsNothing);
      expect(find.text('Recent'), findsNothing);
    });

    testWidgets('the shelf the books are on is not offered as recent', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'recent_shelf_names': ['Histoire', 'Sociologie'],
      });
      await openFlow(tester, source: fromHistory);

      expect(recentChip('Histoire'), findsNothing);
      expect(recentChip('Sociologie'), findsOneWidget);
    });

    testWidgets('a shelf without sub-shelves shows no row and no title', (
      tester,
    ) async {
      await openFlow(
        tester,
        source: const BulkShelvingSource.shelf(
          label: 'Sociologie',
          shelfPaths: ['Sociologie'],
          shelfId: 'socio',
        ),
      );

      expect(find.textContaining('Sub-shelves of'), findsNothing);
    });

    testWidgets('elsewhere, no sub-shelf row', (tester) async {
      await openFlow(
        tester,
        source: const BulkShelvingSource.collection(
          label: 'Source',
          collectionId: 'src',
        ),
      );

      expect(find.textContaining('Sub-shelves of'), findsNothing);
      expect(subShelfChip('Révolution française'), findsNothing);
    });
  });
}
