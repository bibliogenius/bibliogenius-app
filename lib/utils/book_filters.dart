/// Pure predicates behind the library list filters.
///
/// `owned` and `readingStatus` are orthogonal axes. A book read but not owned
/// ("read at a friend's", or borrowed, read and given back) is a first-class
/// state: it must stay reachable under its reading-status filter. Only the
/// default view filters on physical presence.
///
/// Extracted from `BookListScreen` so these rules can be tested directly.
library;

import '../models/book.dart';
import 'book_status.dart' show individualStatuses, noReadingStatus;
import 'search_text.dart';

/// Books shown when no status filter is selected: the ones the user physically
/// has. Wishlist and read-but-not-owned books are excluded on purpose.
///
/// A borrowed book is not owned and stays visible only because it is on loan,
/// so possession is read from the flags. It used to be read from
/// `readingStatus == 'borrowed'`, a value the backend wrote over the user's
/// real reading status.
///
/// [showBorrowed] mirrors the user setting that hides borrowed and lent books.
bool matchesDefaultView(Book book, {required bool showBorrowed}) {
  if (!showBorrowed && book.isOnLoan) return false;

  return book.owned || book.isOnLoan;
}

/// Whether [book] sits on no shelf: no subject that names one. Blank names
/// are not shelves, and a genre is one. Same rule as the core's count behind
/// the shelves tab's "to shelve" card, so the card announces the list it
/// opens.
bool isUnshelved(Book book) =>
    !(book.subjects?.any((s) => s.trim().isNotEmpty) ?? false);

/// Where the "to shelve" card leads: the books on no shelf, listed in the
/// shelves tab (so back returns to the grid), selection armed, and scoped to
/// the default view the card counts, whatever ownership axis the reader
/// remembers. A deep-link axis is never written back to the preference.
const String toShelveLocation = '/shelves?unshelved=1&select=1&owned=library';

/// Values of the explicit ownership axis (ADR-063). Plain strings so they
/// travel through the `/books?owned=` deep link unchanged.
abstract final class OwnershipScope {
  static const String library = 'library';
  static const String notOwned = 'not_owned';
  static const String all = 'all';
  static const Set<String> values = {library, notOwned, all};
}

/// Effective ownership scope for the library list (ADR-063).
///
/// Once the user picks a value it is explicit and wins. Before that, the
/// historical behavior holds: browsing with no status filter shows the
/// physical library, while a status filter alone keeps every ownership
/// reachable (a book read but not owned must stay findable under "read").
String resolveOwnershipScope({String? explicit, String? status}) {
  if (explicit != null) return explicit;
  return status == null ? OwnershipScope.library : OwnershipScope.all;
}

/// Ownership axis predicate, orthogonal to the reading-status axis.
///
/// 'library' is the default view (physically present); 'not_owned' is its
/// exact complement before the [showBorrowed] preference (neither owned nor
/// on loan: wishlist, read at a friend's...); 'all' filters nothing.
bool matchesOwnershipFilter(
  Book book,
  String scope, {
  required bool showBorrowed,
}) {
  switch (scope) {
    case OwnershipScope.library:
      return matchesDefaultView(book, showBorrowed: showBorrowed);
    case OwnershipScope.notOwned:
      return !book.owned && !book.isOnLoan;
    default:
      return true;
  }
}

/// The books the library list shows while browsing (no search): ownership
/// axis (an explicit choice, or the automatic scope of [status]), status axis,
/// the person filter of the wishlist, then the shelf and the books to shelve.
///
/// [wisher] only applies under 'wanting', the one list it belongs to.
List<Book> browseBooks(
  Iterable<Book> books, {
  String? status,
  String? explicitOwnership,
  required bool showBorrowed,
  String? wisher,
  bool Function(Book book)? matchesShelf,
  bool unshelvedOnly = false,
}) {
  final scope = resolveOwnershipScope(
    explicit: explicitOwnership,
    status: status,
  );
  final person = status == 'wanting' ? wisher : null;
  return books
      .where(
        (b) =>
            matchesOwnershipFilter(b, scope, showBorrowed: showBorrowed) &&
            (status == null || matchesStatusFilter(b, status)) &&
            matchesWisherFilter(b, person) &&
            (matchesShelf == null || matchesShelf(b)) &&
            (!unshelvedOnly || isUnshelved(b)),
      )
      .toList();
}

/// What each line of the status menu would show, keyed by its status (null
/// for "All my books"), within the scope the reader is browsing: same shelf,
/// same ownership choice. One pass per line, over a list held in memory.
Map<String?, int> statusMenuCounts(
  Iterable<Book> books, {
  required Iterable<String?> statuses,
  String? explicitOwnership,
  required bool showBorrowed,
  String? wisher,
  bool Function(Book book)? matchesShelf,
  bool unshelvedOnly = false,
}) => {
  for (final status in statuses)
    status: browseBooks(
      books,
      status: status,
      explicitOwnership: explicitOwnership,
      showBorrowed: showBorrowed,
      wisher: wisher,
      matchesShelf: matchesShelf,
      unshelvedOnly: unshelvedOnly,
    ).length,
};

/// The states the library overview shows, one row each, in display order.
/// Loans sit with what is about to be read; read, abandoned and the books with
/// no status come last, the longest rows and the least visited.
const List<String> overviewStatuses = [
  'reading',
  'to_read',
  'wanting',
  'lent',
  'borrowed',
  'read',
  'abandoned',
  'uncategorized',
];

/// The rows of the library overview: for each state of [overviewStatuses],
/// the very list its status filter opens (same ownership rules, same order),
/// so the "See the N books" link of a row announces what it opens. Empty
/// rows are dropped. A book read and lent sits in both rows, as it does under
/// both filters.
///
/// [lending] and [borrowing] mirror the loan modules: without them the status
/// menu has no such line, and the overview no such row.
List<MapEntry<String, List<Book>>> overviewSections(
  Iterable<Book> books, {
  String? explicitOwnership,
  required bool showBorrowed,
  bool lending = true,
  bool borrowing = true,
}) => [
  for (final status in overviewStatuses)
    if ((lending || status != 'lent') && (borrowing || status != 'borrowed'))
      MapEntry(
        status,
        browseBooks(
          books,
          status: status,
          explicitOwnership: explicitOwnership,
          showBorrowed: showBorrowed,
        ),
      ),
]..removeWhere((section) => section.value.isEmpty);

/// Books a shelf holds that the current ownership scope is hiding.
///
/// The library list applies the ownership axis BEFORE the shelf axis, so a
/// shelf filled entirely with books the reader does not own renders as "this
/// shelf is empty" with nothing to say why. That is not a bug in any one
/// rule: a curated list imported as a wishlist writes `owned = false` on
/// purpose, the possession view is the documented default (ADR-063), and the
/// Rust `subject_counts` scopes its badge the same way. Three deliberate
/// rules compose into a dead end, and this is what lets the empty state name
/// it and offer the way out.
///
/// Counts what switching to [OwnershipScope.all] would actually reveal, which
/// is why it measures the scope predicate rather than `owned` alone: a lent
/// book hidden by the borrowed setting comes back under "all" too. Returns 0
/// under a scope that hides nothing, where there is no dead end to explain.
int shelfBooksHiddenByOwnership({
  required Iterable<Book> books,
  required bool Function(Book book) matchesShelf,
  required String scope,
  required bool showBorrowed,
}) {
  if (scope == OwnershipScope.all) return 0;
  return books
      .where(matchesShelf)
      .where(
        (b) => !matchesOwnershipFilter(b, scope, showBorrowed: showBorrowed),
      )
      .length;
}

/// Search predicate shared by the result grid and the autocomplete dropdown.
///
/// The two MUST evaluate the same rule on the same corpus (ADR-063):
/// diverging predicates let a book appear as a suggestion while the grid
/// behind it says "no books found".
///
/// Case- and diacritic-insensitive: `rene` finds `René Barjavel`.
bool matchesSearchQuery(Book book, String query) {
  final q = foldForSearch(query);
  return foldForSearch(book.title).contains(q) ||
      (book.author != null && foldForSearch(book.author!).contains(q));
}

/// Books shown when [status] is explicitly selected in the dropdown.
///
/// The dropdown mixes two axes. "borrowed" and "lent" are possession, answered
/// by the copies; everything else is a reading status carried by the book. A
/// borrowed book you finished therefore matches both "borrowed" and "read".
///
/// Ownership is never a criterion for a reading status: a book the user read
/// without owning belongs under "read" like any other.
bool matchesStatusFilter(Book book, String status) {
  if (status == 'borrowed') return book.isBorrowed ?? false;
  if (status == 'lent') return book.isLent ?? false;
  // No reading status the picker offers: none at all, or a value from
  // another vocabulary (an inventory status kept after leaving the
  // professional mode, a token arrived by replication). The book draws the
  // neutral pill already; here it stays reachable, and in the overview.
  if (status == 'uncategorized') {
    final current = book.readingStatus;
    return current == null ||
        current == noReadingStatus ||
        !individualStatuses.any((s) => s.value == current);
  }
  // The wish can sit behind a reader's own status (see [Book.isWished]).
  if (status == 'wanting') return book.isWished;
  return book.readingStatus == status;
}

/// The readers named on the wishlist, each once, in the order the books
/// name them (oldest reader first). Feeds the per-person chips.
List<String> wishersIn(Iterable<Book> books) {
  final seen = <String>{};
  final names = <String>[];
  for (final book in books) {
    for (final name in book.wishedBy ?? const <String>[]) {
      if (seen.add(name)) names.add(name);
    }
  }
  return names;
}

/// Whether [book] belongs to [wisher]'s wishes. A null wisher means everyone.
bool matchesWisherFilter(Book book, String? wisher) =>
    wisher == null || (book.wishedBy?.contains(wisher) ?? false);
