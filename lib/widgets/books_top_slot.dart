import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/recommendation.dart';
import '../providers/recommendation_provider.dart';
import '../providers/theme_provider.dart';
import '../services/curated_affinity_service.dart';
import '../services/translation_service.dart';
import '../theme/app_design.dart';
import '../utils/recommendation_display.dart';
import 'compact_suggestion_card.dart';
import 'curated_import_dialog.dart';
import 'curated_list_suggestion_card.dart';
import 'external_suggestion_sheet.dart';
import 'recently_added_carousel.dart';

/// The shared slot at the top of the library screen (ADR-062 R3).
///
/// Activity and Suggestions answer opposite questions ("where was I?" and
/// "what next?"), so they share ONE height budget behind a lightweight
/// segmented header instead of stacking and pushing the book list below the
/// fold. Activity is the default and nothing ever auto-switches.
///
/// The slot owns no hide/collapse state of its own: it rides on the
/// carousel's, which is promoted from "the Activity strip" to "the whole
/// slot" (ADR-062 section 2). Hiding hides both segments, and the existing
/// Settings toggle restores both.
class BooksTopSlot extends StatelessWidget {
  const BooksTopSlot({super.key, required this.books});

  final List<Book> books;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final recommendations = context.watch<RecommendationProvider>();

    // Activity turned off in Settings reads exactly like an empty Activity
    // segment, a case the slot already handles (ADR-062 section 2, amended
    // 2026-12-01): discovery stands alone, or the slot renders nothing.
    final activityOff = theme.booksSlotActivityHidden;
    final hasActivity =
        !activityOff &&
        RecentlyAddedCarousel.activitySelection(books).isNotEmpty;
    final suggestions = recommendations.hasVisibleSuggestions
        ? recommendations.blendedDigest(
            maxDisplayed: RecommendationProvider.slotMaxDisplayed,
            maxExternal: RecommendationProvider.slotMaxExternal,
          )
        : const <Recommendation>[];
    final hasDiscovery = suggestions.isNotEmpty;

    // Curated list cards (ADR-066) JOIN an existing discovery segment and
    // can never create one: the segment's existence rule is ADR-062's and
    // stays exactly as written (profile floor, then two visible book
    // suggestions). A strip made only of list cards would also be a
    // different feature from the one the tab announces.
    final curatedLists = hasDiscovery
        ? recommendations.curatedAffinitiesFor(
            cap: RecommendationProvider.slotMaxCuratedLists,
          )
        : const <CuratedAffinity>[];

    // No discovery to offer: the Activity carousel renders exactly as it
    // always has, header and all. This is the common case and the strongest
    // guarantee that the slot did not regress it.
    if (!hasDiscovery) {
      if (activityOff) return const SizedBox.shrink();
      return RecentlyAddedCarousel(
        books: books,
        scope: RecentlyAddedCarouselScope.ownLib,
      );
    }

    // A segmented control with one dead half is noise: when Activity has
    // nothing, the discovery segment stands alone under a plain header.
    final showsDiscovery = hasActivity ? theme.booksSlotShowsDiscovery : true;
    // The count describes what the strip DRAWS, not what the provider holds.
    // Counting every visible suggestion instead used a different base from
    // the strip, which applies both a total cap and a tighter cap on
    // external cards: the two could never agree, and the header announced
    // more covers than the reader could find. The Activity segment has
    // always taken its count from the very selection it renders; this is
    // the same rule, so a list card counts too.
    final suggestionCount = suggestions.length + curatedLists.length;

    return RecentlyAddedCarousel(
      books: books,
      scope: RecentlyAddedCarouselScope.ownLib,
      headerTitle: _SlotHeader(
        showsDiscovery: showsDiscovery,
        hasActivity: hasActivity,
        activityCount: RecentlyAddedCarousel.activitySelection(books).length,
        suggestionCount: suggestionCount,
        onSelect: theme.setBooksSlotShowsDiscovery,
      ),
      bodyOverride: showsDiscovery
          ? _DiscoveryStrip(
              suggestions: suggestions,
              curatedLists: curatedLists,
            )
          : null,
      collapsedSummary: showsDiscovery
          ? TranslationService.translate(
              context,
              'books_slot_segment_discover',
              params: {'count': suggestionCount.toString()},
            )
          : null,
    );
  }
}

/// The segmented header: two plain text tabs, the selected one carrying an
/// accent underline.
///
/// It shipped first as a Material [SegmentedButton], chosen for its free
/// selected-state semantics, and the first real render showed the trade was
/// wrong: the boxed control outweighed the covers it labels, and its pill
/// outline competed with the cards. The app already has a tab vocabulary
/// for exactly this (the library header switches Books / Shelves /
/// Collections with an underline), so the header now speaks it, at the same
/// text size as the plain Activity title it replaces. That keeps the slot's
/// header height identical whether or not a discovery segment exists.
///
/// The cost of dropping the Material control is that the selected state has
/// to be announced by hand (ADR-062 section 8 named this as the fallback).
/// Widget tests pin it: an accessibility regression here would be
/// invisible, since the tabs would still look correct.
class _SlotHeader extends StatelessWidget {
  const _SlotHeader({
    required this.showsDiscovery,
    required this.hasActivity,
    required this.activityCount,
    required this.suggestionCount,
    required this.onSelect,
  });

  final bool showsDiscovery;
  final bool hasActivity;
  final int activityCount;
  final int suggestionCount;
  final void Function(bool showsDiscovery) onSelect;

  @override
  Widget build(BuildContext context) {
    // Only one segment has content: a plain header, no control to operate.
    // It owns the whole row, so it is the one place the count still fits.
    if (!hasActivity) {
      return Semantics(
        header: true,
        child: Text(
          TranslationService.translate(
            context,
            'books_slot_segment_discover',
            params: {'count': suggestionCount.toString()},
          ),
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      );
    }

    final activityLabel = TranslationService.translate(
      context,
      'books_slot_segment_activity',
      params: {'count': activityCount.toString()},
    );
    // Countless, unlike the Activity tab: two tabs and the collapse control
    // share one phone-width row, and a count on each ellipsized the longer
    // label down to its own separator ("A decouvrir ..."), which reads as a
    // rendering fault rather than as a number. Activity keeps its count
    // because it is the shorter label and it is the default segment, so it
    // is the count a reader sees without acting.
    final discoverLabel = TranslationService.translate(
      context,
      'books_slot_tab_discover',
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // The icons are an enhancement, and the first thing to go when the
        // row runs out of room: below this the two labels plus their counts
        // already fill a narrow phone header beside the collapse chevron.
        final showIcons = constraints.maxWidth >= _iconsBreakpoint;
        return Row(
          children: [
            Flexible(
              child: _SlotTab(
                label: activityLabel,
                icon: Icons.auto_stories_rounded,
                showIcon: showIcons,
                selected: !showsDiscovery,
                onTap: () => onSelect(false),
              ),
            ),
            const SizedBox(width: AppDesign.spacingXs),
            Flexible(
              child: _SlotTab(
                label: discoverLabel,
                icon: Icons.auto_awesome,
                showIcon: showIcons,
                selected: showsDiscovery,
                onTap: () => onSelect(true),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Header width below which the tabs drop their icons.
  static const double _iconsBreakpoint = 260;
}

/// One tab of the slot header: a pill with an icon and a label.
///
/// BOTH tabs carry a pill. Giving one to the selected tab alone left the
/// other as bare text next to it, which reads as a caption beside a button
/// rather than as the second half of one control: the affordance was
/// visible only on the segment the reader was already on. The unselected
/// pill is the card's own surface under a hairline and the selected one
/// keeps its tonal blue, so the pair still frames nothing and still
/// competes with nothing below it.
///
/// State rests on four signals at once (fill, outline, weight, colour) plus
/// the icon, never on any one of them alone. The icons are the ones the app
/// already uses for these two notions, so the header reads the same whether
/// or not a discovery segment exists: the Activity-only header shows that
/// same open book.
class _SlotTab extends StatelessWidget {
  const _SlotTab({
    required this.label,
    required this.icon,
    required this.showIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool showIcon;
  final bool selected;
  final VoidCallback onTap;

  /// Comfortably hittable without making the header taller than the plain
  /// title it replaces.
  static const double _minHeight = 38;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final foreground = selected
        ? colorScheme.onSurface
        : colorScheme.onSurfaceVariant;
    // The tonal blue the tab has always carried: light enough that the pill
    // stays quieter than the covers it labels, which is the trade the
    // segmented control was dropped for in the first place.
    final selectedFill = colorScheme.primary.withValues(alpha: 0.12);

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? selectedFill : colorScheme.surface,
        shape: StadiumBorder(
          // The unselected pill is told from the card behind it by a
          // hairline, the card's own. The selected one needs no edge over
          // its tint, but it keeps a side of the same colour so the two
          // pills measure the same and the row does not shift on a tap.
          side: BorderSide(
            color: selected
                ? selectedFill
                : colorScheme.outline.withValues(alpha: 0.5),
          ),
        ),
        child: InkWell(
          onTap: selected ? null : onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showIcon) ...[
                    Icon(
                      icon,
                      size: 16,
                      color: selected ? colorScheme.primary : foreground,
                    ),
                    const SizedBox(width: 6),
                  ],
                  // Flexible with an ellipsis rather than a fixed width: a
                  // long translation or a four-digit count must shorten the
                  // label, never overflow the header row.
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The discovery segment: a horizontal strip of compact cards plus the
/// link to the full list. Same height budget as the Activity strip so
/// switching segments never moves the book list below.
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
