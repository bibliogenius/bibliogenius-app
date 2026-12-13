import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SliverGridRegularTileLayout;
import '../models/book.dart';
import '../services/translation_service.dart';
import '../theme/app_design.dart';
import '../utils/book_status.dart';
import '../utils/books_count_label.dart';
import 'book_cover_card.dart';
import 'cover_grid_delegate.dart';
import 'dashboard_section.dart';
import 'selectable_book_tile.dart';
import 'status_icon_pill.dart';

/// Whether the "new" band differentiates anything: when every book is new
/// (fresh import, brand new library), tagging them all is pure noise.
///
/// Evaluate it on the FULL library, never on a filtered or searched subset:
/// a search that isolates one fresh book is an all-new list, and the band
/// must survive there.
bool newBadgeIsInformative(List<Book> books) => books.any((b) => !b.isNew);

/// Screens of tiles the covers grid builds ahead of each edge on [platform],
/// instead of Flutter's default 250 px (about a row and a half), so a cover
/// is already read and decoded when scrolling brings it in, instead of
/// showing up as its fallback tile with the image fading in over it.
///
/// On a desktop one screen was not enough: a fast mouse-wheel scroll outran
/// it and still showed fallback tiles, three no longer did, at the same
/// frame times while scrolling. At ~565 KB per cover decoded at the tile's
/// size (see CachedBookCover), a 1280x832 window then keeps about 220 tiles,
/// ~120 MB, alive. A phone keeps one screen, about 45 tiles, ~25 MB: its
/// memory is scarcer, and its fling was never seen to outrun one screen.
double coverGridPrefetchScreens(TargetPlatform platform) => switch (platform) {
  TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux => 3,
  TargetPlatform.android || TargetPlatform.iOS || TargetPlatform.fuchsia => 1,
};

/// Whether the library shows its overview, one row per state, rather than
/// the covers grid of every book: only when the reader chose it and is
/// browsing the whole library. Under a status filter, a search or a shelf
/// the rows would hide results, selection mode acts on the whole list
/// ("select all"), and inventory statuses replace the reading ones the rows
/// are built on.
bool shouldShowOverview({
  required bool chosen,
  required bool inventoryStatuses,
  required bool selecting,
  required bool statusFiltered,
  required bool searching,
  required bool shelfFiltered,
}) =>
    chosen &&
    !inventoryStatuses &&
    !selecting &&
    !statusFiltered &&
    !searching &&
    !shelfFiltered;

/// The status drawn in the header of an overview row: the reading status of
/// the same name, the loan ones, and "no status" for the books without one.
BookStatus? overviewSectionStatus(BuildContext context, String section) =>
    switch (section) {
      'lent' => lentStatus,
      'borrowed' => borrowedStatus,
      'uncategorized' => getStatusFromValue(context, noReadingStatus, false),
      _ => getStatusFromValue(context, section, false),
    };

/// The `.po` key titling an overview row.
String _overviewSectionTitleKey(String section) => section == 'uncategorized'
    ? 'status_uncategorized'
    : readingStatusLabelKey(section)!;

class BookCoverGrid extends StatelessWidget {
  final List<Book> books;
  final Function(Book) onBookTap;
  final void Function(Book book, String newStatus)? onStatusChanged;

  /// Already-translated wishlist availability labels, keyed by ISBN.
  /// Only the wishlist filter passes this; books without an entry render
  /// no badge.
  final Map<String, String>? availabilityLabels;

  /// Whether new books wear the band. Callers that display a FILTERED subset
  /// must pass [newBadgeIsInformative] of the full library; when null, the
  /// grid falls back to evaluating its own (assumed complete) list.
  final bool? showNewBadge;

  /// Favorite book ids (ADR-064), one set per screen from the
  /// FavoritesProvider cache. Null renders no ribbon (peer grids, tests).
  final Set<String>? favoriteIds;

  /// Ids of the selected books while the grid is in selection mode; null
  /// (the default) outside it. In selection mode a tap toggles the book
  /// through [onBookTap] instead of opening it.
  final Set<String>? selectedIds;

  /// Long press on a book outside selection mode (enters it). Null disables
  /// the gesture.
  final void Function(Book book)? onBookLongPress;

  /// Cover size step (see `ThemeProvider.homeCoverExtentSteps`); the
  /// column count comes from [coverGridColumns].
  final double coverSize;

  /// The rows of the library overview (see `overviewSections`), each keyed
  /// by its state. When set, the grid shows one row of covers per section
  /// instead of [books].
  final List<MapEntry<String, List<Book>>>? overviewSections;

  /// Link of an overview row that cannot show all its books, given the
  /// state to filter on. Null hides the links.
  final void Function(String status)? onSeeAllStatus;

  const BookCoverGrid({
    super.key,
    required this.books,
    required this.onBookTap,
    this.onStatusChanged,
    this.availabilityLabels,
    this.showNewBadge,
    this.favoriteIds,
    this.selectedIds,
    this.onBookLongPress,
    this.coverSize = 150,
    this.overviewSections,
    this.onSeeAllStatus,
  });

  @override
  Widget build(BuildContext context) {
    final sections = overviewSections;
    if (sections == null ? books.isEmpty : sections.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.library_books, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              TranslationService.translate(context, 'no_books_found'),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    final gridDelegate = CoverGridDelegate(
      coverSize: coverSize,
      childAspectRatio: coverGridAspectRatio,
      phone: coverGridIsPhone(context),
    );
    // Evaluated once on the whole list, never per section: a section made
    // only of fresh books must keep its bands.
    final newBadge = showNewBadge ?? newBadgeIsInformative(books);
    final cacheExtent =
        coverGridPrefetchScreens(defaultTargetPlatform) *
        MediaQuery.sizeOf(context).height;

    if (sections == null) {
      return GridView.builder(
        cacheExtent: cacheExtent,
        padding: const EdgeInsets.all(coverGridPadding),
        gridDelegate: gridDelegate,
        itemCount: books.length,
        itemBuilder: (context, index) => _buildTile(books[index], newBadge),
      );
    }

    return CustomScrollView(
      cacheExtent: cacheExtent,
      // Keeps pull-to-refresh working when the rows are short.
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        for (final (index, section) in sections.indexed)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              coverGridPadding,
              // The filter bar above pads itself: a full section gap on top
              // of it reads as a hole before the first row.
              index == 0 ? AppDesign.spacingXs : AppDesign.spacingLg,
              coverGridPadding,
              8,
            ),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                // The delegate's own column count, so the row ends exactly
                // where the grid would wrap.
                final columns =
                    (gridDelegate.getLayout(constraints)
                            as SliverGridRegularTileLayout)
                        .crossAxisCount;
                final shown = section.value.take(columns).toList();
                // A reading state is said by the header, its covers go
                // without the pill. A loan says nothing of the reading:
                // those covers keep it.
                final loan = section.key == 'lent' || section.key == 'borrowed';
                return SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        // A header reads with the row it opens.
                        padding: const EdgeInsets.only(
                          bottom: AppDesign.spacingXs,
                        ),
                        child: _buildSectionHeader(
                          context,
                          section.key,
                          section.value.length,
                          linked: shown.length < section.value.length,
                        ),
                      ),
                    ),
                    SliverGrid.builder(
                      gridDelegate: gridDelegate,
                      itemCount: shown.length,
                      itemBuilder: (context, index) => _buildTile(
                        shown[index],
                        newBadge,
                        showStatusPill: loan,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }

  /// "(pill) Reading", and on the right either the link to the whole list
  /// ("See the 13 books ->") when the row leaves books out, or the bare count
  /// in grey when it shows them all. The pill is the status one, so the
  /// colour code reads from the header to the menu. The link drops below the
  /// title when a large text size leaves no room beside it.
  Widget _buildSectionHeader(
    BuildContext context,
    String status,
    int count, {
    required bool linked,
  }) {
    final theme = Theme.of(context);
    final title = TranslationService.translate(
      context,
      _overviewSectionTitleKey(status),
    );
    final booksCount = booksCountLabel(context, count);
    final showLink = linked && onSeeAllStatus != null;
    final linkLabel = TranslationService.translate(
      context,
      'overview_see_all_books',
    ).replaceAll('{count}', '$count');
    // Every header stands as tall as the link's tap target, so covers sit as
    // far from a title with the bare count as from one with the link.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Wrap(
        key: ValueKey('statusSectionHeader:$status'),
        alignment: WrapAlignment.spaceBetween,
        runAlignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppDesign.spacingSm,
        runSpacing: AppDesign.spacingSm,
        children: [
          // A screen reader hears "Reading, 12 books", once: the grey count
          // beside it stays silent.
          Semantics(
            header: true,
            label: '$title, $booksCount',
            excludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusIconPill(
                  status: overviewSectionStatus(context, status),
                  label: title,
                ),
                const SizedBox(width: AppDesign.spacingSm),
                Flexible(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showLink)
            SeeAllLink(
              label: linkLabel,
              pill: false,
              // The visible label is short; a screen reader hears which
              // row it opens.
              semanticsLabel: '$linkLabel, $title',
              onTap: () => onSeeAllStatus!(status),
            )
          else
            ExcludeSemantics(
              child: Text(
                booksCount,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTile(
    Book book,
    bool newBadge, {
    bool showStatusPill = true,
  }) {
    return SelectableBookTile(
      selected: selectedIds?.contains(book.id),
      semanticLabel: [
        book.title,
        if (book.author != null) book.author!,
      ].join(', '),
      onToggle: () => onBookTap(book),
      onLongPress: onBookLongPress != null
          ? () => onBookLongPress!(book)
          : null,
      child: BookCoverCard(
        book: book,
        onTap: () => onBookTap(book),
        onStatusChanged: onStatusChanged != null
            ? (status) => onStatusChanged!(book, status)
            : null,
        // Map lookup with a null ISBN just returns null (no badge).
        availabilityLabel: availabilityLabels?[book.isbn],
        showNewBadge: newBadge,
        isFavorite: favoriteIds?.contains(book.id) ?? false,
        showStatusPill: showStatusPill,
      ),
    );
  }
}
