import 'package:flutter_test/flutter_test.dart';

import 'package:bibliogenius/src/rust/api/frb.dart' show FrbHubBorrowRequest;
import 'package:bibliogenius/utils/hub_borrow_request_display.dart';

/// ADR-076 D6: a sealed request the core could not open is shown as
/// "content unavailable", may be refused or cancelled, never accepted.
FrbHubBorrowRequest _request({
  String isbn = '9782070360024',
  String title = 'L’Étranger',
  String status = 'pending',
  bool sealed = true,
  bool unreadable = false,
}) => FrbHubBorrowRequest(
  id: 1,
  requesterNodeId: 'r',
  lenderNodeId: 'l',
  isbn: isbn,
  bookTitle: title,
  status: status,
  createdAt: '2026-12-11T10:00:00+00:00',
  sealed: sealed,
  unreadable: unreadable,
);

void main() {
  test('an opened request shows its title, or its ISBN without one', () {
    expect(hubBorrowRequestTitle(_request()), 'L’Étranger');
    expect(hubBorrowRequestTitle(_request(title: '')), '9782070360024');
  });

  test('an unreadable request has no title of its own', () {
    final unreadable = _request(isbn: '', title: '', unreadable: true);
    expect(hubBorrowRequestTitle(unreadable), isNull);
    expect(hubBorrowContentUnavailableKey, 'hub_borrow_content_unavailable');
  });

  test('accepting is offered for a readable pending request only', () {
    expect(canAcceptHubBorrowRequest(_request()), isTrue);
    expect(canAcceptHubBorrowRequest(_request(sealed: false)), isTrue);
    expect(canAcceptHubBorrowRequest(_request(unreadable: true)), isFalse);
    expect(canAcceptHubBorrowRequest(_request(status: 'accepted')), isFalse);
  });

  test('the core codes map to their messages', () {
    expect(hubBorrowErrorKey('borrow_duplicate'), 'hub_borrow_duplicate');
    expect(
      hubBorrowErrorKey(Exception('borrow_pending_limit')),
      'hub_borrow_pending_limit',
    );
    expect(
      hubBorrowErrorKey('borrow_unreadable'),
      'hub_borrow_content_unavailable',
    );
    expect(hubBorrowErrorKey('Network error: timeout'), isNull);
  });
}
