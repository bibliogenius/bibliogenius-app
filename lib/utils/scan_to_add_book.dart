import 'package:go_router/go_router.dart';

/// Opens the scanner, then the add-book form pre-filled with the scanned ISBN.
///
/// Both routes are pushed, never `go`-ed: ScanScreen hands the ISBN back with
/// `pop()`, which throws when /scan replaced the whole stack, and a caller that
/// ignores the popped value silently drops the scan.
///
/// Returns the add-book form's result (non-null once a book was saved), or
/// null when the scan or the form was cancelled.
Future<Object?> scanThenAddBook(GoRouter router) async {
  final isbn = await router.push<String>('/scan');
  if (isbn == null) return null;
  return router.push('/books/add', extra: {'isbn': isbn});
}
