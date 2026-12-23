import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';

import '../data/repositories/book_repository.dart';
import '../utils/cover_camera_helper.dart';
import '../widgets/cover_scan_tips_dialog.dart';
import '../widgets/web_cover_dialog.dart';
import '../data/repositories/collection_repository.dart';
import '../data/repositories/copy_repository.dart';
import '../services/api_service.dart';
import '../services/recent_shelves_store.dart';
import '../services/translation_service.dart';
import '../services/web_cover_service.dart';
import '../services/sync_service.dart';
import '../providers/book_completion_provider.dart';
import '../providers/book_refresh_notifier.dart';
import '../providers/flash_message_provider.dart';
import '../providers/hub_directory_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/book_status.dart';
import '../models/book.dart';

import '../services/search_cache.dart';
import '../widgets/plus_one_animation.dart';
import '../services/milestone_celebration.dart';
import '../widgets/cached_book_cover.dart';
import '../widgets/collection_selector.dart';
import '../widgets/genre_chips_selector.dart';
import '../widgets/hierarchical_tag_selector.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/edition_picker_sheet.dart';
import '../widgets/publisher_field.dart';
import '../models/collection.dart';
import '../utils/isbn_validator.dart';
import '../widgets/app_snack_bar.dart';

class AddBookScreen extends StatefulWidget {
  /// Whether a lookup may write over [current]: nothing is there, or only
  /// what a source put there for a previous ISBN.
  @visibleForTesting
  static bool lookupMayReplace(String current, String? lastWrittenBySource) =>
      current.isEmpty || current == lastWrittenBySource;

  final String? isbn;
  final String? preSelectedCollectionId;
  final String? preSelectedCollectionName;
  final String? preSelectedShelfId;
  final String? preSelectedShelfName;

  const AddBookScreen({
    super.key,
    this.isbn,
    this.preSelectedCollectionId,
    this.preSelectedCollectionName,
    this.preSelectedShelfId,
    this.preSelectedShelfName,
  });

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();

  final _searchCache = SearchCache();
  final _titleController = TextEditingController();
  final _publisherController = TextEditingController();
  final _publicationYearController = TextEditingController();
  final _isbnController = TextEditingController();
  final _summaryController = TextEditingController();
  final _pageCountController = TextEditingController();
  final _priceController = TextEditingController(); // For Bookseller profile
  final _authorController = TextEditingController();
  String? _readingStatus; // Initialized in didChangeDependencies
  String? _coverUrl;
  String? _tempCoverPath;

  /// The cover taken from a web page, while it is still the temp cover: its
  /// address is recorded once the file gets the new book's id.
  WebCoverPick? _webCover;
  List<dynamic>? _authorsData;
  bool _isFetchingDetails = false;

  /// A source answered about the current ISBN: the form's lookup found the
  /// book, or a title suggestion carried it. Without that (no network, or a
  /// book no source knows) nothing says a later search will bring a summary.
  bool _isbnKnownToSources = false;
  bool _isSaving = false;
  bool _isAutocompleteFetching = false;
  bool _skipAutocomplete =
      false; // Suppress autocomplete when title is set programmatically
  String? _lastLookedUpIsbn; // Prevent duplicate lookups
  // True once an ISBN lookup has filled the form: the book is identified by
  // that ISBN, so editing the title is a correction, not a search. The title
  // autocomplete stays off, since picking one of its editions would replace
  // the scanned ISBN, publisher, year and cover with that edition's.
  bool _isbnResolved = false;
  String? _lastChecksumWarningIsbn; // Prevent repeated checksum warnings

  // What the last ISBN lookup wrote in each field, and for which ISBN. A
  // field still holding that value describes that ISBN, so a lookup of
  // another one replaces or empties it; anything else was typed, corrected by
  // hand or chosen among the title suggestions, and is never overwritten.
  final Map<TextEditingController, String> _sourceFilled = {};
  List<String> _sourceAuthors = const [];
  String? _sourceCoverUrl;
  String? _sourceIsbn;
  final List<String> _selectedTags = [];
  List<Collection> _selectedCollections = [];
  final List<String> _authors = []; // Multiple authors support
  Book? _duplicateBook; // Existing book with same ISBN
  bool _isDuplicate = false;
  bool _isAddingCopy = false; // Guard against double-tap on "Add copy"
  final FocusNode _titleFocusNode = FocusNode();
  final FocusNode _authorFocusNode = FocusNode();
  List<String> _allAuthors = []; // For autocomplete
  final List<String> _selectedDigitalFormats = ['paper']; // Default to paper
  bool _isOwned = true; // Ownership status
  bool _private = false; // Whether this book is hidden from network peers
  Timer? _debounce;
  Timer? _isbnDebounce;

  @override
  void initState() {
    super.initState();
    _authorFocusNode.addListener(_onAuthorFocusChange);
    if (widget.isbn != null) {
      _isbnController.text = widget.isbn!;
      _fetchBookDetails(widget.isbn!);
    }
    _isbnController.addListener(_onIsbnChanged);

    // Pre-select shelf/tag
    if (widget.preSelectedShelfId != null) {
      _selectedTags.add(widget.preSelectedShelfId!);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAuthors();
      _loadPreSelectedCollection();
    });
  }

  Future<void> _loadPreSelectedCollection() async {
    if (widget.preSelectedCollectionId == null) return;
    try {
      final collectionRepo = Provider.of<CollectionRepository>(
        context,
        listen: false,
      );
      final collections = await collectionRepo.getCollections();
      try {
        final collection = collections.firstWhere(
          (c) => c.id.toString() == widget.preSelectedCollectionId.toString(),
        );
        if (mounted) {
          setState(() {
            if (!_selectedCollections.any(
              (c) => c.id.toString() == collection.id.toString(),
            )) {
              _selectedCollections.add(collection);
            }
          });
        }
      } catch (_) {
        // Collection not found
      }
    } catch (e) {
      debugPrint('Error loading pre-selected collection: $e');
    }
  }

  String _buildTitle(BuildContext context) {
    final destination =
        widget.preSelectedCollectionName ?? widget.preSelectedShelfName;
    if (destination != null) {
      final addTo = TranslationService.translate(context, 'add_book_to_title');
      return '$addTo $destination';
    }
    return TranslationService.translate(context, 'add_book_title');
  }

  Future<void> _loadAuthors() async {
    try {
      final bookRepo = Provider.of<BookRepository>(context, listen: false);
      final authors = await bookRepo.getAllAuthors();
      if (mounted) {
        setState(() {
          _allAuthors = authors;
        });
      }
    } catch (e) {
      debugPrint('Error loading authors for autocomplete: $e');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize _readingStatus with the default for the current status mode
    // (none with inventory statuses on, `to_read` for personal reading).
    if (_readingStatus == null) {
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      _readingStatus = getDefaultStatus(themeProvider.inventoryStatusesEnabled);
    }
  }

  @override
  void dispose() {
    CoverCameraHelper.cleanupTempCover(_tempCoverPath);
    _debounce?.cancel();
    _isbnDebounce?.cancel();
    _isbnController.removeListener(_onIsbnChanged);
    _titleController.dispose();
    _authorController.dispose();
    _publisherController.dispose();
    _publicationYearController.dispose();
    _isbnController.dispose();
    _summaryController.dispose();
    _pageCountController.dispose();
    _priceController.dispose();
    _titleFocusNode.dispose();
    _authorFocusNode.dispose();
    super.dispose();
  }

  String _prevIsbnText = '';

  void _onIsbnChanged() {
    if (!mounted || _isSaving) return;
    // Skip selection-only changes (e.g. field focus without typing)
    final currentText = _isbnController.text;
    if (currentText == _prevIsbnText) return;
    _prevIsbnText = currentText;

    final isbn = _normalizedIsbn(currentText);

    // Reset last lookup if ISBN changed significantly (not just adding digits)
    if (_lastLookedUpIsbn != null && !isbn.startsWith(_lastLookedUpIsbn!)) {
      _lastLookedUpIsbn = null;
      _isbnResolved = false;
    }

    // Lookup when ISBN reaches valid length (10 or 13), not currently fetching,
    // and not already looked up. Debounce to let the user finish typing
    // (e.g. typing a 13-digit ISBN shouldn't trigger at 10 digits).
    if ((isbn.length == 10 || isbn.length == 13) &&
        !_isFetchingDetails &&
        isbn != _lastLookedUpIsbn) {
      _isbnDebounce?.cancel();
      _isbnDebounce = Timer(const Duration(milliseconds: 800), () {
        if (!mounted || _isSaving) return;
        final current = _normalizedIsbn(_isbnController.text);
        // Re-check: user may have kept typing during the debounce
        if (current != isbn) return;
        if (!IsbnValidator.isValid(isbn) && isbn != _lastChecksumWarningIsbn) {
          _lastChecksumWarningIsbn = isbn;
          AppSnackBar.info(
            context,
            TranslationService.translate(context, 'isbn_checksum_warning'),
          );
        }
        _fetchBookDetails(isbn);
      });
    }
  }

  /// True when the form can honestly say "save now, the summary will be
  /// added if one exists": the book has an ISBN the engine can ask the slow
  /// sources about once it is saved (ADR-040), the form's own lookup is over,
  /// and the summary is still empty. Not on a duplicate, which is not saved,
  /// nor when no source answered: offline, nothing will be asked either.
  bool get _summaryWillBeLookedFor {
    if (_isFetchingDetails || _isDuplicate || !_isbnKnownToSources) return false;
    if (_summaryController.text.trim().isNotEmpty) return false;
    final isbn = _normalizedIsbn(_isbnController.text);
    return isbn.isNotEmpty && isbn == _lastLookedUpIsbn;
  }

  /// The ISBN field's text as the lookup sees it: no dashes, no spaces.
  static String _normalizedIsbn(String text) =>
      IsbnValidator.clean(text).replaceAll(RegExp(r'[^0-9X]'), '');

  /// Opens the scanner and puts the ISBN it hands back in the ISBN field.
  /// The field's listener then looks it up, as for a typed ISBN.
  Future<void> _scanIsbn() async {
    final result = await context.push<String>('/scan');
    if (!mounted || result == null || result.isEmpty) return;
    // Compared as the lookup sees them: the same ISBN typed with dashes is
    // not looked up again, so its duplicate warning must stay.
    if (_normalizedIsbn(result) != _normalizedIsbn(_isbnController.text)) {
      // The lookup waits for the field's debounce: drop the previous book's
      // duplicate warning now rather than show it next to the new ISBN.
      setState(() {
        _duplicateBook = null;
        _isDuplicate = false;
      });
    }
    _isbnController.text = result;
  }

  /// Writes a looked-up [value] in a field unless the user typed their own.
  /// Returns whether the field was written.
  bool _fillFromLookup(TextEditingController controller, String? value) {
    if (!AddBookScreen.lookupMayReplace(controller.text, _sourceFilled[controller])) {
      return false;
    }
    final text = value ?? '';
    if (controller.text != text) {
      if (controller == _titleController) _skipAutocomplete = true;
      controller.text = text;
    }
    _sourceFilled[controller] = text;
    return true;
  }

  bool get _authorsReplaceableByLookup =>
      _authorController.text.trim().isEmpty &&
      (_authors.isEmpty || listEquals(_authors, _sourceAuthors));

  static String _isbnDigits(String isbn) =>
      isbn.replaceAll(RegExp(r'[^0-9Xx]'), '').toUpperCase();

  /// Empties what a lookup filled for another ISBN, when [isbn] is found
  /// nowhere or could not be looked up: those values would otherwise be saved
  /// under an ISBN they do not describe. A lookup failing again for the ISBN
  /// the form already describes (no network) leaves it alone.
  void _dropPreviousLookup(String isbn) {
    if (_sourceIsbn == null || _sourceIsbn == _isbnDigits(isbn)) return;
    _sourceIsbn = null;
    for (final controller in [
      _titleController,
      _publisherController,
      _publicationYearController,
      _summaryController,
      _pageCountController,
    ]) {
      _fillFromLookup(controller, '');
    }
    if (_authorsReplaceableByLookup && _authors.isNotEmpty) {
      _authors.clear();
      _authorsData = null;
    }
    _sourceAuthors = const [];
    if (_coverUrl != null && _coverUrl == _sourceCoverUrl) _coverUrl = null;
    _sourceCoverUrl = null;
  }

  /// A title suggestion is the user's own choice: what it wrote is no longer
  /// a lookup's to replace or empty.
  void _forgetLookup() {
    _sourceFilled.clear();
    _sourceAuthors = const [];
    _sourceCoverUrl = null;
    _sourceIsbn = null;
  }

  Future<void> _fetchBookDetails(String isbn) async {
    _lastLookedUpIsbn = isbn; // Prevent duplicate lookups
    if (!mounted) return;
    setState(() {
      _isFetchingDetails = true;
      _isbnKnownToSources = false;
    });
    try {
      // Check if this ISBN already exists in library
      final bookRepo = Provider.of<BookRepository>(context, listen: false);
      final api = Provider.of<ApiService>(context, listen: false);
      final existingBook = await bookRepo.findBookByIsbn(isbn);
      if (!mounted) return;
      if (existingBook != null) {
        setState(() {
          _duplicateBook = existingBook;
          _isDuplicate = true;
          _isFetchingDetails = false;
        });
        return; // Don't fetch external details, show warning instead
      }

      // Reset duplicate state if ISBN changed
      setState(() {
        _duplicateBook = null;
        _isDuplicate = false;
      });

      // Use backend (Inventaire with OpenLibrary cover enrichment).
      // Pass the user's reading languages so the summary comes back in a
      // coherent language (ADR-040); locale stays as a fallback.
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      final bookData = await api.lookupBook(
        isbn,
        locale: Localizations.localeOf(context),
        languages: themeProvider.userLanguages,
      );

      if (bookData != null && mounted) {
        setState(() {
          _isbnKnownToSources = true;
          _sourceIsbn = _isbnDigits(isbn);
          // A record without a title has not identified the book: keep the
          // title search available in that case.
          _isbnResolved = (bookData['title'] as String?)?.isNotEmpty == true;
          _fillFromLookup(_titleController, bookData['title'] as String?);

          // Handle authors - only if user hasn't entered any
          final authorsReplaced = _authorsReplaceableByLookup;
          if (authorsReplaced) {
            _authors.clear();
            // Helper to check if author is a placeholder value
            bool isPlaceholderAuthor(String author) {
              final lower = author.toLowerCase().trim();
              return lower == 'unknown author' ||
                  lower == 'auteur inconnu' ||
                  lower == 'autor desconocido' ||
                  lower == 'unbekannter autor' ||
                  lower == 'unknown' ||
                  lower == 'inconnu' ||
                  lower.isEmpty;
            }

            if (bookData['authors'] != null && bookData['authors'] is List) {
              // Handle each author - split if contains comma
              for (final author in bookData['authors']) {
                if (author is String && author.contains(',')) {
                  // Split comma-separated authors into individual entries
                  _authors.addAll(
                    author
                        .split(',')
                        .map((a) => a.trim())
                        .where((a) => a.isNotEmpty && !isPlaceholderAuthor(a)),
                  );
                } else {
                  final authorStr = author.toString().trim();
                  if (!isPlaceholderAuthor(authorStr)) {
                    _authors.add(authorStr);
                  }
                }
              }
            } else if (bookData['author'] != null) {
              final authorStr = bookData['author'].toString();
              if (authorStr.contains(',')) {
                // Split comma-separated authors into individual entries
                _authors.addAll(
                  authorStr
                      .split(',')
                      .map((a) => a.trim())
                      .where((a) => a.isNotEmpty && !isPlaceholderAuthor(a)),
                );
              } else {
                final trimmed = authorStr.trim();
                if (!isPlaceholderAuthor(trimmed)) {
                  _authors.add(trimmed);
                }
              }
            }
          }

          if (authorsReplaced) _sourceAuthors = List.of(_authors);

          _fillFromLookup(
            _publisherController,
            bookData['publisher'] as String?,
          );
          _fillFromLookup(
            _publicationYearController,
            bookData['year']?.toString(),
          );
          _fillFromLookup(_summaryController, bookData['summary'] as String?);
          _fillFromLookup(
            _pageCountController,
            bookData['page_count']?.toString(),
          );
          if (_coverUrl == null || _coverUrl == _sourceCoverUrl) {
            _coverUrl = bookData['cover_url'] as String?;
            _sourceCoverUrl = _coverUrl;
          }
          if (bookData['authors_data'] != null) {
            _authorsData = bookData['authors_data'];
          } else if (authorsReplaced) {
            _authorsData = null;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              TranslationService.translate(context, 'book_details_found'),
            ),
          ),
        );
      } else if (mounted) {
        setState(() => _dropPreviousLookup(isbn));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              TranslationService.translate(context, 'book_not_found') ??
                  'Book not found in database',
            ),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error fetching ISBN: $e');
      if (mounted) {
        setState(() => _dropPreviousLookup(isbn));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              TranslationService.translate(context, 'error_fetching_isbn') ??
                  'Error looking up ISBN. Please enter details manually.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isFetchingDetails = false);
    }
  }

  void _onAuthorFocusChange() {
    if (!_authorFocusNode.hasFocus) _commitPendingAuthor();
  }

  /// Turns the name left in the author field into an author: typing a name is
  /// enough, "+" only chains several.
  void _commitPendingAuthor() {
    if (!mounted) return;
    final pending = _authorController.text.trim();
    if (pending.isEmpty) return;
    setState(() {
      if (!_authors.contains(pending)) _authors.add(pending);
      _authorController.clear();
    });
    // The field empties itself: say where the name went.
    SemanticsService.sendAnnouncement(
      View.of(context),
      TranslationService.translate(
        context,
        'author_added_announcement',
        params: {'name': pending},
      ),
      Directionality.of(context),
    );
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) return;

    _commitPendingAuthor();

    setState(() => _isSaving = true);

    final bookRepo = Provider.of<BookRepository>(context, listen: false);
    final apiService = Provider.of<ApiService>(context, listen: false);
    final book = Book(
      title: _titleController.text,
      author: _authors.join(', '),
      publisher: _publisherController.text,
      publicationYear: int.tryParse(_publicationYearController.text),
      isbn: IsbnValidator.clean(_isbnController.text),
      readingStatus: _readingStatus,
      summary: _summaryController.text,
      coverUrl: _coverUrl,
      subjects: _selectedTags.isNotEmpty ? _selectedTags : null,
      price: _priceController.text.isNotEmpty
          ? double.tryParse(_priceController.text)
          : null,
      owned: _isOwned,
      digitalFormats: _selectedDigitalFormats.isNotEmpty
          ? _selectedDigitalFormats
          : null,
      private: _private,
      pageCount: int.tryParse(_pageCountController.text),
    );

    try {
      final levelsBefore = await MilestoneCelebration.snapshot();
      final createdBook = await bookRepo.createBook(book.toJson());
      final newBookId = createdBook.id; // uuid (cross-device identity)
      // Offered as "Recent" in the next form.
      await RecentShelvesStore.record(_selectedTags);

      // Rename temp cover file with the real book uuid (covers are
      // named `<uuid>.jpg` on disk).
      if (newBookId != null && _tempCoverPath != null) {
        final newPath = await CoverCameraHelper.renameTempCover(
          _tempCoverPath!,
          newBookId,
        );
        if (newPath != null && newBookId != null) {
          await bookRepo.updateBook(newBookId, {'cover_url': newPath});
          // Only when the temp file is still the web cover: a photo taken
          // afterwards replaced it under another temp name.
          final webCover = _webCover;
          if (webCover != null && webCover.path == _tempCoverPath) {
            await WebCoverService().recordOrigin(newBookId, webCover.imageUrl);
          }
        }
        _tempCoverPath = null;
        _webCover = null;
      }

      // Update collections if any are selected
      if (newBookId != null && _selectedCollections.isNotEmpty) {
        final collectionRepo = Provider.of<CollectionRepository>(
          context,
          listen: false,
        );
        await collectionRepo.updateBookCollections(
          newBookId,
          _selectedCollections.map((c) => c.id).toList(),
        );
      }

      if (mounted) {
        _debounce?.cancel();

        // The form waited for the fast catalogs only: let the engine ask the
        // slow sources too and add what the book still lacks (ADR-040).
        requestBookCompletion(context, bookId: newBookId, isbn: book.isbn);

        // Mark catalog dirty + push immediately so the hub receives the new
        // book (and any custom cover) without waiting for the next app resume.
        context.read<HubDirectoryProvider>()
          ..markCatalogDirty()
          ..syncCatalogIfDirty();

        // Trigger sync with peers in background (dont await to keep UI snappy)
        try {
          Provider.of<SyncService>(context, listen: false).syncAllPeers();
        } catch (e) {
          debugPrint('Failed to trigger background sync: $e');
        }

        // Mario Bros-style +1 animation! 🎮
        PlusOneAnimation.show(context);

        // Celebrate any gamification cap crossed by this add (e.g. Collector Or
        // at 500 books, or Cataloguer if the book was tagged).
        MilestoneCelebration.celebrate(context, levelsBefore);

        // Small delay to let animation be visible before navigation
        await Future.delayed(const Duration(milliseconds: 400));
        if (mounted) {
          context.read<BookRefreshNotifier>().refresh();
          context.read<FlashMessageProvider>().markHasBooks();
          // Return the new local book id; callers push it onto the polymorphic
          // /books/:id route, which resolves a legacy integer local id.
          context.pop(newBookId);
        }
        // No need to clear controllers - they are disposed with the screen.
        // Clearing before pop triggers RawAutocomplete listeners on an
        // unmounted widget, causing an unhandled exception that prevents
        // navigation and leaves the user on a blank form.
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${TranslationService.translate(context, 'error_saving_book')}: $e',
            ),
          ),
        );
        setState(() => _isSaving = false);
      }
    }
  }

  bool get _hasFormData =>
      _titleController.text.isNotEmpty ||
      _isbnController.text.isNotEmpty ||
      _authors.isNotEmpty ||
      _authorController.text.isNotEmpty;

  void _showDiscardDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          TranslationService.translate(context, 'discard_changes_title') ??
              'Discard changes?',
        ),
        content: Text(
          TranslationService.translate(context, 'discard_changes_message') ??
              'You have unsaved data. Are you sure you want to leave?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              TranslationService.translate(context, 'cancel') ?? 'Cancel',
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.pop();
            },
            child: Text(
              TranslationService.translate(context, 'discard') ?? 'Discard',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return PopScope(
      canPop: !_hasFormData,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _showDiscardDialog();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: TranslationService.translate(context, 'back'),
            onPressed: () {
              if (_hasFormData) {
                _showDiscardDialog();
              } else {
                context.pop();
              }
            },
          ),
          title: Text(
            _buildTitle(context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            // Online search button - icon only on mobile, with label on desktop
            if (isMobile)
              IconButton(
                icon: const Icon(Icons.travel_explore),
                tooltip: TranslationService.translate(
                  context,
                  'btn_search_online',
                ),
                onPressed: () async {
                  final result = await context.push('/search/external');
                  if (result == true && mounted) {
                    // Book was added from external search, pop back with result
                    context.pop(result);
                  }
                },
              )
            else
              TextButton.icon(
                onPressed: () async {
                  final result = await context.push('/search/external');
                  if (result == true && mounted) {
                    // Book was added from external search, pop back with result
                    context.pop(result);
                  }
                },
                icon: Icon(
                  Icons.travel_explore,
                  color: Theme.of(context).appBarTheme.foregroundColor,
                ),
                label: Text(
                  TranslationService.translate(context, 'btn_search_online'),
                  style: TextStyle(
                    color: Theme.of(context).appBarTheme.foregroundColor,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 8.0, left: 8.0),
              child: _isSaving
                  ? Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(context).appBarTheme.foregroundColor,
                        ),
                      ),
                    )
                  : isMobile
                  // Mobile: shorter button with just "Enregistrer"
                  ? TextButton(
                      onPressed:
                          (_isAutocompleteFetching ||
                              _isFetchingDetails ||
                              _isDuplicate)
                          ? null
                          : _saveBook,
                      key: const Key('saveBookButton'),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        foregroundColor: Theme.of(
                          context,
                        ).appBarTheme.foregroundColor,
                        disabledForegroundColor: Theme.of(
                          context,
                        ).appBarTheme.foregroundColor?.withValues(alpha: 0.4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: Text(
                        TranslationService.translate(context, 'save'),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    )
                  // Desktop: full button
                  : ElevatedButton(
                      onPressed:
                          (_isAutocompleteFetching ||
                              _isFetchingDetails ||
                              _isDuplicate)
                          ? null
                          : _saveBook,
                      key: const Key('saveBookButton'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        elevation: 4,
                        shadowColor: Colors.black26,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).primaryColor,
                              Theme.of(context).primaryColor.withOpacity(0.8),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.check,
                                size: 18,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                TranslationService.translate(
                                  context,
                                  'save_book',
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              const SizedBox(height: 8),

              // Duplicate ISBN Warning Banner
              if (_isDuplicate && _duplicateBook != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.orange,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              TranslationService.translate(
                                    context,
                                    'isbn_already_exists',
                                  ) ??
                                  'This book is already in your collection',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${_duplicateBook!.title}${_duplicateBook!.author != null ? ' - ${_duplicateBook!.author}' : ''}',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                context.push('/books/${_duplicateBook!.id}');
                              },
                              icon: const Icon(Icons.visibility),
                              label: Text(
                                TranslationService.translate(
                                      context,
                                      'view_existing',
                                    ) ??
                                    'View Book',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _isAddingCopy
                                  ? null
                                  : () async {
                                      setState(() => _isAddingCopy = true);
                                      final copyRepo =
                                          Provider.of<CopyRepository>(
                                            context,
                                            listen: false,
                                          );
                                      try {
                                        await copyRepo.createCopy({
                                          'book_id': _duplicateBook!.id,
                                          'status': 'available',
                                        });
                                        if (mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                TranslationService.translate(
                                                      context,
                                                      'copy_added',
                                                    ) ??
                                                    'Copy added successfully',
                                              ),
                                              backgroundColor: Colors.green,
                                            ),
                                          );
                                          context.pop(_duplicateBook!.id);
                                        }
                                      } catch (e) {
                                        if (mounted) {
                                          setState(() => _isAddingCopy = false);
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text('Error: $e'),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      }
                                    },
                              icon: _isAddingCopy
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.add),
                              label: Text(
                                TranslationService.translate(
                                      context,
                                      'add_copy',
                                    ) ??
                                    'Add Copy',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          key: const Key('duplicateScanAnotherButton'),
                          onPressed: _scanIsbn,
                          icon: const Icon(Icons.qr_code_scanner),
                          label: Text(
                            TranslationService.translate(
                              context,
                              'scan_another_book',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Title
              _buildLabel(
                TranslationService.translate(context, 'title_label'),
                helperText: TranslationService.translate(
                  context,
                  'title_helper',
                ),
                icon: Icons.auto_stories,
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  return RawAutocomplete<Map<String, dynamic>>(
                    textEditingController: _titleController,
                    focusNode: _titleFocusNode,
                    optionsBuilder: (TextEditingValue textEditingValue) async {
                      // Skip autocomplete when title was set programmatically
                      // (ISBN lookup or edition selection)
                      if (_skipAutocomplete) {
                        _skipAutocomplete = false;
                        return const Iterable<Map<String, dynamic>>.empty();
                      }

                      if (_isbnResolved) {
                        return const Iterable<Map<String, dynamic>>.empty();
                      }

                      if (textEditingValue.text.isEmpty ||
                          textEditingValue.text.length < 3) {
                        return const Iterable<Map<String, dynamic>>.empty();
                      }

                      // Check cache first
                      final cached = _searchCache.get(textEditingValue.text);
                      if (cached != null) {
                        return cached;
                      }

                      // Debounce search
                      if (_debounce?.isActive ?? false) _debounce!.cancel();

                      if (mounted) {
                        setState(() => _isAutocompleteFetching = true);
                      }

                      final completer =
                          Completer<Iterable<Map<String, dynamic>>>();
                      _debounce = Timer(
                        const Duration(milliseconds: 500),
                        () async {
                          if (!mounted) {
                            if (!completer.isCompleted) {
                              completer.complete(
                                const Iterable<Map<String, dynamic>>.empty(),
                              );
                            }
                            return;
                          }
                          try {
                            // Use unified search via backend API (respects enabled sources)
                            final api = Provider.of<ApiService>(
                              context,
                              listen: false,
                            );
                            final results = await api.searchBooks(
                              query: textEditingValue.text,
                              lang: Localizations.localeOf(
                                context,
                              ).languageCode,
                              autocomplete: true,
                            );

                            // Filter out "Independently Published" (POD/self-published reprints)
                            final filteredResults = results.where((book) {
                              final publisher = book['publisher'] as String?;
                              return publisher != 'Independently Published';
                            }).toList();

                            // Cache the results
                            _searchCache.set(
                              textEditingValue.text,
                              filteredResults,
                            );

                            if (!completer.isCompleted) {
                              completer.complete(filteredResults);
                            }
                          } catch (e) {
                            debugPrint('Autocomplete Error: $e');
                            if (!completer.isCompleted) {
                              completer.complete(
                                const Iterable<Map<String, dynamic>>.empty(),
                              );
                            }
                          } finally {
                            if (mounted) {
                              setState(() => _isAutocompleteFetching = false);
                            }
                          }
                        },
                      );

                      return completer.future;
                    },
                    displayStringForOption: (option) => option['title'] ?? '',
                    onSelected: (Map<String, dynamic> selection) async {
                      _debounce?.cancel();
                      if (mounted)
                        setState(() {
                          _isAutocompleteFetching = false;
                          _skipAutocomplete =
                              true; // guard Phase 1 (RawAutocomplete internal text update)
                        });

                      // Get current search query
                      final searchQuery = _titleController.text;

                      // Find all editions for this work from cached results
                      final editions = _findEditionsForWork(
                        selection,
                        searchQuery,
                      );

                      if (editions.length > 1) {
                        // Multiple editions found - show picker
                        final selectedEdition = await EditionPickerSheet.show(
                          context: context,
                          title: selection['title'] ?? '',
                          author: selection['author'] as String?,
                          editions: editions,
                          selected: selection,
                        );

                        if (selectedEdition != null && mounted) {
                          _fillFormFromSelection(selectedEdition);
                        }
                      } else {
                        // Single edition - fill form directly
                        _fillFormFromSelection(selection);
                      }
                    },
                    fieldViewBuilder:
                        (
                          context,
                          textEditingController,
                          focusNode,
                          onFieldSubmitted,
                        ) {
                          return TextFormField(
                            controller: textEditingController,
                            key: const Key('titleField'),
                            focusNode: focusNode,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: _buildInputDecoration(
                              hint: TranslationService.translate(
                                context,
                                'enter_book_title',
                              ),
                              suffixIcon: _isAutocompleteFetching
                                  ? const Padding(
                                      padding: EdgeInsets.all(12.0),
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    )
                                  : _isbnResolved
                                  ? null
                                  : const Icon(Icons.search),
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? TranslationService.translate(
                                    context,
                                    'enter_title_error',
                                  )
                                : null,
                          );
                        },
                    optionsViewBuilder: (context, onSelected, options) {
                      return Align(
                        alignment: Alignment.topLeft,
                        child: Material(
                          elevation: 4.0,
                          child: SizedBox(
                            width: constraints.maxWidth,
                            child: ListView.builder(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              itemCount: options.length,
                              itemBuilder: (BuildContext context, int index) {
                                final option = options.elementAt(index);
                                final cover = option['cover_url'] as String?;
                                final author = option['author'] as String?;
                                final publisher =
                                    option['publisher'] as String?;
                                final language = option['language'] as String?;
                                final langLabel = _getLanguageLabel(language);

                                // Subtitle: "Author • Publisher • Language"
                                String subtitle = author ?? '';
                                if (publisher != null && publisher.isNotEmpty) {
                                  if (subtitle.isNotEmpty) {
                                    subtitle += ' • $publisher';
                                  } else {
                                    subtitle = publisher;
                                  }
                                }
                                if (langLabel.isNotEmpty) {
                                  if (subtitle.isNotEmpty) {
                                    subtitle += ' • $langLabel';
                                  } else {
                                    subtitle = langLabel;
                                  }
                                }

                                return MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4.0,
                                    ),
                                    child: ListTile(
                                      leading: SizedBox(
                                        width: 40,
                                        height: 60,
                                        child: Stack(
                                          children: [
                                            // 1. Fallback Colored Cover
                                            Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                gradient: LinearGradient(
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                  colors: [
                                                    _getCoverColor(
                                                      option['title'] ?? '',
                                                    ),
                                                    _getCoverColor(
                                                      option['title'] ?? '',
                                                    ).withOpacity(0.7),
                                                  ],
                                                ),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  (option['title'] as String?)
                                                          ?.substring(0, 1)
                                                          .toUpperCase() ??
                                                      '',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            // 2. Image
                                            if (cover != null &&
                                                cover.isNotEmpty)
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                child: Semantics(
                                                  image: true,
                                                  label:
                                                      '${option['title'] ?? ''}',
                                                  child: CachedNetworkImage(
                                                    imageUrl: cover,
                                                    width: 40,
                                                    height: 60,
                                                    fit: BoxFit.cover,
                                                    placeholder:
                                                        (context, url) =>
                                                            const SizedBox.shrink(),
                                                    errorWidget:
                                                        (context, url, error) =>
                                                            const SizedBox.shrink(),
                                                  ),
                                                ),
                                              ),
                                            // 3. Source Badge
                                            if (option['source'] != null)
                                              Positioned(
                                                bottom: 0,
                                                right: 0,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 2,
                                                        vertical: 1,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: _getSourceColor(
                                                      option['source'],
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          2,
                                                        ),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.black
                                                            .withOpacity(0.3),
                                                        blurRadius: 2,
                                                        offset: const Offset(
                                                          0,
                                                          1,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  child: Text(
                                                    _getSourceLabel(
                                                      option['source'],
                                                    ),
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      title: Text(
                                        option['title'] ?? '',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      subtitle: subtitle.isNotEmpty
                                          ? Text(
                                              subtitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                            )
                                          : null,
                                      isThreeLine: false,
                                      dense: true,
                                      onTap: () => onSelected(option),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              _buildSectionDivider(),

              // Author
              _buildLabel(
                TranslationService.translate(context, 'author_label'),
                helperText: TranslationService.translate(
                  context,
                  'author_helper',
                ),
                icon: Icons.person_outline,
              ),
              Autocomplete<String>(
                textEditingController: _authorController,
                focusNode: _authorFocusNode,
                onSelected: (_) => _commitPendingAuthor(),
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text.isEmpty) {
                    return const Iterable<String>.empty();
                  }
                  return _allAuthors.where((String option) {
                    return option.toLowerCase().contains(
                      textEditingValue.text.toLowerCase(),
                    );
                  });
                },
                fieldViewBuilder:
                    (
                      context,
                      textEditingController,
                      focusNode,
                      onFieldSubmitted,
                    ) {
                      return TextFormField(
                        key: const Key('authorField'),
                        controller: textEditingController,
                        focusNode: focusNode,
                        textCapitalization: TextCapitalization.words,
                        decoration: _buildInputDecoration(
                          hint: TranslationService.translate(
                            context,
                            _authors.isNotEmpty
                                ? 'author_hint_add'
                                : 'author_hint',
                          ),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.add),
                            tooltip: TranslationService.translate(
                              context,
                              'tooltip_add_author',
                            ),
                            onPressed: _commitPendingAuthor,
                          ),
                        ),
                        onFieldSubmitted: (String value) {
                          if (value.trim().isEmpty) return;
                          _commitPendingAuthor();
                          // Keep focus for next entry
                          focusNode.requestFocus();
                        },
                      );
                    },
              ),
              if (_authors.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _authors.map((author) {
                    return Chip(
                      label: Text(author),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () {
                        setState(() => _authors.remove(author));
                      },
                    );
                  }).toList(),
                ),
              ],
              if (_authorsData != null &&
                  _authorsData!.isNotEmpty &&
                  (_authors.isNotEmpty ||
                      _authorController.text.trim().isNotEmpty)) ...[
                const SizedBox(height: 16),
                ..._authorsData!.map((author) {
                  if (author is! Map) return const SizedBox.shrink();
                  final name = author['name'] as String? ?? '';
                  final bio = author['bio'] as String?;
                  final imageUrl = author['image_url'] as String?;
                  final birth = author['birth_year'] as String?;
                  final death = author['death_year'] as String?;

                  String lifeSpan = '';
                  if (birth != null) lifeSpan += birth;
                  if (death != null) {
                    lifeSpan += ' - $death';
                  } else if (birth != null)
                    lifeSpan += ' - Present';

                  if (bio == null && imageUrl == null && lifeSpan.isEmpty)
                    return const SizedBox.shrink();

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (imageUrl != null)
                            Padding(
                              padding: const EdgeInsets.only(right: 12.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(40),
                                // The author name is spelled out beside it.
                                child: ExcludeSemantics(
                                  child: CachedNetworkImage(
                                    imageUrl: imageUrl,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorWidget: (_, __, ___) =>
                                        const Icon(Icons.person, size: 40),
                                  ),
                                ),
                              ),
                            ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (lifeSpan.isNotEmpty)
                                  Text(
                                    lifeSpan,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                if (bio != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    bio,
                                    maxLines: 4,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
              _buildSectionDivider(),

              _buildLabel(
                TranslationService.translate(context, 'isbn_label'),
                icon: Icons.qr_code,
              ),
              TextFormField(
                key: const Key('isbnField'),
                controller: _isbnController,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  letterSpacing: 2.0,
                ),
                decoration: _buildInputDecoration(
                  hint: TranslationService.translate(
                    context,
                    'enter_isbn_autofill',
                  ),
                  prefixIcon: IconButton(
                    icon: const Icon(Icons.qr_code_scanner),
                    tooltip: TranslationService.translate(
                      context,
                      'scan_isbn_title',
                    ),
                    onPressed: _scanIsbn,
                  ),
                  suffixIcon: _isFetchingDetails
                      ? const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: () =>
                              _fetchBookDetails(_isbnController.text),
                          tooltip: TranslationService.translate(
                            context,
                            'lookup_isbn',
                          ),
                        ),
                ),
                keyboardType: TextInputType.number,
              ),
              if (_coverUrl != null ||
                  _titleController.text.isNotEmpty ||
                  _isbnController.text.isNotEmpty) ...[
                _buildSectionDivider(),
                _buildCoverPreview(),
              ],
              _buildSectionDivider(),

              // Publisher & Year
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel(
                          TranslationService.translate(
                            context,
                            'publisher_label',
                          ),
                          icon: Icons.business,
                        ),
                        PublisherField(
                          controller: _publisherController,
                          loadPublishers: () =>
                              context.read<BookRepository>().getAllPublishers(),
                          textFieldKey: const Key('publisherField'),
                          textCapitalization: TextCapitalization.words,
                          decoration: _buildInputDecoration(
                            hint: TranslationService.translate(
                              context,
                              'publisher_hint',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel(
                          TranslationService.translate(context, 'year_label'),
                          icon: Icons.calendar_today,
                        ),
                        TextFormField(
                          controller: _publicationYearController,
                          key: const Key('yearField'),
                          decoration: _buildInputDecoration(
                            hint: TranslationService.translate(
                              context,
                              'year_hint',
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              _buildSectionDivider(),

              // Summary
              _buildLabel(
                TranslationService.translate(context, 'summary_label'),
                icon: Icons.notes,
              ),
              TextFormField(
                key: const Key('summaryField'),
                controller: _summaryController,
                textCapitalization: TextCapitalization.sentences,
                decoration: _buildInputDecoration(
                  hint: TranslationService.translate(context, 'summary_hint'),
                ),
                maxLines: 4,
              ),
              // Rebuilt by the two fields it depends on: typing in either
              // does not rebuild the form.
              ListenableBuilder(
                listenable: Listenable.merge([
                  _summaryController,
                  _isbnController,
                ]),
                builder: (context, _) {
                  if (!_summaryWillBeLookedFor) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      TranslationService.translate(
                        context,
                        'add_book_summary_later_hint',
                      ),
                      key: const Key('summaryLaterHint'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
              _buildSectionDivider(),

              // Page count
              _buildLabel(
                TranslationService.translate(context, 'page_count_label'),
                icon: Icons.menu_book_outlined,
              ),
              TextFormField(
                key: const Key('pageCountField'),
                controller: _pageCountController,
                decoration: _buildInputDecoration(
                  hint: TranslationService.translate(
                    context,
                    'page_count_hint',
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              // Price field (Bookseller profile only)
              Consumer<ThemeProvider>(
                builder: (context, themeProvider, child) {
                  if (!themeProvider.hasCommerce)
                    return const SizedBox.shrink();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionDivider(),
                      _buildLabel(
                        TranslationService.translate(context, 'price_label'),
                        icon: Icons.sell_outlined,
                      ),
                      TextFormField(
                        controller: _priceController,
                        decoration: _buildInputDecoration(
                          hint: '0.00',
                        ).copyWith(suffixText: themeProvider.currency),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ],
                  );
                },
              ),

              _buildSectionDivider(),

              // Ownership toggle
              _buildToggleTile(
                activeIcon: Icons.library_books_rounded,
                inactiveIcon: Icons.bookmark_add_outlined,
                titleKey: 'own_this_book',
                subtitleKey: 'own_this_book_hint',
                value: _isOwned,
                activeColor: Theme.of(context).colorScheme.primary,
                onChanged: (v) => setState(() => _isOwned = v),
              ),
              // Formats Selection (Unified)
              Consumer<ThemeProvider>(
                builder: (context, theme, _) {
                  if (!theme.digitalFormatsEnabled)
                    return const SizedBox.shrink();

                  return Card(
                    margin: const EdgeInsets.only(bottom: 24),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            TranslationService.translate(
                                  context,
                                  'digital_formats_label',
                                ) ??
                                'Formats',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            TranslationService.translate(
                              context,
                              'digital_formats_helper',
                            ),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.color
                                      ?.withValues(alpha: 0.7),
                                ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              // Paper Chip
                              FilterChip(
                                label: Text(
                                  TranslationService.translate(
                                        context,
                                        'format_paper',
                                      ) ??
                                      'Paper',
                                ),
                                selected: _selectedDigitalFormats.contains(
                                  'paper',
                                ),
                                onSelected: (bool selected) {
                                  setState(() {
                                    if (selected) {
                                      _selectedDigitalFormats.add('paper');
                                    } else {
                                      _selectedDigitalFormats.remove('paper');
                                    }
                                  });
                                },
                                avatar: const Icon(Icons.menu_book, size: 18),
                              ),
                              // Digital Formats
                              FilterChip(
                                label: Text(
                                  TranslationService.translate(
                                        context,
                                        'format_ebook',
                                      ) ??
                                      'Ebook',
                                ),
                                selected: _selectedDigitalFormats.contains(
                                  'ebook',
                                ),
                                onSelected: (bool selected) {
                                  setState(() {
                                    if (selected) {
                                      _selectedDigitalFormats.add('ebook');
                                    } else {
                                      _selectedDigitalFormats.remove('ebook');
                                    }
                                  });
                                },
                                avatar: const Icon(Icons.tablet_mac, size: 18),
                              ),
                              FilterChip(
                                label: Text(
                                  TranslationService.translate(
                                        context,
                                        'format_audiobook',
                                      ) ??
                                      'Audiobook',
                                ),
                                selected: _selectedDigitalFormats.contains(
                                  'audiobook',
                                ),
                                onSelected: (bool selected) {
                                  setState(() {
                                    if (selected) {
                                      _selectedDigitalFormats.add('audiobook');
                                    } else {
                                      _selectedDigitalFormats.remove(
                                        'audiobook',
                                      );
                                    }
                                  });
                                },
                                avatar: const Icon(Icons.headset, size: 18),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              _buildSectionDivider(),

              // With inventory statuses on, the book takes no reading status
              // (see `getDefaultStatus`): the section is left out rather than
              // offering chips the engine would refuse.
              if (!context.select<ThemeProvider, bool>(
                (t) => t.inventoryStatusesEnabled,
              )) ...[
                _buildLabel(
                  TranslationService.translate(context, 'status_label'),
                  helperText: TranslationService.translate(
                    context,
                    'status_helper',
                  ),
                  icon: Icons.flag_outlined,
                ),
                Builder(
                  builder: (context) {
                    final statusOptions = getStatusOptions(context, false);

                    // The absence of a status is a chip like any other: it is
                    // what tells the reader why no chip is lit, and the book
                    // sheet has always offered it.
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: statusOptions.map((status) {
                        final isActive = status.value == _readingStatus;
                        return _buildStatusChip(status, isActive);
                      }).toList(),
                    );
                  },
                ),
                _buildSectionDivider(),
              ],

              // Genres: a closed list of suggestions that file the book on an
              // ordinary shelf under "Genre".
              GenreChipsSelector(
                selectedShelves: _selectedTags,
                onShelvesChanged: (shelves) {
                  setState(() {
                    _selectedTags.clear();
                    _selectedTags.addAll(shelves);
                  });
                },
              ),
              const SizedBox(height: 16),

              // Tags (shelves)
              HierarchicalTagSelector(
                genresShownAbove: true,
                // A copy, not the field: the selector only re-reads its
                // selection when the list it is handed differs from the
                // previous one, and `_selectedTags` is mutated in place.
                // Passing the field itself would leave a genre picked above
                // invisible here until the widget happens to be rebuilt.
                selectedTags: List.of(_selectedTags),
                onTagsChanged: (tags) {
                  setState(() {
                    _selectedTags.clear();
                    _selectedTags.addAll(tags);
                  });
                },
              ),
              _buildSectionDivider(),

              // Collections
              CollectionSelector(
                selectedCollections: _selectedCollections,
                onChanged: (collections) {
                  setState(() {
                    _selectedCollections = collections;
                  });
                },
              ),
              Consumer<ThemeProvider>(
                builder: (context, theme, _) {
                  if (!theme.allowPrivateBooks) return const SizedBox.shrink();
                  return Column(
                    children: [
                      _buildSectionDivider(),
                      _buildToggleTile(
                        activeIcon: Icons.visibility_off_rounded,
                        inactiveIcon: Icons.visibility_rounded,
                        titleKey: 'book_private',
                        subtitleKey: 'book_private_desc',
                        value: _private,
                        activeColor: Colors.amber.shade700,
                        onChanged: (v) => setState(() => _private = v),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),

              // Save Button moved to AppBar
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _takePhoto() async {
    if (!await showCoverScanTipsIfNeeded(context)) return;
    try {
      final path = await CoverCameraHelper.takePhotoAndSave();
      if (path == null) return;
      _useTempCover(path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            TranslationService.translate(context, 'cover_photo_error') ??
                'Could not take photo',
          ),
        ),
      );
    }
  }

  /// What the publisher site search needs, from the form as it stands.
  PublisherBook _publisherBook() => publisherBookFromForm(
    isbn: _isbnController.text,
    title: _titleController.text,
    authors: _authors,
    pendingAuthor: _authorController.text,
    publisher: _publisherController.text,
  );

  Future<void> _pickCoverFromWeb() async {
    final pick = await showWebCoverDialog(
      context,
      book: _publisherBook(),
      currentCoverUrl: _coverUrl,
    );
    if (pick == null) return;
    _useTempCover(pick.path, webCover: pick);
  }

  /// Shows a temp cover file just saved, deleting the previous temp cover:
  /// each new attempt would otherwise leave one behind in covers/.
  void _useTempCover(String path, {WebCoverPick? webCover}) {
    if (!mounted) {
      CoverCameraHelper.cleanupTempCover(path);
      return;
    }
    final previous = _tempCoverPath;
    if (previous != null && previous != path) {
      CoverCameraHelper.cleanupTempCover(previous);
    }
    setState(() {
      _tempCoverPath = path;
      _coverUrl = path;
      _webCover = webCover;
    });
  }

  Future<void> _pickCoverFromFile() async {
    try {
      final targetPath = await CoverCameraHelper.pickFromGalleryAndSave();
      if (targetPath == null) return;
      _useTempCover(targetPath);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            TranslationService.translate(context, 'cover_photo_error') ??
                'Could not take photo',
          ),
        ),
      );
    }
  }

  Widget _buildCoverPreview() {
    final hasCover = _coverUrl != null && _coverUrl!.isNotEmpty;
    final isLoading = _isFetchingDetails;
    final borderColor = isLoading
        ? Colors.blue
        : hasCover
        ? Colors.green
        : Colors.grey;
    final bgColor = isLoading
        ? Colors.blue.withValues(alpha: 0.05)
        : hasCover
        ? Colors.green.withValues(alpha: 0.05)
        : Colors.grey.withValues(alpha: 0.05);

    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 60,
              height: 90,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: isLoading
                      ? _buildShimmerPlaceholder()
                      : hasCover
                      ? CachedBookCover(
                          key: ValueKey(_coverUrl),
                          imageUrl: _coverUrl!,
                          fit: BoxFit.cover,
                          semanticLabel: _titleController.text.isNotEmpty
                              ? _titleController.text
                              : null,
                          placeholder: Container(
                            color: Colors.grey[200],
                            child: const Icon(Icons.image, color: Colors.grey),
                          ),
                          errorWidget: Container(
                            color: Colors.grey[200],
                            child: const Icon(
                              Icons.broken_image,
                              color: Colors.grey,
                            ),
                          ),
                        )
                      : Container(
                          key: const ValueKey('no_cover'),
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isLoading || !hasCover)
                    Text(
                      isLoading
                          ? TranslationService.translate(
                                  context,
                                  'looking_up_isbn',
                                ) ??
                                'Looking up...'
                          : TranslationService.translate(
                                  context,
                                  'no_cover_available',
                                ) ??
                                'No cover',
                      style: TextStyle(
                        color: isLoading
                            ? Colors.blue.shade700
                            : Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (CoverCameraHelper.isCameraAvailable)
                        IconButton(
                          icon: const Icon(Icons.camera_alt, size: 20),
                          tooltip:
                              TranslationService.translate(
                                context,
                                'cover_take_photo_tooltip',
                              ) ??
                              'Take a photo of the cover',
                          onPressed: isLoading ? null : _takePhoto,
                          visualDensity: VisualDensity.compact,
                        ),
                      IconButton(
                        icon: const Icon(Icons.photo_library, size: 20),
                        tooltip:
                            TranslationService.translate(
                              context,
                              'cover_choose_file',
                            ) ??
                            'Choose from files',
                        onPressed: isLoading ? null : _pickCoverFromFile,
                        visualDensity: VisualDensity.compact,
                      ),
                      IconButton(
                        icon: const Icon(Icons.language, size: 20),
                        tooltip: TranslationService.translate(
                          context,
                          'cover_from_web_tooltip',
                        ),
                        onPressed: isLoading ? null : _pickCoverFromWeb,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerPlaceholder() {
    return _ShimmerBox(key: const ValueKey('shimmer'));
  }

  Widget _buildLabel(String label, {String? helperText, IconData? icon}) {
    final accentColor = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(top: 5, bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Icon(
                icon,
                size: 20,
                color: accentColor.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color.lerp(accentColor, Colors.black, 0.25),
                  ),
                ),
                if (helperText != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    helperText,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(
                        context,
                      ).textTheme.bodySmall?.color?.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: CustomPaint(
        size: const Size(double.infinity, 1),
        painter: _DottedLinePainter(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    String? hint,
    Widget? suffixIcon,
    Widget? prefixIcon,
  }) {
    final borderColor = Theme.of(context).colorScheme.outline;
    return InputDecoration(
      hintText: hint,
      suffixIcon: suffixIcon,
      prefixIcon: prefixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
      ),
      filled: true,
      fillColor: null, // Uses theme InputDecorationTheme
    );
  }

  /// Styled toggle tile with icon, title, subtitle, and switch.
  Widget _buildToggleTile({
    required IconData activeIcon,
    required IconData inactiveIcon,
    required String titleKey,
    required String subtitleKey,
    required bool value,
    required Color activeColor,
    required ValueChanged<bool> onChanged,
  }) {
    final theme = Theme.of(context);
    // One toggle node: the tile's title and subtitle name it, the wrapper
    // gives its state and the GestureDetector its tap. A label here read the
    // title twice, and the Switch inside formed a second, unnamed toggle.
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: value
                ? activeColor.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: value
                  ? activeColor.withValues(alpha: 0.4)
                  : theme.dividerColor,
            ),
          ),
          child: Row(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  value ? activeIcon : inactiveIcon,
                  key: ValueKey(value),
                  color: value
                      ? activeColor
                      : theme.colorScheme.onSurfaceVariant,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      TranslationService.translate(context, titleKey),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      TranslationService.translate(context, subtitleKey),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color?.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ExcludeSemantics(
                child: Switch.adaptive(
                  value: value,
                  onChanged: onChanged,
                  activeTrackColor: activeColor.withValues(alpha: 0.5),
                  activeThumbColor: activeColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Styled status selection chip.
  Widget _buildStatusChip(BookStatus status, bool isActive) {
    final theme = Theme.of(context);
    // The chip's own text names it; a label here read it twice.
    return Semantics(
      button: true,
      selected: isActive,
      child: GestureDetector(
        onTap: () => setState(() {
          _readingStatus = isActive ? noReadingStatus : status.value;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isActive
                ? status.color.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive ? status.color : theme.dividerColor,
              width: isActive ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                status.icon,
                size: 18,
                color: isActive
                    ? status.color
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                status.label,
                style: TextStyle(
                  color: isActive ? status.color : theme.colorScheme.onSurface,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getSourceColor(String source) {
    if (source.contains('Inventaire')) return Colors.green;
    if (source.toLowerCase().contains('bnf')) return Colors.orange;
    if (source.contains('Google')) return Colors.red;
    return Colors.blue;
  }

  String _getSourceLabel(String source) {
    if (source.contains('Inventaire')) return 'INV';
    if (source.toLowerCase().contains('bnf')) return 'BNF';
    if (source.contains('Google')) return 'GB';
    return 'OL';
  }

  String _getLanguageLabel(String? langCode) {
    if (langCode == null || langCode.isEmpty) return '';
    final code = langCode.toLowerCase();
    const langMap = {
      'fr': 'FR',
      'fre': 'FR',
      'fra': 'FR',
      'french': 'FR',
      'en': 'EN',
      'eng': 'EN',
      'english': 'EN',
      'es': 'ES',
      'spa': 'ES',
      'spanish': 'ES',
      'de': 'DE',
      'ger': 'DE',
      'deu': 'DE',
      'german': 'DE',
      'it': 'IT',
      'ita': 'IT',
      'italian': 'IT',
      'pt': 'PT',
      'por': 'PT',
      'portuguese': 'PT',
      'nl': 'NL',
      'dut': 'NL',
      'nld': 'NL',
      'dutch': 'NL',
      'ru': 'RU',
      'rus': 'RU',
      'russian': 'RU',
      'ja': 'JA',
      'jpn': 'JA',
      'japanese': 'JA',
      'zh': 'ZH',
      'chi': 'ZH',
      'zho': 'ZH',
      'chinese': 'ZH',
    };
    return langMap[code] ??
        code.toUpperCase().substring(0, min(2, code.length));
  }

  /// Normalize a title for grouping by work (title + author)
  String _normalizeTitle(String title) {
    return title
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Fill form fields from a selected book/edition
  void _fillFormFromSelection(Map<String, dynamic> selection) {
    setState(() {
      _forgetLookup();
      if (selection['title'] != null) {
        _skipAutocomplete = true;
        _titleController.text = selection['title'];
      }

      // Handle authors: the suggestion replaces them, half-typed name included
      if (selection['authors'] != null && selection['authors'] is List) {
        _authors.clear();
        _authorController.clear();
        final list = selection['authors'] as List;
        _authors.addAll(list.map((e) => e.toString()));
      } else if (selection['author'] != null) {
        _authors.clear();
        _authorController.clear();
        _authors.add(selection['author']);
      }

      if (selection['isbn'] != null) {
        _isbnController.text = selection['isbn'];
      }
      if (selection['publisher'] != null) {
        _publisherController.text = selection['publisher'];
      }
      if (selection['publication_year'] != null) {
        _publicationYearController.text = selection['publication_year']
            .toString();
      }
      if (selection['summary'] != null) {
        _summaryController.text = selection['summary'];
      }
      if (selection['page_count'] != null) {
        _pageCountController.text = selection['page_count'].toString();
      }
      if (selection['cover_url'] != null) {
        _coverUrl = selection['cover_url'];
      }
    });
    // The setState above triggers _onIsbnChanged which starts an 800ms ISBN
    // lookup debounce. Cancel it: all data is already provided by the
    // autocomplete selection, so an additional lookupBook() call is redundant
    // and would block the save button for ~10 seconds.
    _isbnDebounce?.cancel();
    if (selection['isbn'] != null) {
      final isbn = IsbnValidator.clean(
        selection['isbn'] as String,
      ).replaceAll(RegExp(r'[^0-9X]'), '');
      _lastLookedUpIsbn = isbn; // prevent re-lookup if user re-enters same ISBN
      _isbnKnownToSources = true;
    }
  }

  /// Find all editions for a work from cached results
  List<Map<String, dynamic>> _findEditionsForWork(
    Map<String, dynamic> selectedWork,
    String searchQuery,
  ) {
    // Get cached results for this query
    final cachedResults = _searchCache.get(searchQuery);
    if (cachedResults == null) return [selectedWork];

    final selectedTitle = _normalizeTitle(selectedWork['title'] ?? '');
    final selectedAuthor =
        (selectedWork['author'] as String?)?.toLowerCase().trim() ?? '';

    // Find all editions with matching title and author
    final editions = cachedResults.where((book) {
      final bookTitle = _normalizeTitle(book['title'] ?? '');
      final bookAuthor =
          (book['author'] as String?)?.toLowerCase().trim() ?? '';

      // Match by normalized title (author can be slightly different)
      if (bookTitle != selectedTitle) return false;

      // If both have authors, they should be similar
      if (selectedAuthor.isNotEmpty && bookAuthor.isNotEmpty) {
        // Check if one contains the other (handles "John Smith" vs "Smith, John")
        return bookAuthor.contains(selectedAuthor.split(' ').first) ||
            selectedAuthor.contains(bookAuthor.split(' ').first);
      }

      return true;
    }).toList();

    // If no matches found, return just the selected work
    return editions.isEmpty ? [selectedWork] : editions;
  }

  Color _getCoverColor(String title) {
    if (title.isEmpty) return Colors.grey;
    final random = Random(title.hashCode);
    return Color.fromARGB(
      255,
      random.nextInt(200),
      random.nextInt(200),
      random.nextInt(200),
    );
  }
}

/// Pulsing shimmer placeholder for cover preview during ISBN lookup.
class _DottedLinePainter extends CustomPainter {
  final Color color;

  _DottedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;

    const dashWidth = 5.0;
    const dashSpace = 5.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(_DottedLinePainter oldDelegate) =>
      color != oldDelegate.color;
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Container(
        width: 60,
        height: 90,
        decoration: BoxDecoration(
          color: Colors.blue.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Icon(Icons.auto_stories, color: Colors.white54),
      ),
    );
  }
}
