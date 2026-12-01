// Completion of one book right after it was saved (ADR-040).
//
// The add form waits for the fast catalogs only, so a book is often saved
// before a slow source has answered. The engine then asks every source and
// writes what it learns into the fields still empty. This provider is the
// app's side of that: it asks for the fill without anyone awaiting it,
// remembers which books were asked so none is asked twice, and holds what the
// book page shows meanwhile and afterwards.

import 'dart:async';
import 'dart:collection';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../services/ffi_service.dart';
import 'theme_provider.dart';

/// Ask for the completion of a book a screen has just created, with the
/// reader's languages so a summary comes back in one of them. The one entry
/// point for screens: see [BookCompletionProvider.request].
void requestBookCompletion(
  BuildContext context, {
  required String? bookId,
  required String? isbn,
}) {
  context.read<BookCompletionProvider>().request(
    bookId,
    isbn: isbn,
    languages: context.read<ThemeProvider>().userLanguages,
  );
}

/// What a fill added to one book, kept until its page is left.
@immutable
class BookCompletionResult {
  const BookCompletionResult({required this.batchId, required this.fields});

  /// Journal batch of the fill, the handle to undo it.
  final String batchId;

  /// Names of the fields the fill wrote, never empty.
  final List<String> fields;

  /// The gap-fill field a summary is filed under.
  static const String summaryField = 'summary';

  bool get addedSummary => fields.contains(summaryField);
}

class BookCompletionProvider extends ChangeNotifier {
  BookCompletionProvider({
    FfiService? ffi,
    Future<bool> Function()? isOnline,
    VoidCallback? onBookChanged,
    this.searchingFor = defaultSearchingFor,
    this.changeCoalescing = defaultChangeCoalescing,
  }) : _ffi = ffi ?? FfiService(),
       _isOnline = isOnline ?? _deviceIsOnline,
       _onBookChanged = onBookChanged;

  /// How long a book page says it is looking for a summary. The fill itself
  /// goes on after that and still lands; only the waiting line gives up, so a
  /// source that never answers does not leave it there.
  static const Duration defaultSearchingFor = Duration(seconds: 30);

  /// How long changes are gathered before the lists are told. A batch scan
  /// queues its books and their fills land seconds apart: told one by one,
  /// every list of the app would reload once per book. The book pages are
  /// not held back, they listen to this provider directly.
  static const Duration defaultChangeCoalescing = Duration(seconds: 10);

  /// Books remembered as already asked. A session rarely adds this many; the
  /// bound only keeps the set from growing without limit.
  static const int _maxRemembered = 500;

  final FfiService _ffi;
  final Future<bool> Function() _isOnline;

  /// Called when a book's stored fields changed (filled, or the fill undone),
  /// so the lists showing it reload.
  final VoidCallback? _onBookChanged;

  final Duration searchingFor;
  final Duration changeCoalescing;

  final LinkedHashSet<String> _asked = LinkedHashSet<String>();
  final Map<String, Timer> _searching = {};
  final Map<String, BookCompletionResult> _added = {};
  Timer? _pendingChange;
  bool _disposed = false;

  static Future<bool> _deviceIsOnline() async {
    final result = await Connectivity().checkConnectivity();
    return result.any((r) => r != ConnectivityResult.none);
  }

  /// True while the book page should say a summary is being looked for.
  bool isSearching(String? bookId) => _searching.containsKey(bookId);

  /// What the fill added to this book, until its page is left.
  BookCompletionResult? addedTo(String? bookId) => _added[bookId];

  /// Ask the engine to complete a book that has just been saved. Returns at
  /// once and never fails: the answer can take many seconds, and no screen
  /// waits for it.
  ///
  /// Nothing is asked for a book without an ISBN (no source can identify
  /// it), for a book already asked in this session, or offline. An offline
  /// request is not counted as asked.
  void request(
    String? bookId, {
    required String? isbn,
    List<String> languages = const [],
  }) {
    if (bookId == null || bookId.isEmpty) return;
    if (isbn == null || isbn.trim().isEmpty) return;
    if (!_asked.add(bookId)) return;
    if (_asked.length > _maxRemembered) _asked.remove(_asked.first);
    unawaited(_complete(bookId, languages));
  }

  Future<void> _complete(String bookId, List<String> languages) async {
    try {
      if (!await _isOnline()) {
        _asked.remove(bookId);
        return;
      }
      if (_disposed) return;
      _searching[bookId] = Timer(searchingFor, () => _stopSearching(bookId));
      notifyListeners();

      final fill = await _ffi.metadataFillBook(bookId, languages: languages);
      if (_disposed) return;
      if (fill.fields.isNotEmpty) {
        _added[bookId] = BookCompletionResult(
          batchId: fill.batchId,
          fields: List.unmodifiable(fill.fields),
        );
        _bookChanged();
      }
    } catch (e) {
      // A failed fill is not worth a message: the book is saved, and the
      // bulk completion picks it up later.
      debugPrint('BookCompletionProvider: fill of $bookId failed: $e');
    } finally {
      _stopSearching(bookId);
    }
  }

  /// Tell the lists a stored book changed, once per [changeCoalescing].
  void _bookChanged() {
    final onBookChanged = _onBookChanged;
    if (onBookChanged == null) return;
    _pendingChange ??= Timer(changeCoalescing, () {
      _pendingChange = null;
      onBookChanged();
    });
  }

  void _stopSearching(String bookId) {
    _searching.remove(bookId)?.cancel();
    if (!_disposed) notifyListeners();
  }

  /// Take back every field the fill added to this book. Returns how many
  /// were reverted (0 when the reader edited them all since: those are left
  /// alone), or null when the undo failed, in which case the notice stays
  /// and can be tried again. The book stays counted as asked, so it is not
  /// completed again behind the reader.
  Future<int?> undo(String bookId) async {
    final added = _added[bookId];
    if (added == null) return 0;
    final int reverted;
    try {
      reverted = await _ffi.metadataFillUndoBook(added.batchId, bookId);
    } catch (e) {
      debugPrint('BookCompletionProvider: undo of $bookId failed: $e');
      return null;
    }
    _added.remove(bookId);
    if (_disposed) return reverted;
    if (reverted > 0) _bookChanged();
    notifyListeners();
    return reverted;
  }

  /// The book page was left: its "added automatically" notice goes with it.
  /// Silent on purpose, since it is called while that page is torn down and
  /// no other surface shows this state.
  void dismiss(String? bookId) => _added.remove(bookId);

  @override
  void dispose() {
    _disposed = true;
    for (final timer in _searching.values) {
      timer.cancel();
    }
    _searching.clear();
    _pendingChange?.cancel();
    super.dispose();
  }
}
