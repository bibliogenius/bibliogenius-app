import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/repositories/contact_repository.dart';
import '../data/repositories/copy_repository.dart';
import '../data/repositories/loan_repository.dart';
import '../models/book.dart';
import '../models/contact.dart';
import '../models/loan_recipient.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/ffi_service.dart';
import '../services/milestone_celebration.dart';
import '../services/translation_service.dart';
import '../widgets/lend_copy_picker.dart';
import '../widgets/loan_dialog.dart';

/// Loan length when the core cannot be asked for the user's setting.
const _fallbackLoanDays = 21;

/// Asks who gets [book], records the loan and says so. The one place a loan
/// starts from, whatever screen asks for it.
///
/// [showTitle] names the book in the dialog, for a caller whose own page does
/// not already show it. Returns true once a loan is recorded; false when the
/// user gave up or the loan was refused, which has then been said.
Future<bool> lendBook(
  BuildContext context,
  Book book, {
  bool showTitle = false,
}) async {
  final recipient = await showDialog<LoanRecipient>(
    context: context,
    builder: (_) => LoanDialog(bookTitle: showTitle ? book.title : null),
  );
  if (recipient == null || !context.mounted) return false;

  try {
    switch (recipient) {
      case PeerRecipient():
        return await _lendToPeer(context, book, recipient);
      case ContactRecipient(:final contact):
        return await _lendToContact(context, book, () async => contact);
      case NewContactRecipient(:final name):
        return await _lendToContact(
          context,
          book,
          () => _createBorrower(context, name),
        );
    }
  } catch (e) {
    if (context.mounted) {
      _say(
        context,
        '${TranslationService.translate(context, 'error_lending_book')}: $e',
      );
    }
    return false;
  }
}

/// The core does everything here: contact, copy, loan and notification.
Future<bool> _lendToPeer(
  BuildContext context,
  Book book,
  PeerRecipient peer,
) async {
  final response = await context.read<ApiService>().offerLoanToPeer(
    peer.peerId,
    bookId: book.id,
    isbn: book.isbn,
  );
  if (response.statusCode == 409) {
    if (context.mounted) _sayNoCopy(context);
    return false;
  }
  if (context.mounted) {
    final notified =
        response.data is Map && response.data['notification_sent'] == true;
    final suffix = notified
        ? ''
        : ' (${TranslationService.translate(context, 'loan_notification_pending')})';
    _say(
      context,
      '${TranslationService.translate(context, 'book_lent_to')} ${peer.displayName}$suffix',
    );
  }
  return true;
}

/// [resolveContact] runs last, once nothing is left to cancel: a contact it
/// creates always comes with a loan attempt.
Future<bool> _lendToContact(
  BuildContext context,
  Book book,
  Future<Contact> Function() resolveContact,
) async {
  final loanRepo = context.read<LoanRepository>();
  final copies = await context.read<CopyRepository>().getBookCopies(book.id!);
  if (!context.mounted) return false;
  if (!copies.any((c) => c.isAvailable)) {
    _sayNoCopy(context);
    return false;
  }

  final copy = await pickCopyToLend(context, copies);
  if (copy == null || !context.mounted) return false;

  final contact = await resolveContact();
  final days = await _loanDays(book.id!);
  final now = DateTime.now();
  final levelsBefore = await MilestoneCelebration.snapshot();
  await loanRepo.createLoan({
    'copy_id': copy.id,
    'contact_id': contact.id,
    'loan_date': now.toIso8601String().split('T')[0],
    'due_date': now.add(Duration(days: days)).toIso8601String().split('T')[0],
  });

  if (context.mounted) {
    // Celebrate any Lender cap crossed by this loan.
    MilestoneCelebration.celebrate(context, levelsBefore);
    _say(
      context,
      '${TranslationService.translate(context, 'book_lent_to')} ${contact.fullName}',
    );
  }
  return true;
}

Future<Contact> _createBorrower(BuildContext context, String name) async {
  final contactRepo = context.read<ContactRepository>();
  final libraryId = await context.read<AuthService>().getLibraryId();
  return contactRepo.createContact({
    'type': 'borrower',
    'name': name,
    'library_owner_id': libraryId,
    'is_active': true,
  });
}

Future<int> _loanDays(String bookId) async {
  final ffi = FfiService();
  if (!ffi.isInitialized) return _fallbackLoanDays;
  try {
    return await ffi.getEffectiveLoanDuration(bookId);
  } catch (_) {
    return _fallbackLoanDays;
  }
}

void _sayNoCopy(BuildContext context) =>
    _say(context, TranslationService.translate(context, 'no_available_copies'));

void _say(BuildContext context, String message) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(message)));
