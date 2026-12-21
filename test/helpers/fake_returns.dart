import 'package:dio/dio.dart';

import 'package:bibliogenius/models/loan.dart';
import 'package:bibliogenius/utils/return_outcome.dart';

import 'mock_classes.dart';
import 'mock_repositories.dart';

/// An active loan of book `b1` by default.
Loan activeLoan(
  String id, {
  String contact = 'Ana',
  String? contactId,
  String copyId = 'c1',
  String bookId = 'b1',
  String loanDate = '2026-12-01',
}) => Loan(
  id: id,
  copyId: copyId,
  contactId: contactId ?? 'contact-$contact',
  libraryId: 1,
  loanDate: loanDate,
  dueDate: '2099-12-22',
  status: 'active',
  contactName: contact,
  bookTitle: 'Candide',
  bookId: bookId,
  isbn: '9782070368228',
);

/// Closes loans the way the core does: a loan already returned is refused.
class RecordingLoans extends MockLoanRepository {
  /// Loans closed one by one, as opposed to those a request closed.
  final List<String> returned = [];

  @override
  Future<void> returnLoan(String uuid) async {
    if (!mockLoans.any((l) => l.id == uuid)) {
      throw Exception('Loan is already returned');
    }
    returned.add(uuid);
    mockLoans = mockLoans.where((l) => l.id != uuid).toList();
  }
}

/// Incoming requests as the core handles them: `returned` closes the loan of
/// the contact bearing the peer's name, and says nothing when there is none.
mixin IncomingRequests on MockApiService {
  RecordingLoans get requestLoans;

  List<Map<String, dynamic>> requests = [];
  bool requestsUnreadable = false;
  bool updateFails = false;
  final List<(String, String)> updates = [];

  Response _answer(Object? data) => Response(
    requestOptions: RequestOptions(path: '/api/peers/requests'),
    statusCode: 200,
    data: data,
  );

  @override
  Future<Response> getIncomingRequests() async {
    if (requestsUnreadable) throw Exception('server down');
    return _answer(requests);
  }

  @override
  Future<Response> updateRequestStatus(String requestId, String status) async {
    if (updateFails) throw Exception('server down');
    updates.add((requestId, status));
    final request = requests.firstWhere((r) => r['id'] == requestId);
    request['status'] = status;
    final closed = requestLoans.mockLoans
        .where(
          (l) =>
              l.contactName == request['peer_name'] &&
              l.bookId == request['book_id'],
        )
        .firstOrNull;
    requestLoans.mockLoans = requestLoans.mockLoans
        .where((l) => l != closed)
        .toList();
    return _answer(null);
  }
}

Map<String, dynamic> acceptedRequest(
  String id, {
  String peer = 'Zoe Library',
  String bookId = 'b1',
}) => {
  'id': id,
  'status': 'accepted',
  'peer_name': peer,
  'book_id': bookId,
  'book_isbn': '9782070368228',
  'book_title': 'Candide',
};

/// Records the borrowed copies given back.
mixin GivenBack on MockApiService {
  final List<String> givenBack = [];
  ReturnOutcome returnOutcome = ReturnOutcome.lenderNotified;
  bool giveBackFails = false;

  @override
  Future<ReturnOutcome> returnBorrowedBook({required String copyId}) async {
    if (giveBackFails) throw Exception('server down');
    givenBack.add(copyId);
    return returnOutcome;
  }
}
