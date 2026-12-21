import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/repositories/contact_repository.dart';
import '../data/repositories/loan_repository.dart';
import '../models/loan.dart';
import '../services/api_service.dart';
import 'borrow_eligibility.dart';

/// Records that [loan] came back. The one place a return starts from,
/// whatever screen asks for it.
///
/// A loan to a connected library is closed through its request, so that the
/// library is told. Any other loan, or one whose request cannot be found with
/// certainty, is closed on this side only. Throws when the loan is not closed
/// in the end.
Future<void> returnLoan(BuildContext context, Loan loan) async {
  final loanRepo = context.read<LoanRepository>();
  final contactRepo = context.read<ContactRepository>();
  final api = context.read<ApiService>();

  final before = await loanRepo.getActiveLoans();
  // Closed meanwhile, from another device: the core refuses, and says why.
  if (before.any((l) => l.id == loan.id)) {
    final requestId = await _requestOf(loan, before, api, contactRepo);
    if (requestId != null) {
      try {
        await api.updateRequestStatus(requestId, 'returned');
      } catch (e) {
        debugPrint('Return through the request failed: $e');
      }
      // The core closes a loan only when it finds a contact bearing the
      // library's exact name, and does not say when it finds none. With two
      // copies out to that library, it may have picked the other loan: one
      // return must still close only one.
      final after = {for (final l in await loanRepo.getActiveLoans()) l.id};
      final closedOne = before.any(
        (l) => l.contactId == loan.contactId && !after.contains(l.id),
      );
      if (closedOne) return;
    }
  }
  await loanRepo.returnLoan(loan.id!);
}

/// The accepted request behind [loan]; null when it was not lent to a
/// connected library, or when it cannot be told which one.
///
/// Nothing links a loan to its request: they are matched on the library's
/// name and the book.
Future<String?> _requestOf(
  Loan loan,
  List<Loan> activeLoans,
  ApiService api,
  ContactRepository contactRepo,
) async {
  try {
    final rows = (await api.getIncomingRequests()).data as List? ?? const [];
    Map<dynamic, dynamic>? find(Iterable<dynamic> among) =>
        acceptedIncomingRequestFor(
          among.toList(),
          bookId: loan.bookId,
          isbn: loan.isbn,
        );

    var request = find(
      rows.where((r) => r is Map && r['peer_name'] == loan.contactName),
    );
    if (request == null) {
      // The library may have changed its name since. Its request is still
      // certain when this book has no other request and no other loan.
      request = find(rows);
      if (request == null ||
          find(rows.where((r) => r != request)) != null ||
          activeLoans.where((l) => l.bookId == loan.bookId).length > 1) {
        return null;
      }
    }
    // A friend can bear the name of a library, or have the book while an old
    // request was never closed.
    final contact = await contactRepo.getContact(loan.contactId);
    return contact.type == 'Library' ? request['id']?.toString() : null;
  } catch (e) {
    debugPrint('No request found for the loan: $e');
    return null;
  }
}
