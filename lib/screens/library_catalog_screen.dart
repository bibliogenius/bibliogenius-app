import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/avatar_config.dart';
import '../models/book.dart';
import '../models/contact_card.dart';
import '../models/hub_directory.dart';
import '../providers/hub_directory_provider.dart';
import '../services/api_service.dart';
import '../services/ffi_service.dart';
import '../services/translation_service.dart';
import '../src/rust/api/frb.dart' show FrbBook, FrbCatalogEntry;
import '../theme/app_design.dart';
import '../providers/theme_provider.dart';
import '../utils/app_constants.dart';
import '../utils/book_display.dart';
import '../utils/hub_borrow_request_display.dart';
import '../utils/publication_year.dart';
import '../utils/search_text.dart';
import '../widgets/cached_book_cover.dart';
import '../widgets/book_cover_card.dart';
import '../widgets/contact_actions_sheet.dart';
import '../widgets/genie_app_bar.dart';
import '../widgets/hub_location_label.dart';
import '../widgets/library_avatar.dart';
import '../widgets/borrow_request_sent_snack_bar.dart';
import '../widgets/online_services_consent_dialog.dart';

/// Displays a library's public catalog (list of ISBNs) fetched from the hub.
///
/// Only reachable for libraries the user actively follows (status = active).
/// Libraries with [requiresApproval] = true have encrypted catalogs on the hub;
/// the Rust layer handles decryption transparently via the shared follow key.
class LibraryCatalogScreen extends StatefulWidget {
  final String nodeId;

  /// Backend seam for widget tests; production uses the [FfiService]
  /// singleton.
  @visibleForTesting
  final FfiService? ffi;

  const LibraryCatalogScreen({super.key, required this.nodeId, this.ffi});

  @override
  State<LibraryCatalogScreen> createState() => _LibraryCatalogScreenState();
}

class _LibraryCatalogScreenState extends State<LibraryCatalogScreen> {
  late final FfiService _ffi = widget.ffi ?? FfiService();

  HubProfile? _profile;
  List<FrbCatalogEntry> _entries = [];
  bool _loading = true;
  String? _error;
  final Map<String, Map<String, String?>?> _lookupCache = {};
  Set<String> _localIsbns = {};

  /// Contact card of the followed library, decrypted in memory only
  /// (ADR-067). Empty when the owner shared nothing.
  ContactCard _contactCard = ContactCard.empty;

  /// True when this directory library is also a P2P-paired peer. Only then
  /// does the message offer something in return (ADR-067 D7).
  bool _isPairedPeer = false;
  String _searchQuery = '';
  bool _isSearching = false;
  final _searchController = TextEditingController();

  List<FrbCatalogEntry> get _filteredEntries {
    if (_searchQuery.isEmpty) return _entries;
    final q = foldForSearch(_searchQuery);
    return _entries.where((e) {
      return foldForSearch(e.title).contains(q) ||
          (e.author != null && foldForSearch(e.author!).contains(q)) ||
          e.isbn.contains(q);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    // Only show loading spinner on first load (no cached data yet)
    final isFirstLoad = _entries.isEmpty;
    if (isFirstLoad) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final profileFrb = await _ffi.hubDirectoryGetProfile(widget.nodeId);
      final entries = await _ffi.hubDirectoryGetCatalog(widget.nodeId);
      final localBooks = await _ffi.getBooks();

      if (!mounted) return;
      setState(() {
        _profile = profileFrb != null ? HubProfile.fromFrb(profileFrb) : null;
        // Sort: new entries first, then alphabetical by title
        _entries = entries
          ..sort((a, b) {
            final aNew = _isEntryNew(a);
            final bNew = _isEntryNew(b);
            if (aNew != bNew) return aNew ? -1 : 1;
            return a.title.compareTo(b.title);
          });
        _localIsbns = localBooks
            .where((b) => b.isbn != null && b.isbn!.isNotEmpty)
            .map((b) => b.isbn!)
            .toSet();
      });
      // Decrypt contact info if available on the follow relationship
      _decryptContact();
    } catch (e) {
      if (!mounted) return;
      // Only show error if we have no cached data to display
      if (_entries.isEmpty) {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Resolves pairing only once a reachable contact exists.
  ///
  /// The answer decides one sentence of a message that can only be sent when
  /// the library shared a channel, and it costs a round trip to the local
  /// backend. A library that shared nothing never pays for it.
  Future<void> _resolvePairing() async {
    if (!_contactCard.isActionable) return;
    final provider = context.read<HubDirectoryProvider>();
    final paired = await provider.isPairedPeer(widget.nodeId);
    if (mounted && paired) setState(() => _isPairedPeer = paired);
  }

  Future<void> _decryptContact() async {
    final provider = context.read<HubDirectoryProvider>();
    final card = await provider.loadContactCardFor(widget.nodeId);
    if (mounted && card != null) {
      setState(() => _contactCard = card);
      _resolvePairing();
    }
  }

  bool _isEntryNew(FrbCatalogEntry entry) {
    // Source of truth is the owner's `books.created_at`, broadcast in the
    // catalog payload. Every viewer agrees on what's "recent" because the
    // timestamp lives on the owner's side (not the local cache).
    final addedAt = entry.addedAt;
    if (addedAt == null) return false;
    final parsed = DateTime.tryParse(addedAt);
    if (parsed == null) return false;
    return DateTime.now().difference(parsed).inDays < AppConstants.newBadgeDays;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final title =
        _profile?.displayName ??
        TranslationService.translate(context, 'directory_catalog_title');

    return Scaffold(
      appBar: GenieAppBar(
        title: title,
        actions: [
          IconButton(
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
                  _searchQuery = '';
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppDesign.pageGradientForTheme(themeProvider.themeStyle),
        ),
        child: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: Text(
                  TranslationService.translate(context, 'action_retry'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Check follow status - catalog only visible to active followers
    final provider = context.watch<HubDirectoryProvider>();
    final followStatus = provider.followStatusFor(widget.nodeId);

    if (followStatus == 'pending') {
      return _PendingApprovalState(nodeId: widget.nodeId);
    }

    if (followStatus == null) {
      return _NotFollowingState(
        nodeId: widget.nodeId,
        requiresApproval: _profile?.requiresApproval ?? false,
      );
    }

    if (_entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.library_books_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                TranslationService.translate(
                  context,
                  'directory_catalog_empty',
                ),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final filtered = _filteredEntries;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_profile != null)
          _ProfileHeader(
            profile: _profile!,
            contactCard: _contactCard,
            reciprocal: _isPairedPeer,
          ),
        if (_isSearching)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: TranslationService.translate(
                  context,
                  'directory_catalog_search',
                ),
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        tooltip: TranslationService.translate(
                          context,
                          'action_clear',
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
        // Total count is shown as a badge in the profile header; avoid
        // duplicating it here. When searching, surface the filtered count
        // so the user knows how many entries matched.
        if (_searchQuery.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Text(
              '${filtered.length} ${TranslationService.translate(context, 'directory_catalog_search_results')}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 150,
                childAspectRatio: 0.65,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final entry = filtered[index];
                final book = _entryToBook(entry);
                final isNew = _isEntryNew(entry);
                final semanticLabel = BookDisplay.coverLabelOf(context, book);
                return Semantics(
                  button: true,
                  label: semanticLabel,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      BookCoverCard(
                        book: book,
                        // Same cache as the detail sheet below.
                        isPeerCover: true,
                        onTap: () => _showBookDetail(entry),
                      ),
                      if (isNew)
                        Positioned(top: 8, left: -4, child: _NewRibbon()),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  /// Minimal [Book] wrapper around a hub catalog entry so shared cover
  /// widgets (default fallback, cached cover) can render directly without
  /// reimplementing cover logic on this screen.
  Book _entryToBook(FrbCatalogEntry entry) {
    return Book(
      // Title kept verbatim: the ISBN / placeholder fallback for title-less
      // books belongs to the display layer (BookDisplay), which every
      // renderer of this Book already goes through.
      title: entry.title,
      isbn: entry.isbn,
      author: entry.author,
      coverUrl: entry.coverUrl,
      addedAt: entry.addedAt != null ? DateTime.tryParse(entry.addedAt!) : null,
    );
  }

  void _showBookDetail(FrbCatalogEntry entry) {
    final lang = Localizations.localeOf(context).languageCode;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _BookDetailSheet(
        entry: entry,
        lookupCache: _lookupCache,
        localIsbns: _localIsbns,
        ffi: _ffi,
        lang: lang,
        onAdded: (isbn) => setState(() => _localIsbns.add(isbn)),
        lenderNodeId: widget.nodeId,
        allowBorrowing: _profile?.allowBorrowing ?? false,
        contactCard: _contactCard,
        libraryName: _profile?.displayName ?? '',
        reciprocal: _isPairedPeer,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Book detail bottom sheet (enrichment via ISBN lookup)
// ---------------------------------------------------------------------------

class _BookDetailSheet extends StatefulWidget {
  final FrbCatalogEntry entry;
  final Map<String, Map<String, String?>?> lookupCache;
  final Set<String> localIsbns;
  final FfiService ffi;
  final String lang;
  final ValueChanged<String> onAdded;
  final String lenderNodeId;
  final bool allowBorrowing;

  /// Contact card of the library being browsed, so the sheet can offer the
  /// same Contact action as the peer book sheet (ADR-067 D5).
  final ContactCard contactCard;

  /// Name of the library being browsed, given to the screen reader with the
  /// Contact action and to the channel sheet's title.
  final String libraryName;

  /// True when the library being browsed is also a paired peer.
  final bool reciprocal;

  const _BookDetailSheet({
    required this.entry,
    required this.lookupCache,
    required this.localIsbns,
    required this.ffi,
    required this.lang,
    required this.onAdded,
    required this.lenderNodeId,
    required this.allowBorrowing,
    required this.contactCard,
    required this.libraryName,
    required this.reciprocal,
  });

  @override
  State<_BookDetailSheet> createState() => _BookDetailSheetState();
}

class _BookDetailSheetState extends State<_BookDetailSheet> {
  Map<String, String?>? _meta;
  bool _loading = true;
  bool _adding = false;
  bool _borrowing = false;

  @override
  void initState() {
    super.initState();
    // A book without an ISBN arrives with an empty one. There is nothing to
    // look up: an empty query can come back with an unrelated book, and its
    // answer, cached under the shared empty key, would then stand in for
    // every other ISBN-less book of this catalog. The entry's own data is
    // all the sheet has to show.
    if (widget.entry.isbn.trim().isEmpty) {
      _loading = false;
      return;
    }
    if (widget.lookupCache.containsKey(widget.entry.isbn)) {
      _meta = widget.lookupCache[widget.entry.isbn];
      _loading = false;
    } else {
      _loadMetadata();
    }
  }

  Future<void> _loadMetadata() async {
    final result = await widget.ffi.lookupBookMetadata(
      widget.entry.isbn,
      lang: widget.lang,
    );
    widget.lookupCache[widget.entry.isbn] = result;
    if (mounted) {
      setState(() {
        _meta = result;
        _loading = false;
      });
    }
  }

  Future<void> _addToLibrary() async {
    setState(() => _adding = true);
    try {
      final metaTitle = _meta?['title'];
      final metaAuthor = _meta?['author'];
      final yearStr = _meta?['publication_year'];

      final title = (metaTitle != null && metaTitle.isNotEmpty)
          ? metaTitle
          : (widget.entry.title.isNotEmpty
                ? widget.entry.title
                : widget.entry.isbn);
      final author = (metaAuthor != null && metaAuthor.isNotEmpty)
          ? metaAuthor
          : widget.entry.author;

      await widget.ffi.createBook(
        FrbBook(
          title: title,
          author: author,
          isbn: widget.entry.isbn,
          summary: _meta?['summary'],
          publisher: _meta?['publisher'],
          publicationYear: parsePublicationYear(yearStr),
          coverUrl: _meta?['cover_url'],
          pageCount: int.tryParse(_meta?['page_count'] ?? ''),
          owned: true,
          private: false,
        ),
      );

      widget.onAdded(widget.entry.isbn);

      if (mounted) {
        final successMsg = TranslationService.translate(
          context,
          'catalog_added_success',
        );
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger.showSnackBar(SnackBar(content: Text(successMsg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
        setState(() => _adding = false);
      }
    }
  }

  Future<void> _requestBorrow() async {
    setState(() => _borrowing = true);
    try {
      final provider = context.read<HubDirectoryProvider>();
      final title = _meta?['title'] ?? widget.entry.title;
      // A paired peer is asked through the peer loan flow, which records the
      // loan on both devices once accepted. The hub request (ADR-018) only
      // changes a status there, so it is kept for libraries that are not.
      final peerUrl = await provider.pairedPeerUrl(widget.lenderNodeId);
      if (!mounted) return;
      if (peerUrl != null) {
        await _requestBorrowFromPeer(peerUrl, title);
        return;
      }
      await provider.createBorrowRequest(
        widget.lenderNodeId,
        widget.entry.isbn,
        title,
      );
      if (mounted) {
        Navigator.of(context).pop();
        showBorrowRequestSentSnackBar(context, lenderIsPairedPeer: false);
      }
    } catch (e) {
      if (mounted) {
        // The duplicate and the per-library bound have their own message
        // (ADR-076 D4); anything else keeps the raw error.
        final errorKey = hubBorrowErrorKey(e);
        final message = errorKey != null
            ? TranslationService.translate(context, errorKey)
            : '${TranslationService.translate(context, 'error_sending_request')}: $e';
        final errorColor = Theme.of(context).colorScheme.error;
        final messenger = ScaffoldMessenger.of(context);
        // The sheet covers the page that shows the message: it closes first.
        Navigator.of(context).pop();
        messenger.showSnackBar(
          SnackBar(content: Text(message), backgroundColor: errorColor),
        );
      }
    }
  }

  /// Sends the request to a paired peer and reports its answer, the way the
  /// peer's own book list does. Throws when the request could not be sent.
  Future<void> _requestBorrowFromPeer(String peerUrl, String title) async {
    final response = await context.read<ApiService>().requestBookByUrl(
      peerUrl,
      widget.entry.isbn,
      title,
    );
    if (!mounted) return;
    final data = response.data;
    final status = data is Map ? data['status'] : null;
    // 409: already requested from this peer, or currently lent to it.
    final refusalKey = response.statusCode == 409
        ? 'borrow_on_loan'
        : status == 'rejected'
        ? 'borrow_request_rejected_no_copy'
        : null;
    // An answer that ends the request closes the sheet first: it covers the
    // page that shows the message.
    final messageKey =
        refusalKey ?? (status == 'accepted' ? 'borrow_request_accepted' : null);
    if (messageKey != null) {
      final message = TranslationService.translate(context, messageKey);
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    Navigator.of(context).pop();
    showBorrowRequestSentSnackBar(context, lenderIsPairedPeer: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // An empty ISBN names no book: once one ISBN-less book is added, matching
    // on it would mark every other ISBN-less book as already held.
    final isLocal =
        widget.entry.isbn.trim().isNotEmpty &&
        widget.localIsbns.contains(widget.entry.isbn);
    // The owner's published cover first, as on the grid tile: the owner is
    // the authority on their covers (see CoverUrlResolver.resolveForPeer).
    // The looked-up one only fills in when they published none.
    final ownerCover = widget.entry.coverUrl;
    final coverUrl = (ownerCover != null && ownerCover.isNotEmpty)
        ? ownerCover
        : _meta?['cover_url'];
    final summary = _meta?['summary'];
    final publisher = _meta?['publisher'];
    final year = _meta?['publication_year'];
    final metaTitle = _meta?['title'];
    final title = (metaTitle != null && metaTitle.isNotEmpty)
        ? metaTitle
        : BookDisplay.titleFor(
            context,
            title: widget.entry.title,
            isbn: widget.entry.isbn,
          );
    final author = _meta?['author'] ?? widget.entry.author;
    final closeLabel = TranslationService.translate(context, 'close');

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            children: [
              // Pinned header: drag handle + close button (always visible)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: closeLabel,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
              ),
              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 120,
                            height: 180,
                            child: _loading
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : coverUrl != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    // Through the cover widget: the
                                    // owner's cover may be encrypted on
                                    // the hub (ADR-077).
                                    child: CachedBookCover(
                                      imageUrl: coverUrl,
                                      fit: BoxFit.cover,
                                      isPeerCover: true,
                                      semanticLabel:
                                          BookDisplay.resolveCoverLabel(
                                            title: title,
                                            author: author,
                                          ),
                                      placeholder: const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                      errorWidget: _buildPlaceholderCover(
                                        context,
                                      ),
                                    ),
                                  )
                                : _buildPlaceholderCover(context),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (author != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    author,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                                if (publisher != null || year != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    [
                                      publisher,
                                      year,
                                    ].whereType<String>().join(' - '),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 4),
                                Text(
                                  'ISBN: ${widget.entry.isbn}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontFamily: 'monospace',
                                    color: Colors.grey[500],
                                  ),
                                ),
                                if (_loading) ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          TranslationService.translate(
                                            context,
                                            'catalog_loading_details',
                                          ),
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (!_loading &&
                          summary != null &&
                          summary.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(summary, style: theme.textTheme.bodyMedium),
                      ],
                      if (!_loading && _meta == null) ...[
                        const SizedBox(height: 12),
                        Text(
                          TranslationService.translate(
                            context,
                            'catalog_details_unavailable',
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // Pinned bottom action bar: CTAs always reachable
              Material(
                elevation: 8,
                color: theme.colorScheme.surface,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: isLocal
                              ? FilledButton.tonal(
                                  onPressed: null,
                                  child: Text(
                                    TranslationService.translate(
                                      context,
                                      'catalog_already_in_library',
                                    ),
                                  ),
                                )
                              : FilledButton.icon(
                                  onPressed: _adding ? null : _addToLibrary,
                                  icon: _adding
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.add),
                                  label: Text(
                                    TranslationService.translate(
                                      context,
                                      'catalog_add_to_library',
                                    ),
                                  ),
                                ),
                        ),
                        if (!isLocal &&
                            widget.allowBorrowing &&
                            context.watch<ThemeProvider>().canBorrowBooks)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _borrowing ? null : _requestBorrow,
                                icon: _borrowing
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.swap_horiz),
                                label: Text(
                                  TranslationService.translate(
                                    context,
                                    'request_to_borrow',
                                  ),
                                ),
                              ),
                            ),
                          ),
                        // Contacting the owner is a relationship affordance,
                        // not a loan one: it does not follow the borrowing
                        // gates, only the borrow button in position
                        // (ADR-067 D5). Absent when the library shared no
                        // reachable channel, never disabled.
                        if (widget.contactCard.isActionable)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: SizedBox(
                              width: double.infinity,
                              child: ContactCtaButton(
                                libraryName: widget.libraryName,
                                onPressed: () => showContactActionsSheet(
                                  context,
                                  card: widget.contactCard,
                                  libraryName: widget.libraryName,
                                  bookTitle:
                                      _meta?['title'] ?? widget.entry.title,
                                  bookAuthor: _meta?['author'],
                                  reciprocal: widget.reciprocal,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlaceholderCover(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Icon(Icons.menu_book, size: 40, color: Colors.grey[400]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Profile header strip
// ---------------------------------------------------------------------------

class _ProfileHeader extends StatelessWidget {
  final HubProfile profile;
  final ContactCard contactCard;
  final bool reciprocal;

  const _ProfileHeader({
    required this.profile,
    this.contactCard = ContactCard.empty,
    this.reciprocal = false,
  });

  bool get _hasContactSection =>
      (profile.website != null && profile.website!.isNotEmpty) ||
      contactCard.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final onContainer = cs.onPrimaryContainer;
    final onContainerMuted = onContainer.withValues(alpha: 0.7);

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // -- Identity row --
          Row(
            children: [
              LibraryAvatar(
                config: AvatarConfig.tryParse(profile.avatarConfig),
                name: profile.displayName,
                radius: 22,
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.displayName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: onContainer,
                      ),
                    ),
                    if (profile.locationCountry != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: HubLocationLabel(
                          country: profile.locationCountry,
                          cityId: profile.locationCityId,
                          style: TextStyle(
                            fontSize: 12,
                            color: onContainerMuted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Text(
                      '${profile.bookCount}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: onContainer,
                      ),
                    ),
                    Text(
                      TranslationService.translate(context, 'directory_books'),
                      style: TextStyle(fontSize: 11, color: onContainerMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // -- Contact section --
          if (_hasContactSection) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Divider(
                height: 1,
                color: onContainer.withValues(alpha: 0.15),
              ),
            ),
            if (profile.website != null && profile.website!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _WebsiteLink(
                  url: profile.website!,
                  color: onContainerMuted,
                ),
              ),
            // Contact: the button stands alone, as on the borrow card. The
            // channel is named inside the sheet it opens, so the header stays
            // an identity card rather than a contact listing.
            if (contactCard.isActionable)
              ContactHeaderButton(
                card: contactCard,
                libraryName: profile.displayName,
                reciprocal: reciprocal,
              )
            // A note opens no channel: it stays information, lock included.
            else if (contactCard.note.isNotEmpty)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.lock_outlined,
                      size: 14,
                      color: onContainerMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      contactCard.note,
                      style: TextStyle(fontSize: 13, color: onContainer),
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Website link (validated, clickable)
// ---------------------------------------------------------------------------

class _WebsiteLink extends StatelessWidget {
  final String url;
  final Color color;

  const _WebsiteLink({required this.url, required this.color});

  /// Normalizes and validates the URL. Returns a safe https/http URI or null.
  static Uri? _safeUri(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return null;
    // Auto-prepend https if missing scheme
    if (!s.startsWith('http://') && !s.startsWith('https://')) {
      s = 'https://$s';
    }
    final uri = Uri.tryParse(s);
    if (uri == null) return null;
    // Only allow http/https schemes
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    // Must have a host with a dot (basic domain validation)
    if (!uri.host.contains('.')) return null;
    return uri;
  }

  @override
  Widget build(BuildContext context) {
    final uri = _safeUri(url);
    if (uri == null) return const SizedBox.shrink();

    final display = uri.toString();

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => launchUrl(uri, mode: LaunchMode.externalApplication),
        child: Row(
          children: [
            Icon(Icons.language, size: 14, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                display,
                style: TextStyle(fontSize: 12, color: color),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// States when catalog is not yet accessible
// ---------------------------------------------------------------------------

class _PendingApprovalState extends StatelessWidget {
  final String nodeId;

  const _PendingApprovalState({required this.nodeId});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.hourglass_top, size: 64, color: Colors.orange[400]),
            const SizedBox(height: 16),
            Text(
              TranslationService.translate(
                context,
                'directory_catalog_pending',
              ),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotFollowingState extends StatelessWidget {
  final String nodeId;
  final bool requiresApproval;

  const _NotFollowingState({
    required this.nodeId,
    required this.requiresApproval,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.read<HubDirectoryProvider>();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              TranslationService.translate(
                context,
                'directory_catalog_not_following',
              ),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () async {
                // Following registers this library on the hub: the
                // question comes first (ADR-073 D2).
                if (!await confirmOnlineServices(context)) return;
                final ok = await provider.follow(nodeId);
                if (!context.mounted) return;
                if (!ok || provider.actionError != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        TranslationService.translate(
                          context,
                          'directory_follow_error',
                        ),
                      ),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                  return;
                }
                // Success: surface explicit confirmation. With approval,
                // the catalog body will swap to the pending state as the
                // refreshed follows list arrives — the snackbar bridges
                // the gap so the user knows their tap landed.
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      TranslationService.translate(
                        context,
                        requiresApproval
                            ? 'directory_follow_request_sent'
                            : 'directory_follow_success',
                      ),
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: Text(
                requiresApproval
                    ? TranslationService.translate(context, 'directory_request')
                    : TranslationService.translate(context, 'directory_follow'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paper-band "NEW" overlay displayed in the top-left corner of a catalog
/// cover tile. Kept in-file because it is specific to this grid's layout.
class _NewRibbon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFC62828), // deep red, matches BookSpine band
        borderRadius: BorderRadius.circular(3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            offset: const Offset(0, 1),
            blurRadius: 2,
          ),
        ],
      ),
      child: Text(
        TranslationService.translate(context, 'badge_new').toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          height: 1,
        ),
      ),
    );
  }
}
