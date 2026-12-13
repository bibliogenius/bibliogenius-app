import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recommendation.dart';
import '../providers/recommendation_provider.dart';
import '../services/curated_affinity_service.dart';
import '../services/translation_service.dart';
import '../theme/app_design.dart';
import '../utils/recommendation_display.dart';
import 'compact_suggestion_card.dart';
import 'curated_import_dialog.dart';
import 'curated_list_suggestion_card.dart';
import 'external_suggestion_sheet.dart';
import 'recently_added_carousel.dart';

/// The slot at the top of the library screen (ADR-062 R3).
///
/// It holds the reading suggestions, and nothing else: the Activity segment
/// it once shared its height with was retired from the reader's own library
/// on 2026-12-13, because it repeated the books already listed below. With
/// no suggestion to offer, the slot renders nothing.
///
/// The slot owns no hide/collapse state of its own: it rides on the
/// carousel's, which is promoted from "the Activity strip" to "the whole
/// slot" (ADR-062 section 2), and the existing Settings toggle restores it.
class BooksTopSlot extends StatelessWidget {
  const BooksTopSlot({super.key});

  @override
  Widget build(BuildContext context) {
    final recommendations = context.watch<RecommendationProvider>();

    final suggestions = recommendations.hasVisibleSuggestions
        ? recommendations.blendedDigest(
            maxDisplayed: RecommendationProvider.slotMaxDisplayed,
            maxExternal: RecommendationProvider.slotMaxExternal,
          )
        : const <Recommendation>[];
    if (suggestions.isEmpty) return const SizedBox.shrink();

    // Curated list cards (ADR-066) JOIN an existing discovery segment and
    // can never create one: the segment's existence rule is ADR-062's and
    // stays exactly as written (profile floor, then two visible book
    // suggestions). A strip made only of list cards would also be a
    // different feature from the one the header announces.
    final curatedLists = recommendations.curatedAffinitiesFor(
      cap: RecommendationProvider.slotMaxCuratedLists,
    );

    // The count describes what the strip DRAWS, not what the provider holds.
    // Counting every visible suggestion instead used a different base from
    // the strip, which applies both a total cap and a tighter cap on
    // external cards: the two could never agree, and the header announced
    // more covers than the reader could find. So a list card counts too.
    final suggestionCount = suggestions.length + curatedLists.length;
    final title = TranslationService.translate(
      context,
      'books_slot_segment_discover',
      params: {'count': suggestionCount.toString()},
    );

    // The carousel's own book selection is never drawn here, since the body
    // is overridden, so it is given no books.
    return RecentlyAddedCarousel(
      books: const [],
      scope: RecentlyAddedCarouselScope.ownLib,
      headerTitle: Semantics(
        header: true,
        child: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      bodyOverride: _DiscoveryStrip(
        suggestions: suggestions,
        curatedLists: curatedLists,
      ),
      collapsedSummary: title,
    );
  }
}

/// The discovery segment: a horizontal strip of compact cards plus the
/// link to the full list.
class _DiscoveryStrip extends StatelessWidget {
  const _DiscoveryStrip({
    required this.suggestions,
    this.curatedLists = const [],
  });

  final List<Recommendation> suggestions;

  /// Curated list cards (ADR-066), placed AFTER the books: the strip
  /// answers "what should I read next", and a whole selection is the
  /// broader offer, so it comes once the individual books have had their
  /// slots.
  final List<CuratedAffinity> curatedLists;

  @override
  Widget build(BuildContext context) {
    // The way to the full list rides at the END of the strip rather than on
    // a line of its own beneath it: same height budget, and it is found by
    // the same scroll that reads the cards.
    final itemCount = suggestions.length + curatedLists.length + 1;

    return SizedBox(
      height: CompactSuggestionCard.stripHeight(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(width: AppDesign.spacingSm),
        itemBuilder: (context, index) {
          if (index < suggestions.length) {
            final suggestion = suggestions[index];
            return CompactSuggestionCard(
              suggestion: suggestion,
              onTap: suggestion.isExternal
                  ? () => ExternalSuggestionSheet.show(context, suggestion)
                  : null,
            );
          }
          final curatedIndex = index - suggestions.length;
          if (curatedIndex < curatedLists.length) {
            final affinity = curatedLists[curatedIndex];
            return CuratedListSuggestionCard(
              affinity: affinity,
              // The EXISTING import flow, opened on the very list tapped:
              // never a dead end, and never a new flow.
              onTap: () => CuratedImportDialog.show(context, affinity.list),
              onDismiss: () =>
                  dismissCuratedListWithUndo(context, affinity.dismissalKey),
            );
          }
          return SeeAllSuggestionsCard(
            label: TranslationService.translate(
              context,
              'see_all_recommendations',
            ),
          );
        },
      ),
    );
  }
}
