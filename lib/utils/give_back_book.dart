import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/copy.dart';
import '../providers/book_refresh_notifier.dart';
import '../services/api_service.dart';
import '../services/translation_service.dart';
import 'loan_return_feedback.dart';
import 'returned_book.dart';

/// Asks whether a borrowed book went back to its lender, on a page that
/// already names both.
Future<bool> confirmGiveBack(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(TranslationService.translate(context, 'confirm_return_title')),
      content: Text(
        TranslationService.translate(context, 'confirm_return_borrowed'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(TranslationService.translate(context, 'cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(TranslationService.translate(context, 'confirm')),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

Future<void> _remove(BuildContext context, ApiService api, Book book) async {
  // `deleteBook` reports a failure through the status code, not an exception.
  // The copy is gone by then: whatever happens here is not a failed return.
  var removed = false;
  try {
    removed = (await api.deleteBook(book.id!)).statusCode == 200;
  } catch (e) {
    debugPrint('Removing the returned book failed: $e');
  }
  if (!removed && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          TranslationService.translate(context, 'error_deleting_book'),
        ),
      ),
    );
  }
}

/// Gives the borrowed copy [copyId] back: tells the lender, removes the copy
/// and says how it went. The one place a borrowed book is given back from,
/// whatever screen asks for it. Throws when the copy could not be given back.
///
/// The book itself stays. With [book] and [copiesBefore], every copy it had
/// until now, offers to remove it when nothing else ties it to the library.
Future<void> giveBackBook(
  BuildContext context,
  String copyId, {
  Book? book,
  List<Copy> copiesBefore = const [],
}) async {
  final api = context.read<ApiService>();
  final refresh = context.read<BookRefreshNotifier>();
  final outcome = await api.returnBorrowedBook(copyId: copyId);
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(returnOutcomeSnackBar(context, outcome));
    // No copy at all means that they could not be read: offer nothing.
    if (book != null &&
        copiesBefore.isNotEmpty &&
        canOfferToRemove(book, copiesBefore) &&
        await askToRemoveReturnedBook(context, book) &&
        context.mounted) {
      await _remove(context, api, book);
    }
  }
  refresh.refresh();
}
