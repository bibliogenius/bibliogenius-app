import '../src/rust/api/frb.dart' show FrbHubBorrowRequest;

/// What the screens show of a hub borrow request (ADR-076).
///
/// A sealed request the core could not open arrives with `unreadable` set
/// and empty book fields: it is shown as "content unavailable", may be
/// refused by the lender or cancelled by the requester, never accepted
/// (ADR-076 D6).

/// Translation key of the label shown, and read aloud, in place of the
/// title of an unreadable request.
const String hubBorrowContentUnavailableKey = 'hub_borrow_content_unavailable';

/// The title to show, or null when the request is unreadable: the caller
/// then shows [hubBorrowContentUnavailableKey].
String? hubBorrowRequestTitle(FrbHubBorrowRequest req) {
  if (req.unreadable) return null;
  return req.bookTitle.isNotEmpty ? req.bookTitle : req.isbn;
}

/// Whether the lender may accept this request.
bool canAcceptHubBorrowRequest(FrbHubBorrowRequest req) =>
    req.status == 'pending' && !req.unreadable;

/// Translation key for an error the core reports when sending or answering
/// a hub borrow request, or null when the error has no dedicated message.
String? hubBorrowErrorKey(Object error) {
  final message = error.toString();
  if (message.contains('borrow_duplicate')) return 'hub_borrow_duplicate';
  if (message.contains('borrow_pending_limit')) {
    return 'hub_borrow_pending_limit';
  }
  if (message.contains('borrow_unreadable')) {
    return hubBorrowContentUnavailableKey;
  }
  return null;
}
