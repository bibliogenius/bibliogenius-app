import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/data/repositories/recommendation_repository.dart';
import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/models/discovery.dart';
import 'package:bibliogenius/models/recommendation.dart';
import 'package:bibliogenius/providers/book_refresh_notifier.dart';
import 'package:bibliogenius/providers/recommendation_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/widgets/books_top_slot.dart';
import 'package:bibliogenius/widgets/compact_suggestion_card.dart';
import 'package:bibliogenius/widgets/recently_added_carousel.dart';

/// ADR-062 R3: the slot at the top of /books. Since the Activity segment
/// left the reader's own library (2026-12-13), it shows reading suggestions
/// alone, or nothing, and it still rides on the carousel's hide/collapse
/// state rather than growing a second one.
class _FakeRepository implements RecommendationRepository {
  _FakeRepository(this.personal);

  final PersonalRecommendations? personal;

  @override
  Future<List<Recommendation>> getBookRecommendations(
    String bookId, {
    int? limit,
  }) async => const [];

  @override
  Future<PersonalRecommendations?> getPersonalRecommendations({
    int? limit,
  }) async => personal;

  @override
  Future<DiscoveryLookupInputs?> getDiscoveryLookupInputs() async => null;
}

Recommendation _suggestion(String id, String title) {
  return Recommendation(
    book: Book(id: id, title: title, author: 'An Author'),
    score: 1,
    reasons: const [
      RecommendationReason(type: 'same_author', value: 'An Author'),
    ],
  );
}

PersonalRecommendations _payload(List<Recommendation> recs) {
  return PersonalRecommendations(
    recommendations: recs,
    topSubjects: const [],
    favoriteAuthors: const [],
    scoredBooksCount: 12,
  );
}

void main() {
  late ThemeProvider theme;
  late RecommendationProvider recommendations;

  final twoSuggestions = [
    _suggestion('s1', 'Suggested One'),
    _suggestion('s2', 'Suggested Two'),
  ];

  Future<void> pumpSlot(
    WidgetTester tester, {
    List<Recommendation> suggestions = const [],
  }) async {
    recommendations = RecommendationProvider(
      _FakeRepository(suggestions.isEmpty ? null : _payload(suggestions)),
      BookRefreshNotifier(),
    );
    await recommendations.loadPersonal();

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider<ThemeProvider>.value(value: theme),
            ChangeNotifierProvider<RecommendationProvider>.value(
              value: recommendations,
            ),
          ],
          child: const Scaffold(body: BooksTopSlot()),
        ),
      ),
    );
    await tester.pump();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    theme = ThemeProvider();
    TranslationService.setPoTranslationsForTest({
      'en': {
        'books_slot_segment_discover': 'To discover · {count}',
        'recently_added_title': 'Recent activity',
        'carousel_collapse_tooltip': 'Collapse',
        'carousel_hide_long_press_tooltip': 'Long press to hide',
        'see_all_recommendations': 'See all',
        'reason_same_author': 'Same author: {value}',
        'recommendation_not_interested': 'Not interested',
      },
    });
  });

  testWidgets('suggestions show under a plain header, without Activity', (
    tester,
  ) async {
    await pumpSlot(tester, suggestions: twoSuggestions);

    expect(find.byType(CompactSuggestionCard), findsWidgets);
    expect(find.text('Suggested One'), findsOneWidget);
    expect(find.text('To discover · 2'), findsOneWidget);
    expect(find.textContaining('Activity'), findsNothing);
    expect(find.text('Recent activity'), findsNothing);
  });

  testWidgets('the plain header is announced as a heading', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpSlot(tester, suggestions: twoSuggestions);

    expect(
      tester.getSemantics(find.text('To discover · 2')),
      matchesSemantics(label: 'To discover · 2', isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('no slot without suggestions', (tester) async {
    // The reader's own books, the Activity strip's content, are already
    // listed below the slot: without suggestions there is nothing to add.
    await pumpSlot(tester);

    expect(find.byType(RecentlyAddedCarousel), findsNothing);
    expect(find.text('Recent activity'), findsNothing);
  });

  testWidgets('an install that had Activity visible no longer shows it', (
    tester,
  ) async {
    // The preference that kept Activity on for installs predating the
    // setting may linger on the device: it must change nothing.
    SharedPreferences.setMockInitialValues({
      'isSetupComplete': true,
      'books_slot_activity_hidden': false,
    });
    theme = ThemeProvider();
    await theme.loadSettings();

    await pumpSlot(tester);
    expect(find.byType(RecentlyAddedCarousel), findsNothing);

    await pumpSlot(tester, suggestions: twoSuggestions);
    expect(find.byType(CompactSuggestionCard), findsWidgets);
    expect(find.textContaining('Activity'), findsNothing);
  });

  testWidgets('no slot below the visible-suggestions floor', (tester) async {
    await pumpSlot(tester, suggestions: [_suggestion('s1', 'Suggested One')]);

    expect(find.byType(RecentlyAddedCarousel), findsNothing);
    expect(find.byType(CompactSuggestionCard), findsNothing);
  });

  testWidgets('collapsing the slot keeps the suggestions summary', (
    tester,
  ) async {
    await pumpSlot(tester, suggestions: twoSuggestions);

    theme.setCarouselCollapsedOwnLib(true);
    await tester.pumpAndSettle();

    expect(find.byType(CompactSuggestionCard), findsNothing);
    expect(find.text('To discover · 2'), findsOneWidget);

    theme.setCarouselCollapsedOwnLib(false);
    await tester.pumpAndSettle();

    expect(find.byType(CompactSuggestionCard), findsWidgets);
  });

  testWidgets('hiding the slot hides the suggestions', (tester) async {
    await theme.setCarouselHiddenOwnLib(true);

    await pumpSlot(tester, suggestions: twoSuggestions);

    expect(find.textContaining('To discover'), findsNothing);
    expect(find.byType(CompactSuggestionCard), findsNothing);
  });

  testWidgets('the slot reuses the carousel hide state, not a second one', (
    tester,
  ) async {
    await pumpSlot(tester, suggestions: twoSuggestions);
    expect(find.byType(CompactSuggestionCard), findsWidgets);

    await theme.setCarouselHiddenOwnLib(true);
    await tester.pumpAndSettle();

    expect(find.byType(CompactSuggestionCard), findsNothing);

    await theme.setCarouselHiddenOwnLib(false);
    await tester.pumpAndSettle();

    expect(find.byType(CompactSuggestionCard), findsWidgets);
  });

  testWidgets('the discovery count matches the covers actually drawn', (
    tester,
  ) async {
    // The header counted every visible suggestion while the strip applies a
    // total cap AND a tighter cap on external cards, so it announced more
    // covers than the reader could find. Regression cover for that.
    await pumpSlot(
      tester,
      suggestions: [
        for (var i = 0; i < 12; i++) _suggestion('s$i', 'Suggested $i'),
      ],
    );

    // Assert on the blend, not on the painted widgets: the strip is a lazy
    // horizontal ListView, so how many cards exist in the tree depends on
    // the viewport, which would make this test about Flutter rather than
    // about the count.
    final blend = recommendations.blendedDigest(
      maxDisplayed: RecommendationProvider.slotMaxDisplayed,
      maxExternal: RecommendationProvider.slotMaxExternal,
    );
    expect(
      blend.length,
      12,
      reason: 'the slot trims nothing the engine produced',
    );
    expect(find.text('To discover · ${blend.length}'), findsOneWidget);
  });
}
