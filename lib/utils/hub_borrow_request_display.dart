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
  if (message.contains('borrow_no_available_copy')) {
    return 'hub_borrow_no_available_copy';
  }
  return null;
}

/// Translation key of the line shown, and read aloud, to the requester
/// under an accepted request whose loan this device did not record: the
/// request travelled in clear, could not be opened, or is not one this
/// device sealed (ADR-078 D2, D5).
const String hubBorrowLoanNotRecordedHereKey =
    'hub_borrow_loan_not_recorded_here';

/// Translation key of the message shown, and read aloud, to the lender
/// that accepted a request sent without encryption: its status changed and
/// no loan was recorded (ADR-078 D2).
const String hubBorrowAcceptedLoanNotRecordedKey =
    'hub_borrow_accepted_loan_not_recorded';

/// Whether the requester's tile of [req] says that no loan was recorded.
bool showsLoanNotRecordedHere(
  FrbHubBorrowRequest req, {
  required bool isIncoming,
}) => !isIncoming && req.status == 'accepted' && req.loanNotRecorded;

/// The title of the lender's own book that an acceptance would lend, or
/// null when the core matched none (ADR-078 D3).
String? hubBorrowLocalBookTitle(FrbHubBorrowRequest req) {
  final title = req.localBookTitle?.trim() ?? '';
  return title.isEmpty ? null : title;
}
