import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../widgets/wisher_filter_chips.dart';
import '../widgets/move_shelf_sheet.dart';
import '../widgets/shelf_actions.dart';
import '../widgets/shelf_fan_flight.dart';
import '../widgets/shelf_card.dart';
import '../widgets/shelf_place_header.dart';
import '../widgets/books_top_slot.dart';
import '../widgets/genie_app_bar.dart';
import '../widgets/suggestions_app_bar_action.dart';
import '../widgets/scaffold_with_nav.dart';
import '../widgets/configurable_action_card.dart';
import '../widgets/quick_actions_sheet.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'book_details_screen.dart';
import '../data/repositories/book_repository.dart';
import '../data/repositories/collection_repository.dart';
import '../data/repositories/tag_repository.dart';
import '../services/shelf_rows.dart';
import '../models/collection.dart';
import '../services/api_service.dart';
import '../services/ffi_service.dart';
import '../services/sync_service.dart';
import '../services/translation_service.dart';
import '../models/book.dart';
import '../models/book_sequence.dart';
import '../models/tag.dart';
import '../widgets/bookshelf_view.dart';
import '../widgets/collection_stack_widget.dart';
import '../widgets/premium_empty_state.dart';
import '../widgets/book_cover_grid.dart';
import '../widgets/premium_book_card.dart';
import '../widgets/selectable_book_tile.dart';
import '../widgets/wishlist_availability_badge.dart';
import '../utils/ownership_status_flow.dart';
import '../theme/app_design.dart';
import '../providers/theme_provider.dart';
import '../providers/book_refresh_notifier.dart';
import '../providers/favorites_provider.dart';
import '../providers/sort_preference_provider.dart';
import '../providers/ownership_preference_provider.dart';
import '../utils/book_filters.dart';
import '../utils/bulk_shelving.dart';
import '../utils/book_sort.dart';
import '../utils/book_status.dart';
import '../utils/library_source_name.dart';
import '../utils/shelf_spelling.dart';

enum ViewMode {
  coverGrid, // Netflix style
  spineShelf, // Original bookshelf
  list, // Simple list
  groupedCollections, // Books grouped by collection
}

/// The books of a library view that open a page, in the order [viewMode]
/// shows them. [books] is the filtered list. [overviewSections], when the
/// overview is on screen, wins over the view: its rows are what shows.
List<Book> bookPageOrder({
  required ViewMode viewMode,
  required List<Book> books,
  required List<CollectionGroup> collectionGroups,
  List<MapEntry<String, List<Book>>>? overviewSections,
}) {
  if (overviewSections != null) {
    // Every book of each row, the ones past its end too: the page carries on
    // where the row's link would. A book in two rows (read and lent) once.
    final seen = <Book>{};
    return [
      for (final section in overviewSections)
        for (final book in section.value)
          if (seen.add(book)) book,
    ];
  }
  switch (viewMode) {
    case ViewMode.groupedCollections:
      // A stack opens its collection, not a book.
      return [
        for (final group in collectionGroups)
          if (group.soleUncollectedBook case final book?) book,
      ];
    case ViewMode.coverGrid:
    case ViewMode.spineShelf:
    case ViewMode.list:
      return books;
  }
}

enum _SortAction {
  authorAsc,
  authorDesc,
  titleAsc,
  titleDesc,
  addedNewest,
  addedOldest,
  shelfOrder,
  manualReorder,
}

class BookListScreen extends StatefulWidget {
  final String? initialSearchQuery;
  final bool isTabView;
  final ValueNotifier<int>? refreshNotifier;
  final String? initialTagFilter;
  final bool showBackToShelves;

  /// Where the page of a shelf publishes its head, drawn by the library screen
  /// so that it scrolls with the books whichever way they are laid out.
  final ValueNotifier<ShelfPlace?>? placeNotifier;

  /// The waiting deletion and the Undos of the shelf pages, which outlive
  /// each of them.
  final ShelfActionsController? shelfActions;

  /// The shelves as last listed, to draw the head before the books arrive.
  final List<Tag>? initialTags;

  /// Told each listing of the shelves, for the next page to start from.
  final ValueChanged<List<Tag>>? onTagsLoaded;

  /// The fan on its way to the head of this page, if any.
  final ShelfFanFlight? fanFlight;

  /// Lists only the books on no shelf, under a "to shelve" header: where the
  /// shelves tab's card leads. Once shelving empties it, the list hands the
  /// grid back.
  final bool unshelvedOnly;

  /// Opens with selection mode armed, ready to file books in bulk.
  final bool startInSelection;

  /// When provided (tab mode inside LibraryScreen), this drives the search
  /// query from the sticky sliver header. The internal search UI (filter bar
  /// icon + inline search field) is hidden in this case.
  final ValueListenable<String>? externalSearchQuery;

  /// Closes that search, the field of the header with it, from the button of
  /// an empty result.
  final VoidCallback? onCloseHeaderSearch;

  const BookListScreen({
    super.key,
    this.initialSearchQuery,
    this.isTabView = false,
    this.refreshNotifier,
    this.initialTagFilter,
    this.showBackToShelves = false,
    this.placeNotifier,
    this.shelfActions,
    this.initialTags,
    this.onTagsLoaded,
    this.fanFlight,
    this.unshelvedOnly = false,
    this.startInSelection = false,
    this.externalSearchQuery,
    this.onCloseHeaderSearch,
  });

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen>
    with WidgetsBindingObserver {
  List<Book> _books = [];
  List<Book> _filteredBooks = [];
  /// One reader's wishes only, on the wishlist (see `WisherFilterChips`).
  String? _wisherFilter;

  // Global refresh notifier
  BookRefreshNotifier? _globalRefreshNotifier;

  /// Off while this page is out of sight: a page of the root navigator
  /// (Organize) covering the shell, or a tab not shown. See
  /// [_coveredByAnotherPage].
  ValueListenable<bool>? _tickerMode;

  // Global sort preference (persisted across sessions)
  SortPreferenceProvider? _sortPrefProvider;

  /// The remembered ownership axis (ADR-063). Held so every gesture that
  /// changes the axis writes through: a choice the reader made and the app
  /// forgot on the next launch is worse than one it never offered.
  OwnershipPreferenceProvider? _ownershipPrefProvider;

  // Theme provider — listened to so the library reacts when the user toggles
  // "group by collection" in Settings during the session.
  ThemeProvider? _themeProvider;
  bool? _prevGroupByCollections;
  bool? _prevCollectionsEnabled;

  // Filter state
  String? _selectedStatus;

  /// What "no status filter" shows: the overview, one row per state (the
  /// default), or every book with its sort and view ("All my books"). A
  /// status filter leaves it alone, so clearing the status comes back to it.
  bool _overviewChosen = true;

  /// The rows of the overview, worked out with the filtered list.
  List<MapEntry<String, List<Book>>> _overviewSections = const [];
  // Explicit ownership axis (ADR-063). Null = automatic: 'library' when
  // browsing without a status filter, 'all' under one (historical behavior).
  String? _selectedOwnership;
  String? _tagFilter;

  /// Books on the current shelf that the ownership scope is hiding, so the
  /// empty state can name the reason instead of showing a dead end.
  int _shelfHiddenByOwnership = 0;

  // Hierarchical shelf navigation state
  List<Tag> _allTags = []; // All tags for hierarchy traversal
  List<Tag> _shelfPath = []; // Breadcrumb path (list of ancestors)
  Tag? _currentShelf; // Currently selected shelf (null = root)

  bool _isLoading = true;
  ViewMode _viewMode = ViewMode.coverGrid; // Default to cover grid
  List<CollectionGroup> _collectionGroups = [];
  bool _isLoadingGroups = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  bool _isSearching = false;
  bool _isReordering = false;

  /// Ids picked in selection mode (bulk filing onto shelves and into
  /// collections); null outside it.
  Set<String>? _selectedIds;

  /// The view selection mode replaced with the covers grid, restored on
  /// exit. The grouped view in particular is not offered by the view menu,
  /// so a reader taken out of it could not go back on their own.
  ViewMode? _viewModeBeforeSelection;

  /// The layout the reorder mode replaced with the list, given back when the
  /// order is saved or the mode left.
  ViewMode? _viewModeBeforeReordering;
  String? _libraryName; // Store library name for title

  // Wishlist availability (wanting filter only): isbn -> provider names.
  // Loaded lazily from the shared Rust join the first time the wanting
  // filter is shown after a fetch; empty map = no badge anywhere.
  Map<String, List<String>> _wishlistAvailability = {};
  bool _wishlistAvailabilityLoaded = false;

  final GlobalKey _addKey = GlobalKey();
  final GlobalKey _searchKey = GlobalKey();
  final GlobalKey _viewKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _searchQuery = widget.initialSearchQuery ?? '';
    if (_searchQuery.isNotEmpty) {
      _isSearching = true;
    }

    // Initialize tag filter from widget parameter if provided
    final knownTags = widget.initialTags;
    if (knownTags != null) _allTags = knownTags;
    _schedulePlacePublish();
    widget.shelfActions?.addListener(_handleShelfActionsChanged);
    if (widget.initialTagFilter != null) {
      _tagFilter = widget.initialTagFilter;
    }

    // Listen to refresh trigger (local)
    widget.refreshNotifier?.addListener(_handleRefreshTrigger);

    // Listen to external search query (driven by LibraryScreen's sliver header)
    widget.externalSearchQuery?.addListener(_handleExternalSearchChange);
    if (widget.externalSearchQuery != null) {
      _searchQuery = widget.externalSearchQuery!.value;
    }

    // Listen to global refresh trigger (for cross-screen updates)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _globalRefreshNotifier = context.read<BookRefreshNotifier>();
      _globalRefreshNotifier?.addListener(_handleRefreshTrigger);

      // Re-sort the visible list whenever the user changes the sort preference.
      _sortPrefProvider = context.read<SortPreferenceProvider>();
      _sortPrefProvider?.addListener(_handleSortPrefChanged);

      // The ownership axis can change from outside this screen while it is
      // still mounted: the settings switch, or the possession sheet on the
      // book page above it choosing "show everything". Without this the list
      // came back still scoped to possession and the widened view looked
      // like it had not taken.
      _ownershipPrefProvider ??= context.read<OwnershipPreferenceProvider>();
      _ownershipPrefProvider?.addListener(_handleOwnershipPrefChanged);

      // Warm the favorite id set so the covers wear their ribbon (ADR-064).
      context.read<FavoritesProvider>().ensureLoaded();
    });

    _fetchBooks();

    // Trigger background sync and context-dependent initialization manually
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Provider.of<SyncService>(context, listen: false).syncAllPeers();
      _checkWizard();

      // Apply default view mode from settings (group by collection)
      final themeProvider = context.read<ThemeProvider>();
      _themeProvider = themeProvider;
      _prevGroupByCollections = themeProvider.groupByCollections;
      _prevCollectionsEnabled = themeProvider.collectionsEnabled;
      themeProvider.addListener(_handleThemePrefChanged);
      if (themeProvider.groupByCollections &&
          themeProvider.collectionsEnabled) {
        setState(() => _viewMode = ViewMode.groupedCollections);
      }

      // Initialize filters from query params (only if not already set by widget)
      final state = GoRouterState.of(context);
      if (widget.initialTagFilter == null &&
          state.uri.queryParameters.containsKey('tag')) {
        _tagFilter = state.uri.queryParameters['tag'];
      }
      if (state.uri.queryParameters.containsKey('status')) {
        _selectedStatus = state.uri.queryParameters['status'];
      }
      // Explicit ownership axis (ADR-063): /books?owned=library|not_owned|all
      final ownedParam = state.uri.queryParameters['owned'];
      _ownershipPrefProvider = context.read<OwnershipPreferenceProvider>();
      if (ownedParam != null && OwnershipScope.values.contains(ownedParam)) {
        _selectedOwnership = ownedParam;
      } else {
        // No axis in the link, so the remembered choice applies. A deep link
        // stays a one-off: it sets the axis for this view and is deliberately
        // NOT written back, or following a shared link would silently
        // redefine what the reader sees everywhere afterwards.
        _selectedOwnership ??= _ownershipPrefProvider?.scope;
      }
      if (_tagFilter != null ||
          _selectedStatus != null ||
          _selectedOwnership != null) {
        setState(() {
          _filterBooks();
        });
      }
      if (widget.startInSelection) _enterSelection();
    });
  }

  Future<void> _checkWizard() async {
    // Temporarily disabled - use main onboarding tour instead
    /*
    final hasSeen = await WizardService.hasSeenBooksWizard();
    if (!hasSeen && mounted) {
      WizardService.showBooksTutorial(
        context: context,
        addKey: _addKey,
        searchKey: _searchKey,
        viewKey: _viewKey,
        scanKey: _scanKey,
        externalSearchKey: _externalSearchKey,
      );
    }
    */
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Subscribes to this route coming back on top, which is when an emptied
    // "to shelve" list may leave (see _leaveToShelveListWhenEmpty).
    final onTop = ModalRoute.isCurrentOf(context) ?? false;
    if (onTop) _catchUpOnceOnTop();
    // A page of the root navigator coming down does not reach this route's
    // dependencies: its ticker mode does.
    final tickerMode = TickerMode.getNotifier(context);
    if (!identical(tickerMode, _tickerMode)) {
      _tickerMode?.removeListener(_onTickerModeChanged);
      _tickerMode = tickerMode..addListener(_onTickerModeChanged);
    }
    final state = GoRouterState.of(context);
    final newTag = state.uri.queryParameters['tag'];

    // If tag changed (including check for null which means cleared), update filter
    if (newTag != _tagFilter) {
      if (mounted) {
        setState(() {
          _tagFilter = newTag;
          _filterBooks();
        });
      }
    }

    // Only sync status from URL if URL explicitly contains the 'status' parameter.
    // This preserves local filter state when navigating without URL params.
    if (state.uri.queryParameters.containsKey('status')) {
      final newStatus = state.uri.queryParameters['status'];
      if (newStatus != _selectedStatus) {
        if (mounted) {
          setState(() {
            _selectedStatus = newStatus;
            _filterBooks();
          });
        }
      }
    }

    // Same URL-sync rule for the ownership axis (ADR-063): only when the
    // parameter is explicitly present, so local state survives plain /books.
    if (state.uri.queryParameters.containsKey('owned')) {
      final newOwned = state.uri.queryParameters['owned'];
      if (newOwned != null &&
          OwnershipScope.values.contains(newOwned) &&
          newOwned != _selectedOwnership) {
        if (mounted) {
          setState(() {
            _selectedOwnership = newOwned;
            _filterBooks();
          });
        }
      }
    }

    // URL-based search sync only when the sticky sliver header isn't driving
    // the query (otherwise LibraryScreen owns the state).
    if (widget.externalSearchQuery == null) {
      final searchQuery =
          state.uri.queryParameters['q'] ?? state.uri.queryParameters['search'];
      if (searchQuery != null &&
          searchQuery.isNotEmpty &&
          searchQuery != _searchQuery) {
        if (mounted) {
          setState(() {
            _searchQuery = searchQuery;
            _isSearching = true;
            _searchController.text = searchQuery;
            _filterBooks();
          });
        }
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh books when app comes back to foreground. Silently: a spinner
    // would tear the list out of the tree and drop the reader's position.
    if (state == AppLifecycleState.resumed) {
      _fetchBooks(silent: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.shelfActions?.removeListener(_handleShelfActionsChanged);
    widget.refreshNotifier?.removeListener(_handleRefreshTrigger);
    widget.externalSearchQuery?.removeListener(_handleExternalSearchChange);
    _globalRefreshNotifier?.removeListener(_handleRefreshTrigger);
    _sortPrefProvider?.removeListener(_handleSortPrefChanged);
    _ownershipPrefProvider?.removeListener(_handleOwnershipPrefChanged);
    _themeProvider?.removeListener(_handleThemePrefChanged);
    _tickerMode?.removeListener(_onTickerModeChanged);
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _handleSortPrefChanged() {
    if (!mounted) return;
    setState(_filterBooks);
  }

  void _handleOwnershipPrefChanged() {
    if (!mounted) return;
    final scope = _ownershipPrefProvider?.scope;
    if (scope == _selectedOwnership) return;
    setState(() {
      _selectedOwnership = scope;
      _filterBooks();
    });
  }

  /// Reacts to changes of the "group by collection" and "collections enabled"
  /// settings. Only fires a rebuild when one of these two values actually
  /// changes — this preserves the user's local view-mode overrides (they pick
  /// list/shelves from the library's toggle row and those choices survive
  /// unrelated ThemeProvider notifications).
  void _handleThemePrefChanged() {
    if (!mounted) return;
    final tp = _themeProvider;
    if (tp == null) return;
    final gbc = tp.groupByCollections;
    final ce = tp.collectionsEnabled;
    if (gbc == _prevGroupByCollections && ce == _prevCollectionsEnabled) {
      return;
    }
    _prevGroupByCollections = gbc;
    _prevCollectionsEnabled = ce;

    final shouldBeGrouped = ce && gbc;
    // While books are being dragged the list layout must stay: the new
    // setting applies to the layout given back when the mode ends.
    if (_isReordering) {
      final remembered = _viewModeBeforeReordering ?? _viewMode;
      if (shouldBeGrouped) {
        _viewModeBeforeReordering = ViewMode.groupedCollections;
      } else if (remembered == ViewMode.groupedCollections) {
        _viewModeBeforeReordering = ViewMode.coverGrid;
      }
      return;
    }
    if (shouldBeGrouped && _viewMode != ViewMode.groupedCollections) {
      setState(() => _viewMode = ViewMode.groupedCollections);
      _fetchCollectionGroups();
    } else if (!shouldBeGrouped && _viewMode == ViewMode.groupedCollections) {
      setState(() => _viewMode = ViewMode.coverGrid);
    }
  }

  void _handleExternalSearchChange() {
    if (!mounted) return;
    final newQuery = widget.externalSearchQuery?.value ?? '';
    if (newQuery == _searchQuery) return;
    setState(() {
      _searchQuery = newQuery;
      _filterBooks();
    });
  }

  void _handleRefreshTrigger() {
    // Silent: a visible spinner swaps the list out of the tree, which drops
    // the scroll offset the reader was at.
    _fetchBooks(silent: true);

    // Smart Refresh: Double-check after 1s to catch any WAL/Hybrid sync latency
    // This ensures books added via the Native+HTTP hybrid methods (which might have a split-second delay
    // in 'owned' status propagation) appear correctly without manual refresh.
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        debugPrint('🔄 Smart Refresh: Executing silent double-check...');
        _fetchBooks(silent: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isMobile = width <= 600;

    // On mobile, hide title (just show icon); on desktop, show full title
    dynamic titleWidget = _isSearching
        ? _buildSearchField() // Use custom search field with autocomplete
        : (isMobile
              ? null
              : TranslationService.translate(context, 'my_library_title'));

    if (widget.unshelvedOnly && !_isSearching) {
      titleWidget = TranslationService.translate(context, 'to_shelve_title');
    }

    if (_isReordering) {
      titleWidget = Text(
        TranslationService.translate(context, 'reordering_shelf') ??
            'Reordering Shelf...',
        style: const TextStyle(color: Colors.white, fontSize: 18),
      );
    }

    if (widget.isTabView) {
      // Just return the body content for tab view
      return Container(
        decoration: BoxDecoration(
          gradient: AppDesign.pageGradientForTheme(
            context.select<ThemeProvider, String>((p) => p.themeStyle),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // Custom header for tab view if needed, or reuse parts
              if (_isReordering)
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Theme.of(context).primaryColor,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          TranslationService.translate(
                                context,
                                'reordering_shelf',
                              ) ??
                              'Reordering Shelf...',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.sort_by_alpha,
                          color: Colors.white,
                        ),
                        tooltip: TranslationService.translate(
                          context,
                          'sort_by_author_az',
                        ),
                        onPressed: _autoSortByAuthor,
                      ),
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.white),
                        tooltip: TranslationService.translate(
                          context,
                          'save_shelf_order',
                        ),
                        onPressed: _saveOrder,
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        tooltip: TranslationService.translate(
                          context,
                          'cancel',
                        ),
                        onPressed: () {
                          setState(() {
                            _stopReordering();
                            _fetchBooks();
                          });
                        },
                      ),
                    ],
                  ),
                ),

              // Search Bar for Tab View (legacy path, only when the sticky
              // sliver header is not driving the search — i.e. no external
              // query notifier was provided by the parent).
              if (!_isReordering &&
                  _isSearching &&
                  widget.externalSearchQuery == null)
                Container(
                  padding: const EdgeInsets.only(top: 8, bottom: 8),
                  child: Row(children: [Expanded(child: _buildSearchField())]),
                ),

              if (widget.unshelvedOnly) _buildToShelveHeader(),
              if (_showsShelvedHere) _buildShelvedHere(),
              if (_showsWholeLibraryResults) _buildWholeLibraryResults(),
              if (!_placeIsEmpty &&
                  !_placeHasNoOwnBooks &&
                  (_isSelecting || !_showsShelvedHere))
                _isSelecting ? _buildSelectionBar() : _buildFilterBar(),
              if (_selectedStatus == 'wanting')
                WisherFilterChips(
                  names: wishersIn(_books.where((b) => b.isWished)),
                  selected: _wisherFilter,
                  onChanged: (name) => setState(() {
                    _wisherFilter = name;
                    _filterBooks();
                  }),
                ),
              if (!_isLoading && !_isPlacePage) BooksTopSlot(books: _books),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: _handleBodyScroll,
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.black54,
                            ),
                          ),
                        )
                      : _buildBody(),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GenieAppBar(
        title: titleWidget,
        // subtitle: _libraryName, // Handled by ThemeProvider
        leading: buildDrawerLeading(context),
        automaticallyImplyLeading: false,
        actions: [
          if (_isReordering) ...[
            IconButton(
              icon: const Icon(Icons.sort_by_alpha, color: Colors.white),
              tooltip: TranslationService.translate(
                context,
                'sort_by_author_az',
              ),
              onPressed: _autoSortByAuthor,
            ),
            IconButton(
              icon: const Icon(Icons.check, color: Colors.white),
              tooltip: TranslationService.translate(
                context,
                'save_shelf_order',
              ),
              onPressed: _saveOrder,
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              tooltip: TranslationService.translate(context, 'cancel'),
              onPressed: () {
                setState(() {
                  _stopReordering();
                  _fetchBooks(); // Reset to original order
                });
              },
            ),
          ] else ...[
            // Batch Scan Button (Only when Tag Filter is Active)
            if (_tagFilter != null && !_isSearching)
              IconButton(
                icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                tooltip: TranslationService.translate(
                  context,
                  'scan_into_shelf',
                ),
                onPressed: () async {
                  final shelfId = _currentShelf?.id ?? _tagFilter;
                  final shelfName = _currentShelf?.fullPath ?? _tagFilter;
                  await context.push(
                    '/scan',
                    extra: {
                      'shelfId': shelfId,
                      'shelfName': shelfName,
                      'batch': true,
                    },
                  );
                  _fetchBooks(); // Refresh after scan
                },
              ),
            // Reorder Button (Only when Tag Filter is Active)
            if (_tagFilter != null && !_isSearching)
              IconButton(
                icon: const Icon(Icons.swap_vert, color: Colors.white),
                tooltip: TranslationService.translate(context, 'reorder_shelf'),
                onPressed: _startReordering,
              ),

            IconButton(
              key: const Key('bookSearchButton'),
              icon: Icon(
                _isSearching ? Icons.close : Icons.search,
                color: Colors.white,
              ),
              tooltip: TranslationService.translate(
                context,
                _isSearching ? 'cancel' : 'search_books',
              ),
              onPressed: () {
                setState(() {
                  if (_isSearching) {
                    _isSearching = false;
                    _searchController.clear();
                    _filterBooks();
                  } else {
                    _isSearching = true;
                  }
                });
              },
            ),
          ], // End else

          if (!_isSearching && !_isReordering) ...[
            IconButton(
              key: _viewKey,
              icon: Icon(_getViewIcon(_viewMode), color: Colors.white),
              tooltip: TranslationService.translate(
                context,
                'action_change_view',
              ),
              onPressed: () {
                setState(() {
                  _viewMode = _getNextViewMode(_viewMode);
                });
              },
            ),
            // Last in the row so the frequently used search and view
            // buttons never move when it appears (ADR-062 R4).
            const SuggestionsAppBarAction(color: Colors.white),
          ],
        ],
        contextualQuickActions: [
          Builder(
            builder: (sheetContext) {
              final handlers = QuickActionsSheet.buildCommonHandlers(
                sheetContext,
                onDone: _fetchBooks,
              );
              final cards = <Widget>[];

              // Shelf-specific: scan into shelf, search into shelf
              if (_currentShelf != null) {
                final shelfId = _currentShelf!.id;
                final shelfName = _currentShelf!.fullPath;
                cards.add(
                  Expanded(
                    child: QuickActionCard(
                      icon: Icons.qr_code_scanner,
                      color: Colors.orange,
                      label:
                          '${TranslationService.translate(sheetContext, 'quick_scan_barcode')} → ${_currentShelf!.name}',
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        final router = GoRouter.of(context);
                        final isbn = await router.push<String>(
                          '/scan',
                          extra: {'shelfId': shelfId, 'shelfName': shelfName},
                        );
                        if (isbn != null && mounted) {
                          final result = await router.push(
                            '/books/add',
                            extra: {'isbn': isbn, 'shelfId': shelfId},
                          );
                          if (result != null && mounted) {
                            _fetchBooks();
                            if (result is String) {
                              router.push('/books/$result');
                            }
                          }
                        }
                      },
                    ),
                  ),
                );
                cards.add(const SizedBox(width: 12));
                cards.add(
                  Expanded(
                    child: QuickActionCard(
                      icon: Icons.travel_explore,
                      color: Colors.blue,
                      label:
                          '${TranslationService.translate(sheetContext, 'quick_search_online')} → ${_currentShelf!.name}',
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        final result = await context.push(
                          '/search/external',
                          extra: {'shelfId': _currentShelf!.id},
                        );
                        if (result == true) {
                          _fetchBooks();
                        }
                      },
                    ),
                  ),
                );
              }

              // General actions row
              final generalCards = <Widget>[
                Expanded(
                  child: ConfigurableActionCard(
                    slotKey: 'booklist_ctx_slot_1',
                    defaultActionId: 'manage_shelves',
                    allowedActionIds: const [
                      'manage_shelves',
                      'batch_scan',
                      'inventory',
                      'import_csv',
                    ],
                    handlers: handlers,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.filter_list,
                    color: Colors.blueGrey,
                    label: TranslationService.translate(
                      sheetContext,
                      'filter_books',
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _showTagFilterDialog();
                    },
                  ),
                ),
              ];

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (cards.isNotEmpty) ...[
                    Row(children: cards),
                    const SizedBox(height: 12),
                  ],
                  Row(children: generalCards),
                ],
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppDesign.pageGradientForTheme(
            context.select<ThemeProvider, String>((p) => p.themeStyle),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // _buildHeader(context), // Header removed, avatar now in AppBar
              _isSelecting ? _buildSelectionBar() : _buildFilterBar(),
              if (_selectedStatus == 'wanting')
                WisherFilterChips(
                  names: wishersIn(_books.where((b) => b.isWished)),
                  selected: _wisherFilter,
                  onChanged: (name) => setState(() {
                    _wisherFilter = name;
                    _filterBooks();
                  }),
                ),
              if (!_isLoading) BooksTopSlot(books: _books),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: _handleBodyScroll,
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.black54,
                            ),
                          ),
                        )
                      : _buildBody(),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _isZeroState
          ? null
          : FloatingActionButton(
              heroTag: 'add_book_fab',
              key: const Key('addBookButton'),
              onPressed: _addBook,
              child: const Icon(Icons.add),
            ),
    );
  }

  bool _showBorrowedConfig = true; // Store config value

  Future<void> _scanBook() async {
    final router = GoRouter.of(context);
    final isbn = await router.push<String>(
      '/scan',
      extra: {
        if (_currentShelf != null) 'shelfId': _currentShelf!.id,
        if (_currentShelf != null) 'shelfName': _currentShelf!.fullPath,
      },
    );
    if (isbn != null && mounted) {
      final result = await router.push(
        '/books/add',
        extra: {
          'isbn': isbn,
          if (_currentShelf != null) 'shelfId': _currentShelf!.id,
        },
      );
      if (result != null && mounted) {
        _fetchBooks();
        if (result is String) {
          router.push('/books/$result');
        }
      }
    }
  }

  Future<void> _addBook() async {
    final router = GoRouter.of(context);
    final result = await router.push(
      '/books/add',
      extra: {
        'shelfId': _openShelf?.name ?? _tagFilter,
        if (_isPlacePage) 'shelfName': _openShelf?.name ?? _tagFilter,
      },
    );
    if (result != null) {
      _handleRefreshTrigger(); // Use central refresh trigger
      if (result is String) {
        router.push('/books/$result');
      }
    }
  }

  Future<void> _fetchBooks({bool silent = false}) async {
    if (!silent) setState(() => _isLoading = true);
    final bookRepo = Provider.of<BookRepository>(context, listen: false);
    final apiService = Provider.of<ApiService>(context, listen: false);

    try {
      debugPrint(
        'Fetching books with status: $_selectedStatus, tag: $_tagFilter, search: $_searchQuery (silent: $silent)',
      );
      // Fetch all books initially, filtering will happen locally
      final books = await bookRepo.getBooks();

      final configRes = await apiService.getLibraryConfig();
      if (configRes.statusCode == 200) {
        _showBorrowedConfig = configRes.data['show_borrowed_books'] != false;
      }
      // Library name comes from ThemeProvider (set via SharedPreferences + FFI)
      final libraryName = Provider.of<ThemeProvider>(
        context,
        listen: false,
      ).libraryName;

      if (mounted) {
        // Also load tags for hierarchy navigation
        final tagRepo = Provider.of<TagRepository>(context, listen: false);
        final actions = widget.shelfActions;
        final listing = actions?.beginListing();
        final tags = await tagRepo.getTags();
        if (!mounted) return;
        // A listing started before a later one may still hold a shelf deleted
        // since: its tags are dropped, its books still end the loading.
        final stale = listing != null && listing != actions?.generation;
        if (!stale) widget.onTagsLoaded?.call(tags);

        setState(() {
          _books = books; // Store ALL books, filtering happens in _filterBooks
          if (!stale) {
            _allTags = tags; // Store tags for hierarchy traversal
            _placeListed = true;
            if (listing != null) actions?.listingLanded(listing);
          }
          _libraryName = libraryName;
          // Availability may have changed (new wish, fresh peer sync):
          // re-query it the next time the wanting filter renders.
          _wishlistAvailability = {};
          _wishlistAvailabilityLoaded = false;
          _filterBooks(); // Apply filters after fetching all books
          if (!silent) _isLoading = false;
        });
        _leaveToShelveListWhenEmpty();
        if (!stale) _followPlaceWhenGone(tags);
      }
    } catch (e) {
      if (mounted) {
        if (!silent) setState(() => _isLoading = false);
        debugPrint('Error loading books: $e');
      }
    }
  }

  /// The "to shelve" list exists to be emptied: once its last book is on a
  /// shelf, the reader goes back to the grid instead of an empty page.
  void _leaveToShelveListWhenEmpty() {
    if (!widget.unshelvedOnly || !mounted || _isLoading) return;
    // go() replaces the whole stack: from under a page pushed on top (the
    // book being shelved, the shelving sheet) it would pull the reader out
    // of it. _catchUpOnceOnTop calls back once this list is on top.
    if (_coveredByAnotherPage) return;
    if (_unshelvedLeft == 0) context.go('/shelves');
  }

  /// Whether a page is pushed above this one: a route of the shell above it
  /// (a book, a sheet), or a page of the root navigator above the whole
  /// shell (Organize), under which this route still reads as current.
  bool get _coveredByAnotherPage =>
      ModalRoute.isCurrentOf(context) == false ||
      !TickerMode.getNotifier(context).value;

  /// What this page held back while covered, done once it is on top again.
  void _catchUpOnceOnTop() {
    if (!widget.unshelvedOnly && !_isPlacePage) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isLoading) return;
      if (widget.unshelvedOnly) _leaveToShelveListWhenEmpty();
      if (_isPlacePage) _followPlaceWhenGone(_allTags);
    });
  }

  void _onTickerModeChanged() {
    if (_tickerMode?.value == true) _catchUpOnceOnTop();
  }

  /// Books still to shelve, as the card counts them: the default view, not
  /// what a status filter or a search shows. A filter that hides every book
  /// is not an empty list.
  int get _unshelvedLeft => _books
      .where(
        (b) =>
            isUnshelved(b) &&
            matchesDefaultView(b, showBorrowed: _showBorrowedConfig),
      )
      .length;

  /// Header of a list shown inside the shelves tab, which has no app bar of
  /// its own: the way back, where the reader is, and the list's actions.
  Widget _tabListHeader({
    required Key backKey,
    required Widget title,
    Widget? subtitle,
    List<Widget> actions = const [],
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(4, 4, actions.isEmpty ? 16 : 4, 4),
      child: Row(
        children: [
          IconButton(
            key: backKey,
            icon: Icon(Icons.adaptive.arrow_back),
            tooltip: TranslationService.translate(context, 'back'),
            onPressed: () => context.go('/shelves'),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: title),
                if (subtitle != null) subtitle,
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }

  TextStyle? get _tabHeaderTitleStyle => Theme.of(
    context,
  ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600);

  /// Header of the "to shelve" list: how many books are left.
  Widget _buildToShelveHeader() {
    final theme = Theme.of(context);
    final count = _unshelvedLeft;
    return _tabListHeader(
      backKey: const Key('toShelveBackButton'),
      title: Text(
        TranslationService.translate(context, 'to_shelve_title'),
        style: _tabHeaderTitleStyle,
      ),
      subtitle: _isLoading
          ? null
          : Text(
              TranslationService.translate(
                context,
                count == 1 ? 'to_shelve_count' : 'to_shelve_count_plural',
              ).replaceAll('%d', '$count'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
    );
  }

  /// The page of a shelf reached from the shelves tab: its head is drawn by
  /// the library screen, its grid holds only what is filed right here.
  bool get _isPlacePage =>
      widget.showBackToShelves && !widget.unshelvedOnly && _tagFilter != null;

  List<Tag> get _shownTags =>
      widget.shelfActions?.shown(_allTags) ?? _allTags;

  List<Tag> _subShelvesOf(Tag tag) =>
      Tag.getDirectChildren(tag.id, _shownTags);

  /// Neither sub-shelf nor book, not even hidden by the possession view: the
  /// page offers to fill the shelf, and nothing to sort or filter.
  bool get _placeIsEmpty {
    if (!_isPlacePage || _isLoading) return false;
    if (_books.isEmpty && _allTags.isEmpty) return false;
    final shelf = _openShelf;
    return shelf != null &&
        _filteredBooks.isEmpty &&
        _searchQuery.isEmpty &&
        _selectedStatus == null &&
        _shelfHiddenByOwnership == 0 &&
        _subShelvesOf(shelf).isEmpty;
  }

  void _handleShelfActionsChanged() {
    if (!mounted) return;
    setState(() {});
    _schedulePlacePublish();
  }

  bool _placePublishScheduled = false;

  /// Publishes after the frame: the head is drawn higher in the tree, and a
  /// filter can run while this one builds.
  void _schedulePlacePublish() {
    if (widget.placeNotifier == null || _placePublishScheduled) return;
    _placePublishScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _placePublishScheduled = false;
      if (mounted) _publishPlace();
    });
  }

  /// A listing has landed on this page: the shelf shown is known, not assumed.
  bool _placeListed = false;

  /// The row of the shelf on show and its parent's name, as last seen: all that
  /// is left to go on once a listing no longer holds it.
  String? _placeShelfId;
  String? _placeParentName;

  /// This page has no shelf any more: it was renamed or deleted in Organize or
  /// by a sync. The page follows the new name, or goes up.
  void _followPlaceWhenGone(List<Tag> tags) {
    // An empty listing proves nothing: the FFI answers one on any core error.
    if (!_isPlacePage || tags.isEmpty || _openShelf != null) return;
    // go() replaces the whole stack: from under a page pushed on top it would
    // close that page. _catchUpOnceOnTop calls back once on top.
    if (_coveredByAnotherPage) return;
    final renamed = tags.where((t) => t.id == _placeShelfId).firstOrNull;
    if (renamed != null) {
      context.go(_placeLocation(renamed.name));
      return;
    }
    // The core lists every name the books carry: books here mean a shelf.
    if (_filteredBooks.isNotEmpty) return;
    final parent = tags.where((t) => t.name == _placeParentName).firstOrNull;
    context.go(_placeLocation(parent?.name));
  }

  void _publishPlace() {
    final notifier = widget.placeNotifier;
    final requested = _tagFilter;
    if (notifier == null || requested == null || !_isPlacePage) return;
    // Not listed yet, or gone since the link was made: the page still says
    // where the reader is and has a way back.
    final shelf =
        _openShelf ?? Tag(id: 'legacy:route', name: requested, count: 0);
    final shown = _shownTags;
    final inView = shown.where((t) => t.id == shelf.id).firstOrNull ?? shelf;
    final listed = _openShelf != null;
    if (listed) {
      if (shelf.isPersisted) _placeShelfId = shelf.id;
      _placeParentName = _parentOf(inView)?.name;
    }
    final scope = resolveOwnershipScope(
      explicit: context.read<OwnershipPreferenceProvider>().scope,
      status: null,
    );
    notifier.value = ShelfPlace(
      requestedName: requested,
      shelf: inView,
      ancestors: Tag.ancestorsOf(inView, shown),
      subShelves: _subShelvesOf(inView),
      books: aggregatedCountForScope(inView, shown, scope),
      booksOf: (tag) => aggregatedCountForScope(tag, shown, scope),
      subShelvesOf: (tag) => Tag.getDirectChildren(tag.id, shown).length,
      hidden: _isReordering,
      // A search shows the whole library's books: cards to walk into the
      // shelf's own would read as part of its results.
      subShelvesHidden: _searchQuery.isNotEmpty,
      canAct: _placeListed && listed,
      tintSlot: ShelfCard.placeTintSlot(inView, shown: shown, all: _allTags),
      flight: widget.fanFlight,
      actions: ShelfPlaceActions(
        onBack: () => _openPlace(_parentOf(inView)),
        onOpen: _openPlace,
        onRename: () => _renamePlace(inView),
        onAddSubShelf: () => _addSubShelfToPlace(inView),
        onMove: () => _movePlace(inView),
        onDelete: () => _deletePlace(inView),
        onOrganize: _organizeFromPlace,
      ),
    );
  }

  Tag? _parentOf(Tag tag) {
    final ancestors = Tag.ancestorsOf(tag, _shownTags);
    return ancestors.isEmpty ? null : ancestors.last;
  }

  /// The page of [shelf], or the grid of first-level shelves when null.
  void _openPlace(Tag? shelf) => context.go(_placeLocation(shelf?.name));

  static String _placeLocation(String? name) => name == null
      ? '/shelves'
      : '/shelves?tag=${Uri.encodeQueryComponent(name)}';

  void _renamePlace(Tag shelf) {
    final actions = widget.shelfActions;
    final router = GoRouter.of(context);
    final refresh = context.read<BookRefreshNotifier>();
    showRenameShelfDialog(
      context,
      tag: shelf,
      allTags: _allTags,
      onRenamed: (name) {
        // The same address changes no page: nothing would use the landing.
        if (name == _tagFilter) return;
        // The next page starts from these: under the new name, it knows where
        // it stands before its own listing lands.
        widget.onTagsLoaded?.call([
          for (final t in _allTags) t.id == shelf.id ? t.renamed(name) : t,
        ]);
        actions?.willLand();
        router.go(_placeLocation(name));
      },
      // This page is gone by then, one under the new name stands in its place.
      onUndone: () {
        final open = router.routeInformationProvider.value.uri;
        final tag = open.queryParameters['tag'];
        if (open.path == '/shelves' && tag != null && tag != shelf.name) {
          actions?.willLand();
          router.go(_placeLocation(shelf.name));
        }
        refresh.refresh();
      },
      onUndoShown: (message) => actions?.keepUndo(message),
    );
  }

  void _addSubShelfToPlace(Tag shelf) => showNewShelfDialog(
    context,
    parent: shelf,
    shownTags: _shownTags,
    onCreated: () => _fetchBooks(silent: true),
  );

  Future<void> _movePlace(Tag shelf) async {
    final actions = widget.shelfActions;
    final moved = await showMoveShelfSheet(
      context,
      shelf: shelf,
      allTags: _shownTags,
      onUndone: () {
        if (mounted) _fetchBooks(silent: true);
      },
      onUndoShown: (message) => actions?.keepUndo(message),
    );
    if (moved && mounted) await _fetchBooks(silent: true);
  }

  /// Goes up at once: no page stays on screen for a shelf that is gone. The
  /// message with its Undo shows where the reader lands.
  void _deletePlace(Tag shelf) {
    final actions = widget.shelfActions;
    if (actions == null) return;
    final parent = _parentOf(shelf);
    final router = GoRouter.of(context);
    actions.delete(
      context,
      shelf,
      subShelfCount: _subShelvesOf(shelf).length,
    );
    actions.willLand();
    router.go(_placeLocation(parent?.name));
  }

  /// What changes there reaches this page through the global notifier.
  void _organizeFromPlace() => context.push('/shelves-management');

  /// A parent with nothing of its own: its sub-shelves are what the page offers,
  /// and it shows them alone. Some parents never hold a book, as the one of the
  /// genres: a section of its books, their pills and a call to fill it would be
  /// noise there.
  bool get _placeHasNoOwnBooks =>
      _isPlacePage &&
      _filteredBooks.isEmpty &&
      !_isLoading &&
      _searchQuery.isEmpty &&
      _selectedStatus == null &&
      _shelfHiddenByOwnership == 0;

  /// "Shelved here": a title without a number, the head carries the count. Its
  /// reorder action applies to the books below.
  /// Not during a search: it scans the whole library.
  bool get _showsShelvedHere =>
      _isPlacePage &&
      !_isReordering &&
      !_placeIsEmpty &&
      !_placeHasNoOwnBooks &&
      _searchQuery.isEmpty;

  /// A search on the page of a shelf scans the whole library (ADR-063): its
  /// results say so where "Shelved here" stood, an empty one too.
  bool get _showsWholeLibraryResults =>
      _isPlacePage && !_isReordering && _searchQuery.isNotEmpty;

  Widget _buildWholeLibraryResults() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Semantics(
        key: const Key('wholeLibraryResultsHeading'),
        header: true,
        child: Text(
          TranslationService.translate(context, 'whole_library_results'),
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  /// The title of the shelf's books and their sort and filter pills, on one
  /// row. Where the grid of cards falls to one column, there is no room for
  /// both: the pills go under the title.
  Widget _buildShelvedHere() {
    final theme = Theme.of(context);
    final title = Semantics(
      key: const Key('shelvedHereHeading'),
      header: true,
      child: Text(
        TranslationService.translate(context, 'shelved_here'),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    // Not during a search (it scans the whole library) nor a selection
    // (entering the mode would drop it without a word).
    final Widget? reorder =
        _searchQuery.isEmpty && !_isSearching && !_isSelecting
        ? IconButton(
            icon: const Icon(Icons.swap_vert),
            tooltip: TranslationService.translate(context, 'reorder_shelf'),
            onPressed: _startReordering,
          )
        : null;
    final stacked =
        shelfGridColumns(
          width: MediaQuery.sizeOf(context).width,
          textScale: MediaQuery.textScalerOf(context).scale(1),
        ) ==
        1;
    return Padding(
      key: const Key('shelvedHereRow'),
      padding: const EdgeInsets.fromLTRB(16, 0, 4, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (stacked) ...[
            Row(children: [Expanded(child: title), ?reorder]),
            if (!_isSelecting) _buildFilterBar(besideTitle: true),
          ] else
            // No pills during a selection: its own bar comes under this row.
            Row(
              children: [
                title,
                Expanded(
                  child: _isSelecting
                      ? const SizedBox(height: 48)
                      : _buildFilterBar(besideTitle: true),
                ),
                ?reorder,
              ],
            ),
        ],
      ),
    );
  }

  /// Neither sub-shelf nor book: the two ways to fill the shelf, laid out like
  /// the empty library, under its round badge in the colour of the shelf. The
  /// head above already shows the empty fan.
  Widget _buildPlaceEmpty() {
    final shelf = _openShelf!;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    const padding = EdgeInsets.symmetric(horizontal: 32, vertical: 16);
    final theme = Theme.of(context);
    final slot = ShelfCard.placeTintSlot(
      shelf,
      shown: _shownTags,
      all: _allTags,
    );
    final badge = AppDesign.shelfEmptyBadge(
      slot == null ? null : AppDesign.shelfTint(slot, theme.brightness),
      theme,
    );
    return LayoutBuilder(
      builder: (context, constraints) => RefreshIndicator(
        onRefresh: _fetchBooks,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.only(left: 24, right: 24, bottom: 80),
              child: Column(
                key: const Key('shelfPlaceEmpty'),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      key: const Key('shelfPlaceEmptyBadge'),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: badge.ground,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.shelves, size: 64, color: badge.icon),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    TranslationService.translate(context, 'shelf_empty_hint'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    key: const Key('shelfEmptyAddBook'),
                    style: ElevatedButton.styleFrom(
                      padding: padding,
                      shape: shape,
                    ),
                    onPressed: _addBook,
                    icon: const Icon(Icons.add),
                    label: Text(
                      TranslationService.translate(context, 'add_book_button'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    key: const Key('shelfEmptyAddSubShelf'),
                    style: OutlinedButton.styleFrom(
                      padding: padding,
                      shape: shape,
                    ),
                    onPressed: () => _addSubShelfToPlace(shelf),
                    icon: const Icon(Icons.create_new_folder_outlined),
                    label: Text(
                      TranslationService.translate(context, 'add_sub_shelf'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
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

  void _startReordering() {
    setState(() {
      _isReordering = true;
      // A selection in progress had already swapped the layout: the one to
      // give back is the reader's, not the selection's.
      _viewModeBeforeReordering = _viewModeBeforeSelection ?? _viewMode;
      _selectedIds = null;
      _viewModeBeforeSelection = null;
      _viewMode = ViewMode.list; // Drag and drop needs the list layout.
    });
    _schedulePlacePublish();
  }

  /// Leaves the drag-and-drop mode and gives the previous layout back.
  /// Called inside setState by the save and cancel paths.
  void _stopReordering() {
    _isReordering = false;
    _schedulePlacePublish();
    final restored = _viewModeBeforeReordering;
    if (restored != null) _viewMode = restored;
    _viewModeBeforeReordering = null;
  }

  /// The sort the list applies, which is also the entry the menu checks: the
  /// saved shelf order inside a shelf when the reader asked for it, else the
  /// global field and direction. A search counts as outside the shelf: it
  /// scans the whole library.
  (SortBy, SortDir) _effectiveSort(SortPreferenceProvider? pref) {
    if (pref == null) return (SortBy.author, SortDir.asc);
    final inShelf = _tagFilter != null && _searchQuery.isEmpty;
    if (inShelf && pref.shelfOrderFor(_openShelf?.id)) {
      return (SortBy.shelf, SortDir.asc);
    }
    return (pref.sortBy, pref.sortDir);
  }

  /// The shelf this list shows, reached by tag or by name. Shelf names are
  /// unique byte for byte, so "Novel" and "novel" are two shelves: the
  /// exact name wins, the case-insensitive match is only a fallback.
  Tag? get _openShelf {
    final current = _currentShelf;
    if (current != null) return current;
    return Tag.shelfNamed(_allTags, _tagFilter);
  }

  /// Makes the open shelf read in its saved order, and resolves to whether
  /// it does. The choice is kept per shelf uuid, so a shelf known only from
  /// the books' subjects gets its row first, and from then on the list
  /// addresses the shelf by that row; [reload] fetches the list again to
  /// see it, unless the caller is about to.
  Future<bool> _followShelfOrder({bool reload = true}) async {
    final shelf = _openShelf;
    if (shelf == null) return false;
    final sortPref = context.read<SortPreferenceProvider>();
    final tagRepo = context.read<TagRepository>();
    Tag? withRow;
    try {
      withRow = await shelfWithRow(tagRepo, shelf);
    } catch (e) {
      // A sync or another screen may have given it its row meanwhile, and
      // a second one is refused: find the one that exists by name.
      // The type only: a core error message can carry the shelf name.
      debugPrint(
        'BookList: could not give the shelf its row (${e.runtimeType})',
      );
      withRow = await _rowNamed(tagRepo, shelf.name);
    }
    if (withRow == null || !mounted) return false;
    if (!shelf.isPersisted) {
      final row = withRow;
      setState(() => _currentShelf = row);
      if (reload) await _fetchBooks(silent: true);
    }
    await sortPref.setShelfOrder(withRow.id, true);
    return true;
  }

  /// The `tags` row named exactly [name], or null.
  Future<Tag?> _rowNamed(TagRepository tagRepo, String name) async {
    try {
      final tags = await tagRepo.getTags();
      return tags.where((t) => t.isPersisted && t.name == name).firstOrNull;
    } catch (e) {
      debugPrint('BookList: could not reload the shelves (${e.runtimeType})');
      return null;
    }
  }

  String _sortFieldKey(SortBy sortBy) => switch (sortBy) {
    SortBy.author => 'sort_field_author',
    SortBy.title => 'sort_field_title',
    SortBy.addedAt => 'sort_field_added_at',
    SortBy.shelf => 'sort_shelf_order',
  };

  /// Loads the wishlist providers (shared Rust join) for the badge shown
  /// under the wanting filter. Fire-and-forget; an empty result simply
  /// renders no badge.
  Future<void> _loadWishlistAvailability() async {
    final ffi = FfiService();
    if (!ffi.isInitialized) return;
    final providers = await ffi.getWishlistProviders();
    if (!mounted || providers.isEmpty) return;
    final byIsbn = <String, List<String>>{};
    for (final p in providers) {
      byIsbn
          .putIfAbsent(p.isbn, () => [])
          .add(
            librarySourceName(
              context,
              sourceName: p.sourceName,
              nodeId: p.nodeId,
              // The whole list must not rebuild on every directory change.
              listen: false,
            ),
          );
    }
    setState(() => _wishlistAvailability = byIsbn);
  }

  /// The shelf the list is scoped to, as a predicate on books; null when it
  /// lists no shelf. A parent shelf on the Books tab includes its children.
  bool Function(Book book)? _shelfPredicate() {
    // A shelf reached by name (the shelves grid links to
    // `/shelves?tag=Genre`) has to filter like one picked from the sheet:
    // with its sub-shelves. On the bare name a parent whose books all sit
    // in its sub-shelves opened as an empty list.
    final shelf = _openShelf;
    if (shelf != null && _isPlacePage) {
      // The page of a shelf: its sub-shelves are cards above, the grid holds
      // what is filed right here. The tree of a shelf stays the filter of
      // the books tab. Whatever the case, as the core counts it.
      final spelling = ShelfSpelling(_allTags.map((tag) => tag.name));
      return (book) =>
          book.subjects?.any((s) => spelling.shelfOf(s) == shelf.name) ?? false;
    } else if (shelf != null && _allTags.isNotEmpty) {
      // Get all matching tag names (this tag + descendants)
      final matchingNames = Tag.getTagNamesWithDescendants(shelf, _allTags);
      return (book) {
        final bookTags =
            book.subjects?.map((s) => s.toLowerCase()).toSet() ?? {};
        // Book matches if any of its tags match any of the filter tags
        return bookTags.any((tag) => matchingNames.contains(tag));
      };
    } else if (_tagFilter != null) {
      // Fallback to simple string match for legacy compatibility
      final filterLower = _tagFilter!.toLowerCase();
      return (book) {
        final bookTags =
            book.subjects?.map((s) => s.toLowerCase()).toSet() ?? {};
        return bookTags.contains(filterLower);
      };
    }
    return null;
  }

  // Triggered when filters change or search query changes
  void _filterBooks() {
    // Lazily query wishlist availability the first time the wanting
    // filter is shown after a fetch.
    if (_selectedStatus == 'wanting' && !_wishlistAvailabilityLoaded) {
      _wishlistAvailabilityLoaded = true;
      _loadWishlistAvailability();
    }
    List<Book> tempBooks = List.from(_books);
    debugPrint(
      '🔍 _filterBooks: Starting with ${tempBooks.length} books, _selectedStatus=$_selectedStatus',
    );

    if (_searchQuery.isNotEmpty) {
      // Searching is not browsing (ADR-063): the search scans everything the
      // app knows, whatever the current ownership/status/shelf scope, and
      // each card carries the result's ownership state. This is the same
      // corpus and the same predicate as the autocomplete dropdown, so the
      // two can never contradict each other again.
      tempBooks = tempBooks
          .where((book) => matchesSearchQuery(book, _searchQuery))
          .toList();
      // Searching ignores the shelf scope, so nothing is being hidden by it.
      _shelfHiddenByOwnership = 0;
      debugPrint(
        '🔍 _filterBooks: After global search: ${tempBooks.length} books',
      );
    } else {
      // Browsing: ownership axis (explicit choice, or the historical
      // automatic scope), status axis, then the shelf. Same pipeline as the
      // counts of the status menu, in utils/book_filters.dart where it is
      // unit-tested.
      // The person filter belongs to the wishlist alone.
      if (_selectedStatus != 'wanting') _wisherFilter = null;
      final shelfPredicate = _shelfPredicate();
      if (shelfPredicate != null) {
        // Counted against the whole library, before the ownership axis
        // narrows it: a shelf holding nothing but wishlist books would
        // otherwise render as "this shelf is empty" with no way to learn
        // otherwise.
        _shelfHiddenByOwnership = shelfBooksHiddenByOwnership(
          books: _books,
          matchesShelf: shelfPredicate,
          scope: resolveOwnershipScope(
            explicit: _selectedOwnership,
            status: _selectedStatus,
          ),
          showBorrowed: _showBorrowedConfig,
        );
      }
      tempBooks = browseBooks(
        tempBooks,
        status: _selectedStatus,
        explicitOwnership: _selectedOwnership,
        showBorrowed: _showBorrowedConfig,
        wisher: _wisherFilter,
        matchesShelf: shelfPredicate,
        unshelvedOnly: widget.unshelvedOnly,
      );
      debugPrint(
        '🔍 _filterBooks: After browsing filters: ${tempBooks.length} books',
      );
    }

    // Apply the user's persisted sort preference (field + direction).
    // Empty-author books always land at the bottom for an author sort,
    // regardless of direction. See utils/book_sort.dart.
    final (sortBy, sortDir) = _effectiveSort(_sortPrefProvider);
    tempBooks.sortWith(sortBy, sortDir);

    _filteredBooks = tempBooks;
    // Sorted like the list each row's link opens, so a row shows its head.
    if (_overviewChosen && _searchQuery.isEmpty) {
      final theme = context.read<ThemeProvider>();
      _overviewSections = overviewSections(
        List.of(_books)..sortWith(sortBy, sortDir),
        explicitOwnership: _selectedOwnership,
        showBorrowed: _showBorrowedConfig,
        lending: theme.canLendBooks,
        borrowing: theme.canBorrowBooks,
      );
    } else {
      _overviewSections = const [];
    }
    _schedulePlacePublish();

    // Rebuild collection groups whenever filters change and grouped mode is active.
    if (_viewMode == ViewMode.groupedCollections) {
      _fetchCollectionGroups();
    }
  }

  Future<void> _fetchCollectionGroups() async {
    if (!mounted) return;
    setState(() => _isLoadingGroups = true);

    try {
      final collectionRepo = context.read<CollectionRepository>();
      final collections = await collectionRepo.getCollections();

      // Build a bookId -> Collection map (first collection wins for each book).
      final Map<String, Collection> bookToCollection = {};
      for (final collection in collections) {
        final collectionBooks = await collectionRepo.getCollectionBooks(
          collection.id,
        );
        for (final cb in collectionBooks) {
          bookToCollection.putIfAbsent(cb.bookId, () => collection);
        }
      }

      // Bucket each filtered book into its collection (or uncollected).
      final Map<String, List<Book>> byCollectionId = {
        for (final c in collections) c.id: <Book>[],
      };
      final List<Book> uncollected = [];

      for (final book in _filteredBooks) {
        if (book.id == null) continue;
        final col = bookToCollection[book.id];
        if (col != null) {
          byCollectionId[col.id]?.add(book);
        } else {
          uncollected.add(book);
        }
      }

      // Build ordered group list: collections first, then individual uncollected books.
      final groups = <CollectionGroup>[];
      for (final collection in collections) {
        final books = byCollectionId[collection.id] ?? [];
        if (books.isNotEmpty) {
          groups.add(CollectionGroup(collection: collection, books: books));
        }
      }
      for (final book in uncollected) {
        groups.add(CollectionGroup(collection: null, books: [book]));
      }

      if (!mounted) return;
      setState(() => _collectionGroups = groups);
    } catch (e) {
      debugPrint('Error building collection groups: $e');
    } finally {
      if (mounted) setState(() => _isLoadingGroups = false);
    }
  }

  void _showTagFilterDialog() async {
    final tagRepo = Provider.of<TagRepository>(context, listen: false);

    try {
      final tags = await tagRepo.getTags();

      if (!mounted) return;

      if (tags.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(TranslationService.translate(context, 'no_tags')),
          ),
        );
        return;
      }

      // Update local tags cache
      _allTags = tags;

      // Show hierarchical shelf navigation dialog
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context) {
          return _ShelfNavigationSheet(
            tags: tags,
            currentShelf: _currentShelf,
            shelfPath: _shelfPath,
            onShelfSelected: (tag, path) {
              Navigator.pop(context);
              setState(() {
                _currentShelf = tag;
                _shelfPath = path;
                _tagFilter = tag?.fullPath;
                _filterBooks();
              });
            },
          );
        },
      );
    } catch (e) {
      debugPrint('Error loading tags: $e');
    }
  }

  // _fetchSuggestions is removed as Autocomplete now works directly on _allBooks

  Widget _buildSearchField() {
    // Use a unique key to force complete disposal when search mode changes
    // This prevents Flutter's Autocomplete async semantics from accessing unmounted state
    final isMobile = MediaQuery.of(context).size.width <= 600;
    return Container(
      key: const ValueKey('search_autocomplete'),
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: isMobile ? 5 : 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppDesign.subtleShadow,
      ),
      child: Autocomplete<Book>(
        displayStringForOption: (Book option) => option.title,
        optionsBuilder: (TextEditingValue textEditingValue) {
          if (textEditingValue.text.isEmpty) {
            return const Iterable<Book>.empty();
          }
          // Same predicate and corpus as the grid's search branch in
          // _filterBooks (ADR-063): a suggested book is always in the grid.
          return _books.where(
            (Book book) => matchesSearchQuery(book, textEditingValue.text),
          );
        },
        onSelected: (Book selection) {
          if (!mounted) return; // Guard against unmounted state
          if (selection.id == null) return;
          context.push('/books/${selection.id}', extra: selection);
        },
        fieldViewBuilder:
            (context, textEditingController, focusNode, onFieldSubmitted) {
              // Sync internal _searchQuery with Autocomplete's controller
              if (_searchQuery != textEditingController.text) {
                textEditingController.text = _searchQuery;
              }

              return TextField(
                controller: textEditingController,
                focusNode: focusNode,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                decoration: InputDecoration(
                  labelText: TranslationService.translate(
                    context,
                    'search_books',
                  ),
                  labelStyle: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  hintText: TranslationService.translate(
                    context,
                    'search_books',
                  ),
                  hintStyle: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: isMobile ? 10 : 15,
                  ),
                ),
                onChanged: (value) {
                  if (!mounted) return;
                  _searchQuery = value;
                  _searchDebounce?.cancel();
                  _searchDebounce = Timer(
                    const Duration(milliseconds: 300),
                    () {
                      if (mounted) {
                        setState(() {
                          _filterBooks();
                        });
                      }
                    },
                  );
                },
              );
            },
        optionsViewBuilder: (context, onSelected, options) {
          return Align(
            alignment: Alignment.topLeft,
            child: Material(
              elevation: 4.0,
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: 200,
                  maxWidth: 300,
                ), // Adjust width as needed
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Book option = options.elementAt(index);
                    return InkWell(
                      onTap: () => onSelected(option),
                      child: ListTile(
                        leading: option.coverUrl != null
                            ? Semantics(
                                image: true,
                                label:
                                    '${option.title}, ${option.author ?? ''}',
                                child: CachedNetworkImage(
                                  imageUrl: option.coverUrl!,
                                  width: 30,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) =>
                                      const Icon(Icons.book, size: 30),
                                ),
                              )
                            : const ExcludeSemantics(
                                child: Icon(
                                  Icons.book,
                                  size: 30,
                                  color: Colors.grey,
                                ),
                              ),
                        title: Text(
                          option.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          option.author ?? 'Unknown',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Header removed - Avatar is now in GenieAppBar

  Widget _buildFilterBar({bool besideTitle = false}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final overview = _showsOverview();
    final overviewChecked =
        _selectedStatus == null && _overviewChosen && _overviewOffered;

    // determine active label for status filter
    String filterLabel = TranslationService.translate(context, 'filter_all');
    IconData filterIcon = Icons.filter_list;

    bool isFilterActive = false;

    if (_selectedStatus == null && overview) {
      filterLabel = TranslationService.translate(context, 'filter_overview');
    }

    if (_selectedStatus != null) {
      isFilterActive = true;
      // Map status to label
      if (_selectedStatus == 'reading') {
        filterLabel = TranslationService.translate(
          context,
          'reading_status_reading',
        );
      } else if (_selectedStatus == 'to_read') {
        filterLabel = TranslationService.translate(
          context,
          'reading_status_to_read',
        );
      } else if (_selectedStatus == 'wanting') {
        filterLabel = TranslationService.translate(
          context,
          'reading_status_wanting',
        );
      } else if (_selectedStatus == 'read') {
        filterLabel = TranslationService.translate(
          context,
          'reading_status_read',
        );
      } else if (_selectedStatus == 'uncategorized') {
        filterLabel = TranslationService.translate(
          context,
          'status_uncategorized',
        );
      } else if (_selectedStatus == 'borrowed') {
        filterLabel = TranslationService.translate(
          context,
          'reading_status_borrowed',
        );
      } else if (_selectedStatus == 'lent') {
        filterLabel = TranslationService.translate(
          context,
          'reading_status_lent',
        );
      } else if (_selectedStatus == 'abandoned') {
        // No menu line: reached from its overview row only.
        filterLabel = TranslationService.translate(
          context,
          'reading_status_abandoned',
        );
      }
    }

    // Ownership axis (ADR-063): its label stands alone, or joins the status.
    if (_selectedOwnership != null) {
      isFilterActive = true;
      final ownershipLabel = TranslationService.translate(
        context,
        _selectedOwnership == OwnershipScope.notOwned
            ? 'ownership_not_owned'
            : _selectedOwnership == OwnershipScope.all
            ? 'ownership_all'
            : 'ownership_library',
      );
      filterLabel = _selectedStatus != null
          ? '$filterLabel · $ownershipLabel'
          : ownershipLabel;
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: besideTitle
          ? const EdgeInsets.only(left: 12, right: 4)
          : const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          // Search toggle (separate block) — hidden when the sticky sliver
          // header (LibraryScreen) drives the search instead.
          if (widget.externalSearchQuery == null) ...[
            Tooltip(
              message: TranslationService.translate(
                context,
                _isSearching ? 'cancel' : 'search_books',
              ),
              child: Semantics(
                button: true,
                child: ScaleOnTap(
                  onTap: () {
                    setState(() {
                      if (_isSearching) {
                        _isSearching = false;
                        _searchQuery = '';
                        _searchController.clear();
                        _filterBooks();
                      } else {
                        _isSearching = true;
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _isSearching
                          ? theme.primaryColor
                          : isDark
                          ? Colors.white.withValues(alpha: 0.15)
                          : theme.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _isSearching
                            ? theme.primaryColor
                            : isDark
                            ? Colors.white24
                            : theme.primaryColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Icon(
                      _isSearching ? Icons.search_off : Icons.search,
                      size: 20,
                      color: _isSearching
                          ? Colors.white
                          : isDark
                          ? Colors.white70
                          : theme.primaryColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],

          // 2. Tag Filter Trigger
          // If a tag is selected, show it as a clearable chip. Not on the page
          // of a shelf: it would repeat the title, and the back link leaves it.
          if (_tagFilter != null && !_isPlacePage)
            _buildFilterPill(
              status: 'tag_filter',
              label: '#$_tagFilter',
              isClearAction: true,
            ),

          // Persistent sort control: single pill (field + direction arrow)
          // with a popup for changing the sort and entering manual reorder
          // when scoped to a shelf.
          // The overview has an order and a layout of its own.
          if (!_isReordering && !overview) _buildSortControl(context),
          const SizedBox(width: 4),

          // 3. Consolidated Status Filter Dropdown. A PopupMenuButton with a
          // custom child builds a bare InkWell: the wrapper gives it the
          // button role and says what the pill filters ("Status, All").
          Semantics(
            button: true,
            label: TranslationService.translate(context, 'status'),
            child: PopupMenuButton<String>(
              onSelected: (value) {
                setState(() {
                  if (value == 'overview') {
                    _overviewChosen = true;
                    _selectedStatus = null;
                  } else if (value == 'clear') {
                    _overviewChosen = false;
                    // "All my books" clears the status axis only. The ownership
                    // axis is a remembered preference, also reachable from the
                    // settings: clearing it here used to silently switch the
                    // reader's "show everything" back off the moment they came
                    // to check that it had worked.
                    _selectedStatus = null;
                  } else if (value.startsWith('own:')) {
                    // Ownership axis (ADR-063), orthogonal to the status one.
                    _selectedOwnership = value.substring(4);
                    _ownershipPrefProvider?.setScope(_selectedOwnership);
                  } else {
                    _selectedStatus = value;
                  }
                  _filterBooks();
                });
              },
              offset: const Offset(0, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              itemBuilder: (context) {
                final theme = Theme.of(context);
                final allChecked = _selectedStatus == null && !overviewChecked;
                // Computed when the menu opens, within the scope being
                // browsed. None while searching: the search sets the status
                // filter aside (ADR-063), every line would show one number.
                final counts = _searchQuery.isNotEmpty
                    ? null
                    : statusMenuCounts(
                        _books,
                        statuses: const [
                          null,
                          'reading',
                          'to_read',
                          'read',
                          'uncategorized',
                          'wanting',
                          'borrowed',
                          'lent',
                        ],
                        explicitOwnership: _selectedOwnership,
                        showBorrowed: _showBorrowedConfig,
                        wisher: _wisherFilter,
                        matchesShelf: _shelfPredicate(),
                        unshelvedOnly: widget.unshelvedOnly,
                      );
                return [
                  // HEADER: Statut
                  PopupMenuItem<String>(
                    enabled: false,
                    height: 32,
                    child: Text(
                      TranslationService.translate(
                            context,
                            'status',
                          )?.toUpperCase() ??
                          'STATUS',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.disabledColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // Vue d'ensemble: one row per state, the default.
                  if (_overviewOffered)
                    PopupMenuItem(
                      value: 'overview',
                      child: Row(
                        children: [
                          Icon(
                            Icons.view_agenda_outlined,
                            color: overviewChecked
                                ? theme.primaryColor
                                : theme.iconTheme.color,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            TranslationService.translate(
                              context,
                              'filter_overview',
                            ),
                            style: TextStyle(
                              fontWeight: overviewChecked
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: overviewChecked
                                  ? theme.primaryColor
                                  : null,
                            ),
                          ),
                          ..._menuCount(counts, null),
                          if (overviewChecked) ...[
                            if (counts == null)
                              const Spacer()
                            else
                              const SizedBox(width: 8),
                            Icon(
                              Icons.check,
                              size: 18,
                              color: theme.primaryColor,
                            ),
                          ],
                        ],
                      ),
                    ),
                  // Tous mes livres (Clear)
                  PopupMenuItem(
                    value: 'clear',
                    child: Row(
                      children: [
                        Icon(
                          Icons.library_books,
                          color: allChecked
                              ? theme.primaryColor
                              : theme.iconTheme.color,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          TranslationService.translate(
                                context,
                                'filter_all_books',
                              ) ??
                              'Tous mes livres',
                          style: TextStyle(
                            fontWeight: allChecked
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: allChecked ? theme.primaryColor : null,
                          ),
                        ),
                        ..._menuCount(counts, null),
                        if (allChecked) ...[
                          if (counts == null)
                            const Spacer()
                          else
                            const SizedBox(width: 8),
                          Icon(
                            Icons.check,
                            size: 18,
                            color: theme.primaryColor,
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Lecture en cours
                  PopupMenuItem(
                    value: 'reading',
                    child: Row(
                      children: [
                        Icon(
                          Icons.auto_stories,
                          color: _selectedStatus == 'reading'
                              ? Colors.blue
                              : theme.iconTheme.color,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          TranslationService.translate(
                                context,
                                'reading_status_reading',
                              ) ??
                              'Lecture en cours',
                          style: TextStyle(
                            fontWeight: _selectedStatus == 'reading'
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: _selectedStatus == 'reading'
                                ? Colors.blue
                                : null,
                          ),
                        ),
                        ..._menuCount(counts, 'reading'),
                      ],
                    ),
                  ),
                  // À lire
                  PopupMenuItem(
                    value: 'to_read',
                    child: Row(
                      children: [
                        Icon(
                          Icons.bookmark_border,
                          color: _selectedStatus == 'to_read'
                              ? Colors.orange
                              : theme.iconTheme.color,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          TranslationService.translate(
                                context,
                                'reading_status_to_read',
                              ) ??
                              'À lire',
                          style: TextStyle(
                            fontWeight: _selectedStatus == 'to_read'
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: _selectedStatus == 'to_read'
                                ? Colors.orange
                                : null,
                          ),
                        ),
                        ..._menuCount(counts, 'to_read'),
                      ],
                    ),
                  ),
                  // Lu
                  PopupMenuItem(
                    value: 'read',
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: _selectedStatus == 'read'
                              ? Colors.green
                              : theme.iconTheme.color,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          TranslationService.translate(
                                context,
                                'reading_status_read',
                              ) ??
                              'Lu',
                          style: TextStyle(
                            fontWeight: _selectedStatus == 'read'
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: _selectedStatus == 'read'
                                ? Colors.green
                                : null,
                          ),
                        ),
                        ..._menuCount(counts, 'read'),
                      ],
                    ),
                  ),
                  // Sans statut (books without reading status)
                  PopupMenuItem(
                    value: 'uncategorized',
                    child: Row(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          color: _selectedStatus == 'uncategorized'
                              ? Colors.blueGrey
                              : Colors.blueGrey,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          TranslationService.translate(
                                context,
                                'status_uncategorized',
                              ) ??
                              'Non classés',
                          style: TextStyle(
                            fontWeight: _selectedStatus == 'uncategorized'
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: _selectedStatus == 'uncategorized'
                                ? Colors.blueGrey
                                : null,
                          ),
                        ),
                        ..._menuCount(counts, 'uncategorized'),
                      ],
                    ),
                  ),
                  // Envie de lire (Wishlist)
                  PopupMenuItem(
                    value: 'wanting',
                    child: Row(
                      children: [
                        Icon(
                          Icons.favorite_border,
                          color: _selectedStatus == 'wanting'
                              ? Colors.red
                              : Colors.red,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          TranslationService.translate(
                                context,
                                'reading_status_wanting',
                              ) ??
                              'Envie de lire',
                          style: TextStyle(
                            fontWeight: _selectedStatus == 'wanting'
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: _selectedStatus == 'wanting'
                                ? Colors.red
                                : null,
                          ),
                        ),
                        ..._menuCount(counts, 'wanting'),
                      ],
                    ),
                  ),
                  // Empruntés (only if borrow module is enabled)
                  if (Provider.of<ThemeProvider>(
                    context,
                    listen: false,
                  ).canBorrowBooks)
                    PopupMenuItem(
                      value: 'borrowed',
                      child: Row(
                        children: [
                          Icon(
                            Icons.swap_horiz,
                            color: _selectedStatus == 'borrowed'
                                ? Colors.purple
                                : theme.iconTheme.color,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            TranslationService.translate(
                                  context,
                                  'reading_status_borrowed',
                                ) ??
                                'Empruntés',
                            style: TextStyle(
                              fontWeight: _selectedStatus == 'borrowed'
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: _selectedStatus == 'borrowed'
                                  ? Colors.purple
                                  : null,
                            ),
                          ),
                          ..._menuCount(counts, 'borrowed'),
                        ],
                      ),
                    ),
                  // Prêtés (only if lending module is enabled)
                  if (Provider.of<ThemeProvider>(
                    context,
                    listen: false,
                  ).canLendBooks)
                    PopupMenuItem(
                      value: 'lent',
                      child: Row(
                        children: [
                          Icon(
                            Icons.output,
                            color: _selectedStatus == 'lent'
                                ? lentStatus.color
                                : theme.iconTheme.color,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            TranslationService.translate(
                                  context,
                                  'reading_status_lent',
                                ) ??
                                'Prêtés',
                            style: TextStyle(
                              fontWeight: _selectedStatus == 'lent'
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: _selectedStatus == 'lent'
                                  ? lentStatus.color
                                  : null,
                            ),
                          ),
                          ..._menuCount(counts, 'lent'),
                        ],
                      ),
                    ),
                  // HEADER: Possession (ADR-063) - orthogonal to the status axis
                  PopupMenuItem<String>(
                    enabled: false,
                    height: 32,
                    child: Text(
                      TranslationService.translate(
                            context,
                            'ownership_filter',
                          )?.toUpperCase() ??
                          'POSSESSION',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.disabledColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ..._ownershipMenuItems(theme),
                ];
              },
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isFilterActive
                      ? theme.primaryColor.withOpacity(0.1)
                      : (isDark ? theme.cardColor : Colors.white),
                  borderRadius: BorderRadius.circular(AppDesign.radiusSmall),
                  border: Border.all(
                    color: isFilterActive
                        ? theme.primaryColor
                        : (isDark
                              ? Colors.white24
                              : Colors.grey.withOpacity(0.3)),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      filterIcon,
                      size: 18,
                      color: isFilterActive
                          ? theme.primaryColor
                          : theme.iconTheme.color,
                    ),
                    const SizedBox(width: 8),
                    // The books on screen, every filter included: the number
                    // stays readable with the menu closed.
                    Text(
                      _isLoading
                          ? filterLabel
                          : '$filterLabel (${_filteredBooks.length})',
                      semanticsLabel: _isLoading
                          ? null
                          : '$filterLabel, '
                                '${_booksCount(_filteredBooks.length)}',
                      style: TextStyle(
                        color: isFilterActive
                            ? theme.primaryColor
                            : (isDark ? Colors.white : Colors.black87),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_drop_down,
                      size: 20,
                      color: isFilterActive
                          ? theme.primaryColor
                          : theme.iconTheme.color?.withOpacity(0.5),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 4. Reset Filters Button - visible when any filter is active. The
          // ownership axis is never one: it is a preference the reset leaves
          // alone (see _resetAllFilters), so counting it kept the button up
          // after a tap. On the page of a shelf only the status is one: the
          // shelf is the page. A query in the field of the header alone does
          // not show it, that field has its own way out; on the Books tab a
          // reset still empties it with the rest.
          if (_isPlacePage
              ? _selectedStatus != null
              : _selectedStatus != null ||
                    _tagFilter != null ||
                    (_searchQuery.isNotEmpty &&
                        widget.externalSearchQuery == null)) ...[
            const SizedBox(width: 8),
            Semantics(
              button: true,
              child: ScaleOnTap(
                onTap: _resetAllFilters,
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppDesign.radiusSmall),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.clear_all, size: 18, color: Colors.red),
                      const SizedBox(width: 6),
                      Text(
                        TranslationService.translate(
                              context,
                              'reset_filters',
                            ) ??
                            'Réinitialiser',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],

          // 5. View Mode Selector - trailing edge.
          if (!overview) ...[
            const SizedBox(width: 8),
            _buildViewModeSelector(),
          ],
          // 6. Selection mode entry: the long press on a book is not
          // discoverable (nor reachable without a pointer), so the bar
          // carries a plain button for it. Not on the overview: its rows
          // show a part of the books, "select all" takes them all.
          if (_filteredBooks.isNotEmpty && !_isReordering && !overview) ...[
            const SizedBox(width: 8),
            _buildSelectButton(),
          ],
        ],
      ),
    );
  }

  bool get _isSelecting => _selectedIds != null;

  /// "1 book", "12 books", in the reader's language.
  String _booksCount(int count) => TranslationService.translate(
    context,
    count == 1 ? 'displayed_books_count' : 'displayed_books_count_plural',
  ).replaceAll('%d', '$count');

  /// The trailing count of a line of the status menu, spoken with its noun.
  /// Nothing when [counts] is null (searching).
  List<Widget> _menuCount(Map<String?, int>? counts, String? status) {
    final count = counts?[status];
    if (count == null) return const [];
    final theme = Theme.of(context);
    return [
      const SizedBox(width: 16),
      const Spacer(),
      Text(
        '$count',
        semanticsLabel: _booksCount(count),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    ];
  }

  /// The selected books that the current filters still show: the count and
  /// the action only ever cover what is on screen.
  List<String> get _visibleSelectedIds {
    final selected = _selectedIds;
    if (selected == null) return const [];
    return [
      for (final book in _filteredBooks)
        if (book.id != null && selected.contains(book.id)) book.id!,
    ];
  }

  void _enterSelection([Book? first]) {
    if (_isReordering) return;
    setState(() {
      _selectedIds = {if (first?.id != null) first!.id!};
      // Only the covers grid and the list draw selection marks.
      if (_viewMode != ViewMode.coverGrid && _viewMode != ViewMode.list) {
        _viewModeBeforeSelection = _viewMode;
        _viewMode = ViewMode.coverGrid;
      }
    });
  }

  void _exitSelection() {
    final previous = _viewModeBeforeSelection;
    setState(() {
      _selectedIds = null;
      _viewModeBeforeSelection = null;
      if (previous != null) _viewMode = previous;
    });
    // Filing may have changed which books sit in which collection.
    if (previous == ViewMode.groupedCollections) _fetchCollectionGroups();
  }

  void _toggleSelected(Book book) {
    final id = book.id;
    final selected = _selectedIds;
    if (id == null || selected == null) return;
    setState(() {
      if (!selected.remove(id)) selected.add(id);
    });
  }

  bool get _allVisibleSelected =>
      _filteredBooks.isNotEmpty &&
      _visibleSelectedIds.length ==
          _filteredBooks.where((b) => b.id != null).length;

  void _toggleSelectAll() {
    final all = _allVisibleSelected;
    setState(() {
      _selectedIds = all
          ? <String>{}
          : {
              for (final book in _filteredBooks)
                if (book.id != null) book.id!,
            };
    });
  }

  /// The shelf being browsed, as the place a selection can be moved out of.
  BulkShelvingSource? get _selectionSource {
    final shelf = _openShelf;
    if (shelf != null) {
      return BulkShelvingSource.shelf(
        label: shelf.name,
        shelfPaths: {shelf.fullPath, shelf.name}.toList(),
        shelfId: shelf.isPersisted ? shelf.id : null,
      );
    }
    final tag = _tagFilter;
    if (tag == null) return null;
    return BulkShelvingSource.shelf(label: tag, shelfPaths: [tag]);
  }

  Future<void> _fileSelection() async {
    final ids = _visibleSelectedIds;
    if (ids.isEmpty) return;
    final filed = await showBulkShelvingFlow(
      context,
      bookIds: ids,
      source: _selectionSource,
    );
    if (!filed || !mounted) return;
    // No reload here: the flow notifies BookRefreshNotifier, which this
    // screen already listens to.
    if (widget.startInSelection) {
      // A page opened armed (the "to shelve" list) is there to file batch
      // after batch: it stays armed, with nothing ticked, for the next one.
      setState(() => _selectedIds = <String>{});
      return;
    }
    _exitSelection();
  }

  Widget _buildSelectButton() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final label = TranslationService.translate(context, 'select_books');
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: label,
        child: InkWell(
          key: const Key('selectBooksButton'),
          onTap: _enterSelection,
          borderRadius: BorderRadius.circular(AppDesign.radiusSmall),
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isDark ? theme.cardColor : Colors.white,
              borderRadius: BorderRadius.circular(AppDesign.radiusSmall),
              border: Border.all(
                color: isDark
                    ? Colors.white24
                    : Colors.grey.withValues(alpha: 0.3),
              ),
            ),
            child: Icon(Icons.checklist, size: 18, color: theme.primaryColor),
          ),
        ),
      ),
    );
  }

  /// Replaces the filter bar in selection mode: count, select all, and the
  /// filing action.
  Widget _buildSelectionBar() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = _visibleSelectedIds.length;
    return PopScope(
      // Back leaves selection mode before it leaves the screen.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _exitSelection();
      },
      child: Container(
        color: scheme.primaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.close),
              color: scheme.onPrimaryContainer,
              tooltip: TranslationService.translate(context, 'cancel'),
              onPressed: _exitSelection,
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  TranslationService.translate(
                    context,
                    'selected_books_count',
                  ).replaceAll('{count}', '$count'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            IconButton(
              key: const Key('selectAllBooksButton'),
              icon: Icon(
                _allVisibleSelected ? Icons.deselect : Icons.select_all,
              ),
              color: scheme.onPrimaryContainer,
              tooltip: TranslationService.translate(
                context,
                _allVisibleSelected ? 'deselect_all' : 'select_all',
              ),
              onPressed: _toggleSelectAll,
            ),
            const SizedBox(width: 4),
            FilledButton.icon(
              key: const Key('bulkAssignButton'),
              onPressed: count == 0 ? null : _fileSelection,
              icon: const Icon(Icons.drive_file_move_outline, size: 18),
              label: Text(TranslationService.translate(context, 'bulk_add_to')),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  /// The three entries of the ownership axis (ADR-063). Highlighted on the
  /// EFFECTIVE scope so the automatic default reads honestly: 'library' when
  /// browsing, 'all' under a status filter.
  List<PopupMenuItem<String>> _ownershipMenuItems(ThemeData theme) {
    final effective = resolveOwnershipScope(
      explicit: _selectedOwnership,
      status: _selectedStatus,
    );
    const entries = [
      (OwnershipScope.library, 'ownership_library', Icons.home_outlined),
      (
        OwnershipScope.notOwned,
        'ownership_not_owned',
        Icons.bookmark_add_outlined,
      ),
      (OwnershipScope.all, 'ownership_all', Icons.all_inclusive),
    ];
    return [
      for (final (scope, key, icon) in entries)
        PopupMenuItem(
          value: 'own:$scope',
          child: Row(
            children: [
              Icon(
                icon,
                color: effective == scope
                    ? theme.primaryColor
                    : theme.iconTheme.color,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                TranslationService.translate(context, key) ?? key,
                style: TextStyle(
                  fontWeight: effective == scope
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: effective == scope ? theme.primaryColor : null,
                ),
              ),
            ],
          ),
        ),
    ];
  }

  void _resetFromEmptyResult() {
    // Out of the search, the field of the header with it: the page of a shelf
    // stays on its shelf, the Books tab keeps its filters. The books to shelve
    // are no shelf, and go back to the grid.
    if (!widget.unshelvedOnly &&
        _searchQuery.isNotEmpty &&
        widget.onCloseHeaderSearch != null) {
      widget.onCloseHeaderSearch!();
      return;
    }
    _resetAllFilters(clearHeaderQuery: true);
  }

  void _resetAllFilters({bool clearHeaderQuery = false}) {
    // The page of a shelf stays on its shelf, and the query stays in the field
    // of the header that owns it.
    if (_isPlacePage && _selectedStatus != null) {
      setState(() {
        _selectedStatus = null;
        _filterBooks();
      });
      return;
    }
    if (widget.showBackToShelves) {
      // Navigate back to shelves grid when resetting filters from shelf view
      context.go('/shelves');
      return;
    }
    // The Books tab starts afresh, the query of the header with it: only the
    // screen that owns the field can empty it.
    final closeHeader = widget.externalSearchQuery == null
        ? null
        : widget.onCloseHeaderSearch;
    setState(() {
      _selectedStatus = null;
      // Back to the default view of the library.
      _overviewChosen = true;
      // The ownership axis is a preference, not a filter: see 'clear' above.
      _tagFilter = null;
      _currentShelf = null;
      if (clearHeaderQuery ||
          widget.externalSearchQuery == null ||
          closeHeader != null) {
        _searchQuery = '';
        _isSearching = false;
        _searchController.clear();
      }
      _filterBooks();
    });
    closeHeader?.call();
  }

  /// Single, compact view-mode control that unfolds a menu of the available
  /// layouts on tap. Styled to match the sort/filter buttons in the same bar
  /// (same height and radius) so the toolbar reads as one coherent row.
  Widget _buildViewModeSelector() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: TranslationService.translate(context, 'action_change_view'),
      child: PopupMenuButton<ViewMode>(
        tooltip: TranslationService.translate(context, 'action_change_view'),
        onSelected: (mode) {
          setState(() {
            _viewMode = mode;
            if (mode == ViewMode.groupedCollections) {
              _fetchCollectionGroups();
            }
          });
        },
        offset: const Offset(0, 44),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDesign.radiusMedium),
        ),
        itemBuilder: (context) => [
          _viewModeMenuItem(
            ViewMode.coverGrid,
            Icons.grid_view,
            'view_mode_cover_grid',
          ),
          _viewModeMenuItem(
            ViewMode.spineShelf,
            Icons.shelves,
            'view_mode_spine_shelf',
          ),
          _viewModeMenuItem(ViewMode.list, Icons.list, 'view_list'),
        ],
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isDark ? theme.cardColor : Colors.white,
            borderRadius: BorderRadius.circular(AppDesign.radiusSmall),
            border: Border.all(
              color: isDark ? Colors.white24 : Colors.grey.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getViewIcon(_viewMode),
                size: 18,
                color: theme.primaryColor,
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_drop_down,
                size: 20,
                color: theme.iconTheme.color?.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// One entry of the view-mode menu: icon + translated label, with the active
  /// mode highlighted and check-marked.
  PopupMenuItem<ViewMode> _viewModeMenuItem(
    ViewMode mode,
    IconData icon,
    String labelKey,
  ) {
    final theme = Theme.of(context);
    final isSelected = _viewMode == mode;
    return PopupMenuItem<ViewMode>(
      value: mode,
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isSelected ? theme.primaryColor : theme.iconTheme.color,
          ),
          const SizedBox(width: 12),
          Text(
            TranslationService.translate(context, labelKey),
            style: TextStyle(
              color: isSelected ? theme.primaryColor : null,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          if (isSelected) ...[
            const Spacer(),
            Icon(Icons.check, size: 18, color: theme.primaryColor),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterPill({
    required String? status,
    required String label,
    bool isClearAction = false,
  }) {
    final bool isSelected = _selectedStatus == status;
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    // Get icon for reading status if applicable
    IconData? statusIcon;
    Color? statusColor;
    if (status != null && !isClearAction) {
      final statusObj = individualStatuses.cast<BookStatus?>().firstWhere(
        (s) => s?.value == status,
        orElse: () => null,
      );
      if (statusObj != null) {
        statusIcon = statusObj.icon;
        statusColor = statusObj.color;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        // The active filter pill is filled in; say so, not only show it.
        button: true,
        selected: isSelected && !isClearAction,
        child: ScaleOnTap(
          onTap: () {
            if (isClearAction) {
              if (widget.showBackToShelves) {
                // Navigate back to shelves grid when clearing filter from shelf view
                context.go('/shelves');
              } else {
                setState(() {
                  _tagFilter = null;
                  _filterBooks();
                });
              }
            } else {
              setState(() {
                _selectedStatus = isSelected ? null : status;
                _filterBooks();
              });
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isClearAction
                  ? Colors.redAccent.withOpacity(0.8)
                  : (isSelected
                        ? Theme.of(context).primaryColor
                        : isDarkTheme
                        ? Theme.of(context).cardColor.withOpacity(0.8)
                        : Colors.white),
              borderRadius: BorderRadius.circular(AppDesign.radiusSmall),
              border: Border.all(
                color: isSelected
                    ? Colors.transparent
                    : isDarkTheme
                    ? Theme.of(context).colorScheme.outline
                    : Colors.grey.withOpacity(0.3),
                width: isDarkTheme ? 1.5 : 1.0,
              ),
              boxShadow: isSelected && !isClearAction
                  ? [
                      BoxShadow(
                        color: Theme.of(context).primaryColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isClearAction) ...[
                  const Icon(Icons.close, size: 16, color: Colors.white),
                  const SizedBox(width: 6),
                ] else if (statusIcon != null) ...[
                  Icon(
                    statusIcon,
                    size: 16,
                    color: isSelected ? Colors.white : statusColor,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: isClearAction
                        ? Colors.white
                        : (isSelected
                              ? Colors.white
                              : Theme.of(context).textTheme.bodyMedium?.color ??
                                    Colors.black54),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSortControl(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final sortPref = context.watch<SortPreferenceProvider>();
    final (sortBy, sortDir) = _effectiveSort(sortPref);
    final asc = sortDir == SortDir.asc;
    final fieldLabel = TranslationService.translate(
      context,
      _sortFieldKey(sortBy),
    );
    final sortByLabel = TranslationService.translate(context, 'sort_by_label');
    // A hand-made order has no direction to announce; a date reads as old
    // or recent, not as A-Z.
    final directionLabel = switch (sortBy) {
      SortBy.shelf => null,
      SortBy.addedAt => TranslationService.translate(
        context,
        asc ? 'sort_added_oldest_first' : 'sort_added_newest_first',
      ),
      _ => TranslationService.translate(
        context,
        asc ? 'sort_direction_ascending' : 'sort_direction_descending',
      ),
    };
    final direction = directionLabel == null ? '' : ', $directionLabel';

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Tooltip(
        message: '$sortByLabel: $fieldLabel$direction',
        child: Semantics(
          button: true,
          label: '$sortByLabel: $fieldLabel$direction',
          child: PopupMenuButton<_SortAction>(
            onSelected: (action) => _onSortActionSelected(action),
            offset: const Offset(0, 40),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            itemBuilder: (context) => _buildSortMenuItems(context, sortPref),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isDark ? theme.cardColor : Colors.white,
                borderRadius: BorderRadius.circular(AppDesign.radiusSmall),
                border: Border.all(
                  color: isDark ? Colors.white24 : Colors.grey.withOpacity(0.3),
                ),
              ),
              child: // The wrapper's label already says field and direction; the
                  // painted field name would follow it a second time.
                  ExcludeSemantics(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.sort, size: 18, color: theme.primaryColor),
                        const SizedBox(width: 6),
                        Text(
                          fieldLabel,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                        if (directionLabel != null) ...[
                          const SizedBox(width: 4),
                          Icon(
                            asc ? Icons.arrow_downward : Icons.arrow_upward,
                            size: 16,
                            color: theme.primaryColor,
                          ),
                        ],
                      ],
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }

  List<PopupMenuEntry<_SortAction>> _buildSortMenuItems(
    BuildContext context,
    SortPreferenceProvider sortPref,
  ) {
    final theme = Theme.of(context);
    final authorLabel = TranslationService.translate(
      context,
      'sort_field_author',
    );
    final titleLabel = TranslationService.translate(
      context,
      'sort_field_title',
    );
    final addedLabel = TranslationService.translate(
      context,
      'sort_field_added_at',
    );
    String addedOrder(String key) => TranslationService.translate(context, key);

    PopupMenuItem<_SortAction> item({
      required _SortAction action,
      required String label,
      required IconData icon,
      required bool selected,
    }) {
      return PopupMenuItem<_SortAction>(
        value: action,
        child: Row(
          children: [
            Icon(icon, color: theme.primaryColor, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check, color: theme.primaryColor, size: 18),
          ],
        ),
      );
    }

    final (sortBy, sortDir) = _effectiveSort(sortPref);
    final items = <PopupMenuEntry<_SortAction>>[
      item(
        action: _SortAction.authorAsc,
        label: '$authorLabel (A-Z)',
        icon: Icons.arrow_downward,
        selected: sortBy == SortBy.author && sortDir == SortDir.asc,
      ),
      item(
        action: _SortAction.authorDesc,
        label: '$authorLabel (Z-A)',
        icon: Icons.arrow_upward,
        selected: sortBy == SortBy.author && sortDir == SortDir.desc,
      ),
      item(
        action: _SortAction.titleAsc,
        label: '$titleLabel (A-Z)',
        icon: Icons.arrow_downward,
        selected: sortBy == SortBy.title && sortDir == SortDir.asc,
      ),
      item(
        action: _SortAction.titleDesc,
        label: '$titleLabel (Z-A)',
        icon: Icons.arrow_upward,
        selected: sortBy == SortBy.title && sortDir == SortDir.desc,
      ),
      item(
        action: _SortAction.addedNewest,
        label: '$addedLabel (${addedOrder('sort_added_newest_first')})',
        icon: Icons.schedule,
        selected: sortBy == SortBy.addedAt && sortDir == SortDir.desc,
      ),
      item(
        action: _SortAction.addedOldest,
        label: '$addedLabel (${addedOrder('sort_added_oldest_first')})',
        icon: Icons.history,
        selected: sortBy == SortBy.addedAt && sortDir == SortDir.asc,
      ),
    ];

    // The shelf order, and the manual reorder that writes it, only make
    // sense when scoped to a single shelf.
    if (_tagFilter != null) {
      items.add(const PopupMenuDivider());
      items.add(
        item(
          action: _SortAction.shelfOrder,
          label: TranslationService.translate(context, 'sort_shelf_order'),
          icon: Icons.format_list_numbered,
          selected: sortBy == SortBy.shelf,
        ),
      );
      items.add(
        PopupMenuItem<_SortAction>(
          value: _SortAction.manualReorder,
          child: Row(
            children: [
              Icon(Icons.drag_handle, color: theme.primaryColor, size: 18),
              const SizedBox(width: 12),
              Text(TranslationService.translate(context, 'reorder_manual')),
            ],
          ),
        ),
      );
    }

    return items;
  }

  void _onSortActionSelected(_SortAction action) {
    final sortPref = context.read<SortPreferenceProvider>();
    // Picking a field inside a shelf also leaves that shelf's saved order
    // behind, and no other shelf's.
    final shelfId = _tagFilter == null ? null : _openShelf?.id;
    switch (action) {
      case _SortAction.authorAsc:
        sortPref.setFieldSort(SortBy.author, SortDir.asc, shelfId: shelfId);
        break;
      case _SortAction.authorDesc:
        sortPref.setFieldSort(SortBy.author, SortDir.desc, shelfId: shelfId);
        break;
      case _SortAction.titleAsc:
        sortPref.setFieldSort(SortBy.title, SortDir.asc, shelfId: shelfId);
        break;
      case _SortAction.titleDesc:
        sortPref.setFieldSort(SortBy.title, SortDir.desc, shelfId: shelfId);
        break;
      case _SortAction.addedNewest:
        sortPref.setFieldSort(SortBy.addedAt, SortDir.desc, shelfId: shelfId);
        break;
      case _SortAction.addedOldest:
        sortPref.setFieldSort(SortBy.addedAt, SortDir.asc, shelfId: shelfId);
        break;
      case _SortAction.shelfOrder:
        _followShelfOrder().then((follows) {
          if (follows || !mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                TranslationService.translate(context, 'error_saving_order'),
              ),
            ),
          );
        });
        break;
      case _SortAction.manualReorder:
        _startReordering();
        break;
    }
  }

  /// How long opening a book waits for its cover to decode. A cover already
  /// on disk decodes well within it and shows as soon as the page does; one
  /// still to download never holds the tap back longer than this.
  static const Duration _coverPrecacheWait = Duration(milliseconds: 100);

  /// True while a tapped book waits for its cover: a second tap in that
  /// window would open the page twice.
  bool _openingBook = false;

  Future<void> _onBookTap(Book book) async {
    if (book.id == null) return;
    if (_isSelecting) {
      _toggleSelected(book);
      return;
    }
    if (_openingBook) return;
    _openingBook = true;
    try {
      await BookDetailsScreen.precacheCovers(
        context,
        book,
      ).timeout(_coverPrecacheWait, onTimeout: () {});
    } finally {
      _openingBook = false;
    }
    if (!mounted) return;
    final result = await context.push(
      '/books/${book.id}',
      extra: BookSequence.routeExtra(_displayedOrder(), book),
    );
    if (result == true) {
      // The list stays mounted under the details screen, so refreshing without
      // the spinner keeps the reader where they were when they opened the book.
      _fetchBooks(silent: true);
    }
  }

  /// The books that open a page, in the order the current view shows them:
  /// what the book page steps through.
  List<Book> _displayedOrder() => bookPageOrder(
    viewMode: _viewMode,
    books: _filteredBooks,
    collectionGroups: _collectionGroups,
    overviewSections: _showsOverview() ? _overviewSections : null,
  );

  /// Whether this screen offers the overview at all: not on the page of a
  /// shelf or among the books to shelve, where the shelf is the subject, nor
  /// with inventory statuses, which replace the reading ones.
  bool get _overviewOffered =>
      !widget.showBackToShelves &&
      !widget.unshelvedOnly &&
      !context.read<ThemeProvider>().inventoryStatusesEnabled;

  /// Whether the overview is on screen now (see [shouldShowOverview]).
  bool _showsOverview() => shouldShowOverview(
    chosen: _overviewChosen && _overviewOffered,
    inventoryStatuses: context.read<ThemeProvider>().inventoryStatusesEnabled,
    selecting: _isSelecting,
    statusFiltered: _selectedStatus != null,
    searching: _searchQuery.isNotEmpty,
    shelfFiltered: _tagFilter != null,
  );

  Future<void> _onStatusChanged(Book book, String newStatus) async {
    if (book.id == null) return;
    // A card's status badge is one of the doors that used to move a wish out
    // of "All my books" without a word: the status stays, the book page and
    // this list ask the same question about possession.
    final bookRepo = Provider.of<BookRepository>(context, listen: false);
    try {
      // Inside the try: a claimed book gets its copy here, and the FFI update
      // does not create one, so that failure must surface like a failed save.
      final claimed = await resolveOwnershipForStatusChange(
        context,
        book: book,
        newStatus: newStatus,
      );
      if (!mounted) return;
      await bookRepo.updateBook(book.id!, {
        'reading_status': newStatus,
        if (claimed) 'owned': true,
      });
      // Same reason as _onBookTap: the status was changed from a card in the
      // list, so the list must not jump back to the top under the reader.
      if (mounted) _fetchBooks(silent: true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              TranslationService.translate(context, 'error_save_failed'),
            ),
          ),
        );
      }
    }
  }

  ViewMode _getNextViewMode(ViewMode current) {
    final collectionsEnabled = context.read<ThemeProvider>().collectionsEnabled;
    switch (current) {
      case ViewMode.coverGrid:
        return collectionsEnabled
            ? ViewMode.groupedCollections
            : ViewMode.spineShelf;
      case ViewMode.groupedCollections:
        return ViewMode.spineShelf;
      case ViewMode.spineShelf:
        return ViewMode.list;
      case ViewMode.list:
        return ViewMode.coverGrid;
    }
  }

  IconData _getViewIcon(ViewMode mode) {
    switch (mode) {
      case ViewMode.coverGrid:
        return Icons.grid_view;
      case ViewMode.groupedCollections:
        return Icons.collections_bookmark;
      case ViewMode.spineShelf:
        return Icons.shelves;
      case ViewMode.list:
        return Icons.list;
    }
  }

  /// True when the library has no books and no filters are active.
  bool get _isZeroState =>
      _books.isEmpty &&
      !_isLoading &&
      _searchQuery.isEmpty &&
      _tagFilter == null &&
      _selectedStatus == null;

  /// Auto-collapse the recently-added carousel when the book list is scrolled,
  /// expand again when scrolled back to the top. Hysteresis thresholds avoid
  /// flicker at the transition.
  bool _handleBodyScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    final provider = context.read<ThemeProvider>();
    if (provider.carouselHiddenOwnLib) return false;
    final pixels = notification.metrics.pixels;
    if (pixels > 60) {
      provider.setCarouselCollapsedOwnLib(true);
    } else if (pixels <= 12) {
      provider.setCarouselCollapsedOwnLib(false);
    }
    return false;
  }

  Widget _buildBody() {
    // 1. Zero State: No books in the library at all (not just filtered out)
    if (_isZeroState) {
      return LayoutBuilder(
        builder: (context, constraints) => RefreshIndicator(
          onRefresh: _fetchBooks,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.only(left: 24, right: 24, bottom: 80),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).primaryColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.menu_book_rounded,
                        size: 64,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      TranslationService.translate(context, 'welcome_title'),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      TranslationService.translate(context, 'welcome_subtitle'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final router = GoRouter.of(context);
                        final isbn = await router.push<String>('/scan');
                        if (isbn != null && mounted) {
                          final result = await router.push(
                            '/books/add',
                            extra: {'isbn': isbn},
                          );
                          if (result == true && mounted) {
                            _fetchBooks();
                          }
                        }
                      },
                      icon: const Icon(Icons.qr_code_scanner),
                      label: Text(
                        TranslationService.translate(
                          context,
                          'scan_first_book',
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final result = await context.push('/search/external');
                        if (result == true) {
                          _fetchBooks();
                        }
                      },
                      icon: const Icon(Icons.travel_explore),
                      label: Text(
                        TranslationService.translate(
                          context,
                          'btn_search_book_online',
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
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

    // 2. No Results: Books exist but filters/search removed them
    if (_placeIsEmpty) return _buildPlaceEmpty();
    // Its heading says so. Still a scroll view, to carry the sub-shelves above.
    if (_placeHasNoOwnBooks) {
      return RefreshIndicator(
        onRefresh: _fetchBooks,
        child: ListView(physics: const AlwaysScrollableScrollPhysics()),
      );
    }

    // The overview reaches books the plain list leaves out (wishes, books
    // read elsewhere): a library of wishes only still has rows to show.
    final overviewHasRows = _showsOverview() && _overviewSections.isNotEmpty;
    if (_filteredBooks.isEmpty && !_isLoading && !overviewHasRows) {
      return RefreshIndicator(
        onRefresh: _fetchBooks,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // A shelf can be empty because it holds nothing, or because
                  // everything on it sits outside the possession view. The
                  // second case looks exactly like the first and is the one a
                  // reader cannot diagnose, so it gets its own wording and
                  // the switch that resolves it.
                  if (_shelfHiddenByOwnership > 0)
                    PremiumEmptyState(
                      // No `?? 'fallback'` here, unlike the block below:
                      // translate() returns a non-nullable String and falls
                      // back to the key itself, so those fallbacks are dead
                      // code the analyzer already flags. The three keys are
                      // in all eleven catalogues.
                      message: TranslationService.translate(
                        context,
                        'shelf_hidden_by_ownership',
                      ),
                      description: TranslationService.translate(
                        context,
                        'shelf_hidden_by_ownership_desc',
                      ).replaceAll('{count}', '$_shelfHiddenByOwnership'),
                      icon: Icons.visibility_off_outlined,
                      buttonLabel: TranslationService.translate(
                        context,
                        'show_all_ownership',
                      ),
                      onAction: () => setState(() {
                        _selectedOwnership = OwnershipScope.all;
                        // Remembered, so the shelf a reader asked to open
                        // stays open on the next launch (and every other
                        // shelf with it). "Ma bibliotheque" from the filter
                        // menu is what closes it again.
                        _ownershipPrefProvider?.setScope(OwnershipScope.all);
                        _filterBooks();
                      }),
                    )
                  else
                    PremiumEmptyState(
                      message: _currentShelf != null
                          ? (TranslationService.translate(
                                  context,
                                  'no_books_found',
                                ) ??
                                'This shelf is empty')
                          : (TranslationService.translate(
                                  context,
                                  'no_books_found',
                                ) ??
                                'No books found'),
                      description: _currentShelf != null
                          ? (TranslationService.translate(
                                  context,
                                  'shelf_empty_desc',
                                ) ??
                                'Add books to this shelf to organize your library.')
                          : (TranslationService.translate(
                                  context,
                                  'search_empty_desc',
                                ) ??
                                'Try adjusting your filters or search terms.'),
                      icon: _currentShelf != null
                          ? Icons.bookmark_border
                          : Icons.search_off,
                      buttonLabel: _currentShelf != null
                          ? (TranslationService.translate(
                                  context,
                                  'add_first_book_in_shelf',
                                ) ??
                                'Add my first book to this shelf')
                          : (_tagFilter != null ||
                                    _searchQuery.isNotEmpty ||
                                    _selectedStatus != null
                                ? (TranslationService.translate(
                                        context,
                                        'reset_filters',
                                      ) ??
                                      'Reset')
                                : null),
                      onAction: _currentShelf != null
                          ? _addBook
                          : (_tagFilter != null ||
                                    _searchQuery.isNotEmpty ||
                                    _selectedStatus != null
                                ? _resetFromEmptyResult
                                : null),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // One favorites lookup per screen build (ADR-064): the set comes from
    // the provider cache and each card checks membership in O(1).
    final favoriteIds = context.watch<FavoritesProvider>().favoriteIds;
    final coverExtent = context.select<ThemeProvider, double>(
      (t) => t.homeCoverExtent,
    );
    // Rebuilds when inventory statuses come or go: they turn the overview off.
    context.select<ThemeProvider, bool>((t) => t.inventoryStatusesEnabled);

    if (_showsOverview()) {
      return RefreshIndicator(
        onRefresh: _fetchBooks,
        child: BookCoverGrid(
          books: _filteredBooks,
          overviewSections: _overviewSections,
          onBookTap: _onBookTap,
          onStatusChanged: _onStatusChanged,
          // Evaluated on the FULL library, as below.
          showNewBadge: newBadgeIsInformative(_books),
          favoriteIds: favoriteIds,
          // No selection from the overview, as for its bar: a row shows a
          // part of the books, "select all" would take them all.
          coverSize: coverExtent,
          onSeeAllStatus: (status) => setState(() {
            _selectedStatus = status;
            _filterBooks();
          }),
        ),
      );
    }

    switch (_viewMode) {
      case ViewMode.coverGrid:
        return RefreshIndicator(
          onRefresh: _fetchBooks,
          child: BookCoverGrid(
            books: _filteredBooks,
            onBookTap: _onBookTap,
            onStatusChanged: _onStatusChanged,
            availabilityLabels: _availabilityLabels(context),
            // Evaluated on the FULL library: a filter or search isolating
            // fresh books is an all-new subset, and the band must survive.
            showNewBadge: newBadgeIsInformative(_books),
            favoriteIds: favoriteIds,
            selectedIds: _selectedIds,
            onBookLongPress: _isReordering ? null : _enterSelection,
            coverSize: coverExtent,
          ),
        );
      case ViewMode.spineShelf:
        return RefreshIndicator(
          onRefresh: _fetchBooks,
          child: BookshelfView(books: _filteredBooks, onBookTap: _onBookTap),
        );
      case ViewMode.list:
        return RefreshIndicator(
          onRefresh: _fetchBooks,
          child: _buildListView(),
        );
      case ViewMode.groupedCollections:
        if (_isLoadingGroups) {
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: () async {
            await _fetchBooks();
            await _fetchCollectionGroups();
          },
          child: CollectionGroupGrid(
            groups: _collectionGroups,
            onBookTap: _onBookTap,
            // Full-library rule, same reason as the plain covers grid above.
            showNewBadge: newBadgeIsInformative(_books),
            favoriteIds: favoriteIds,
            onBookLongPress: _enterSelection,
            coverSize: coverExtent,
          ),
        );
    }
  }

  Widget _buildListView() {
    if (_isReordering) {
      return ReorderableListView.builder(
        itemCount: _filteredBooks.length,
        padding: const EdgeInsets.all(16),
        onReorder: (oldIndex, newIndex) {
          setState(() {
            if (oldIndex < newIndex) {
              newIndex -= 1;
            }
            final Book item = _filteredBooks.removeAt(oldIndex);
            _filteredBooks.insert(newIndex, item);
          });
        },
        itemBuilder: (context, index) {
          final book = _filteredBooks[index];
          return Card(
            key: ValueKey(book.id ?? index), // Ensure stable key
            margin: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              contentPadding: const EdgeInsets.all(8),
              leading: book.coverUrl != null
                  ? Semantics(
                      image: true,
                      label: '${book.title}, ${book.author ?? ''}',
                      child: CachedNetworkImage(
                        imageUrl: book.coverUrl!,
                        width: 40,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => const Icon(Icons.book),
                      ),
                    )
                  : const ExcludeSemantics(
                      child: Icon(Icons.book, size: 40, color: Colors.grey),
                    ),
              title: Text(book.title),
              subtitle: Text(book.author ?? 'Unknown'),
              trailing: ReorderableDragStartListener(
                index: index,
                child: const Icon(Icons.drag_handle),
              ),
            ),
          );
        },
      );
    }

    final availabilityLabels = _availabilityLabels(context);
    return ListView.builder(
      itemCount: _filteredBooks.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final book = _filteredBooks[index];
        // Map lookup with a null ISBN just returns null (no badge).
        final availabilityLabel = availabilityLabels?[book.isbn];
        final card = PremiumBookCard(
          book: book,
          isHero: true,
          width: double.infinity,
          onStatusChanged: (status) => _onStatusChanged(book, status),
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: SelectableBookTile(
            selected: _selectedIds?.contains(book.id),
            semanticLabel: [
              book.title,
              if (book.author != null) book.author!,
            ].join(', '),
            onToggle: () => _toggleSelected(book),
            onLongPress: () => _enterSelection(book),
            child: availabilityLabel == null
                ? card
                : Stack(
                    children: [
                      card,
                      Positioned(
                        bottom: 8,
                        left: 8,
                        child: WishlistAvailabilityBadge(
                          label: availabilityLabel,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  /// Translated badge labels for the wanting filter, keyed by ISBN.
  /// Null outside the wanting filter or when no wish has a provider.
  Map<String, String>? _availabilityLabels(BuildContext context) {
    if (_selectedStatus != 'wanting' || _wishlistAvailability.isEmpty) {
      return null;
    }
    final template = TranslationService.translate(
      context,
      'wishlist_badge_available',
    );
    return _wishlistAvailability.map(
      (isbn, sources) =>
          MapEntry(isbn, template.replaceAll('{source}', sources.join(', '))),
    );
  }

  Future<void> _saveOrder() async {
    setState(() => _isLoading = true);
    final bookRepo = Provider.of<BookRepository>(context, listen: false);
    try {
      final ids = _filteredBooks.map((b) => b.id!).toList();
      await bookRepo.reorderBooks(ids);
      if (!mounted) return;

      // From now on this shelf, and this shelf alone, reads in the order
      // just saved. The books are fetched again so they carry their new
      // positions, and the sort honours them: what comes back is the order
      // the reader made. The global field and direction stay as they were.
      final follows = await _followShelfOrder(reload: false);
      if (!mounted) return;
      if (!follows) {
        // The positions are written, but the shelf could not be told to
        // follow them: saying "saved" would promise an order not shown.
        setState(() {
          _stopReordering();
          _isLoading = false;
        });
        // The list still shows the order dragged by hand: read it again,
        // in the order the sort pill now announces.
        await _fetchBooks(silent: true);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              TranslationService.translate(context, 'error_saving_order'),
            ),
          ),
        );
        return;
      }
      setState(_stopReordering);
      await _fetchBooks();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            TranslationService.translate(
              context,
              'shelf_order_saved_sort_hint',
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${TranslationService.translate(context, 'error_saving_order')}: $e',
          ),
        ),
      );
    }
  }

  // One-shot helper used in the shelf reorder flow to realphabetize the
  // current shelf (A-Z by author) as a starting point before the user saves
  // new shelf_position values. Intentionally unaffected by the global sort
  // preference: this is a shelf-reordering tool, not a view preference.
  void _autoSortByAuthor() {
    setState(() {
      _filteredBooks.sortWith(SortBy.author, SortDir.asc);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          TranslationService.translate(context, 'sorted_by_author_az'),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

/// Netflix-style hierarchical shelf navigation sheet
/// Shows breadcrumbs + category cards with drill-down support
class _ShelfNavigationSheet extends StatefulWidget {
  final List<Tag> tags;
  final Tag? currentShelf;
  final List<Tag> shelfPath;
  final void Function(Tag? tag, List<Tag> path) onShelfSelected;

  const _ShelfNavigationSheet({
    required this.tags,
    required this.currentShelf,
    required this.shelfPath,
    required this.onShelfSelected,
  });

  @override
  State<_ShelfNavigationSheet> createState() => _ShelfNavigationSheetState();
}

class _ShelfNavigationSheetState extends State<_ShelfNavigationSheet> {
  late List<Tag> _path;
  Tag? _currentLevel;

  @override
  void initState() {
    super.initState();
    _path = List.from(widget.shelfPath);
    _currentLevel = widget.currentShelf;
  }

  List<Tag> get _visibleTags {
    if (_currentLevel == null) {
      // Show root tags only
      final rootTags = Tag.getRootTags(widget.tags);
      // Debug: print all tags to see parentId values
      debugPrint('📚 All tags (${widget.tags.length}):');
      for (final t in widget.tags) {
        debugPrint('  - ${t.name} (id=${t.id}, parentId=${t.parentId})');
      }
      debugPrint(
        '📚 Root tags (${rootTags.length}): ${rootTags.map((t) => t.name).join(", ")}',
      );
      return rootTags;
    } else {
      // Show direct children of current level
      return Tag.getDirectChildren(_currentLevel!.id, widget.tags);
    }
  }

  void _drillDown(Tag tag) {
    setState(() {
      if (_currentLevel != null) {
        _path.add(_currentLevel!);
      }
      _currentLevel = tag;
    });
  }

  void _navigateToPath(int index) {
    setState(() {
      if (index < 0) {
        // Go to root
        _path.clear();
        _currentLevel = null;
      } else if (index < _path.length) {
        _currentLevel = _path[index];
        _path = _path.sublist(0, index);
      }
    });
  }

  void _selectCurrent() {
    widget.onShelfSelected(_currentLevel, _path);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final children = _visibleTags;
    final hasChildren = children.isNotEmpty;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title and clear button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    TranslationService.translate(context, 'filter_by_tag'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_currentLevel != null || widget.currentShelf != null)
                    TextButton.icon(
                      onPressed: () => widget.onShelfSelected(null, []),
                      icon: const Icon(Icons.clear, size: 18),
                      label: Text(
                        TranslationService.translate(context, 'clear') ??
                            'Clear',
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Breadcrumb navigation
              _buildBreadcrumbs(theme),
              const SizedBox(height: 16),

              // Current shelf info and select button
              if (_currentLevel != null) ...[
                _buildCurrentShelfCard(theme),
                const SizedBox(height: 16),
              ],

              // Sub-categories section
              if (hasChildren) ...[
                Text(
                  TranslationService.translate(context, 'sub_categories') ??
                      'Sub-categories',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // Category cards grid
              Expanded(
                child: hasChildren
                    ? GridView.builder(
                        controller: scrollController,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 1.8,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemCount: children.length,
                        itemBuilder: (context, index) {
                          return _buildCategoryCard(children[index], theme);
                        },
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.folder_open,
                              size: 48,
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              TranslationService.translate(
                                    context,
                                    'no_sub_shelves',
                                  ) ??
                                  'No sub-shelves',
                              style: TextStyle(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBreadcrumbs(ThemeData theme) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // Home / All shelves
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _navigateToPath(-1),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.home,
                    size: 18,
                    color: _currentLevel == null
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    TranslationService.translate(context, 'all_shelves') ??
                        'All Shelves',
                    style: TextStyle(
                      fontWeight: _currentLevel == null
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: _currentLevel == null
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Path segments
          for (int i = 0; i < _path.length; i++) ...[
            Icon(
              Icons.chevron_right,
              size: 20,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _navigateToPath(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  _path[i].name,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          ],

          // Current level
          if (_currentLevel != null) ...[
            Icon(
              Icons.chevron_right,
              size: 20,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                _currentLevel!.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The number a shelf card says, so that this sheet does not contradict it.
  int _booksOf(Tag tag) => aggregatedCountForScope(
    tag,
    widget.tags,
    resolveOwnershipScope(
      explicit: context.read<OwnershipPreferenceProvider>().scope,
      status: null,
    ),
  );

  Widget _buildCurrentShelfCard(ThemeData theme) {
    final aggregatedCount = _booksOf(_currentLevel!);

    return Card(
      elevation: 2,
      color: theme.colorScheme.primaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _selectCurrent,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.folder,
                  color: theme.colorScheme.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentLevel!.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (TranslationService.translate(
                                context,
                                'shelf_books_count',
                              ) ??
                              '%d books')
                          .replaceAll('%d', aggregatedCount.toString()),
                      style: TextStyle(
                        color: theme.colorScheme.onPrimaryContainer.withValues(
                          alpha: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _selectCurrent,
                icon: const Icon(Icons.filter_list, size: 18),
                label: Text(
                  TranslationService.translate(context, 'browse_shelf') ??
                      'Browse',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(Tag tag, ThemeData theme) {
    final hasChildren = Tag.getDirectChildren(tag.id, widget.tags).isNotEmpty;
    final aggregatedCount = _booksOf(tag);

    return Card(
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (hasChildren) {
            _drillDown(tag);
          } else {
            // No children, directly select
            widget.onShelfSelected(tag, [
              ..._path,
              if (_currentLevel != null) _currentLevel!,
            ]);
          }
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.surface,
                theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    hasChildren ? Icons.folder : Icons.label,
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
                  if (hasChildren)
                    Icon(
                      Icons.chevron_right,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                      size: 20,
                    ),
                ],
              ),
              const Spacer(),
              Text(
                tag.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                (TranslationService.translate(context, 'shelf_books_count') ??
                        '%d books')
                    .replaceAll('%d', aggregatedCount.toString()),
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
