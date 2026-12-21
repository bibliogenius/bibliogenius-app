import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/repositories/book_repository.dart';
import '../data/repositories/copy_repository.dart';
import '../data/repositories/loan_repository.dart';
import '../models/book.dart';
import '../providers/book_refresh_notifier.dart';
import '../services/translation_service.dart';
import '../widgets/return_picker.dart';
import '../widgets/scan_dialog.dart';
import 'books_with_isbn.dart';
import 'borrowed_copy_display.dart';
import 'give_back_book.dart';
import 'return_loan.dart';

/// Scans a book the user lent and gets back, then closes its loan.
///
/// A book that is not lent but borrowed is given back instead: with one book
/// in hand, only one of the two can be meant. Returns true once the return is
/// recorded. [context] may go away as soon as this is called: the flow runs
/// on the root navigator, so a sheet can close itself around the call.
Future<bool> scanToReturn(BuildContext context) =>
    _scan(context, [_getBack, _giveBack], 'scan_return_not_lent');

/// Scans a book the user borrowed and gives back. The mirror of
/// [scanToReturn], which it falls back on for a book that is lent.
Future<bool> scanToGiveBack(BuildContext context) =>
    _scan(context, [_giveBack, _getBack], 'scan_return_not_borrowed');

/// One way a scanned book can change hands: null when it does not apply to
/// any of the books, else whether the return was recorded.
typedef _Return =
    Future<bool?> Function(BuildContext context, List<Book> books);

/// Tries [ways] in turn; when none applies, says so with [refusalKey].
Future<bool> _scan(
  BuildContext context,
  List<_Return> ways,
  String refusalKey,
) async {
  final router = GoRouter.of(context);
  final root = Navigator.of(context, rootNavigator: true).context;

  final isbn = await router.push<String>('/scan');
  if (isbn == null || !root.mounted) return false;

  try {
    // The same ISBN can sit in several records: any of them may be out.
    final books = booksWithIsbn(
      await root.read<BookRepository>().getBooks(),
      isbn,
    ).toList();
    if (!root.mounted) return false;
    if (books.isEmpty) {
      await showScanDialog(
        root,
        title: TranslationService.translate(root, 'scan_lend_missing_title'),
      );
      return false;
    }
    for (final way in ways) {
      final done = await way(root, books);
      if (done != null || !root.mounted) return done ?? false;
    }
    final book = books.where((b) => b.owned).firstOrNull ?? books.first;
    if (await offerBookPage(root, book, refusalKey)) {
      router.push('/books/${book.id}');
    }
    return false;
  } catch (e) {
    // Neither "missing" nor "not on loan": the library could not be read.
    debugPrint('Scan to return failed: $e');
    if (root.mounted) _say(root, 'error_loading_library');
    return false;
  }
}

Future<bool?> _getBack(BuildContext context, List<Book> books) async {
  final ids = {for (final book in books) book.id};
  final loans = [
    for (final loan in await context.read<LoanRepository>().getActiveLoans())
      if (ids.contains(loan.bookId)) loan,
  ];
  if (loans.isEmpty) return null;
  if (!context.mounted) return false;

  final loan = await pickReturnedLoan(context, loans);
  if (loan == null || !context.mounted) return false;
  final confirmed = await _confirm(
    context,
    title: loan.bookTitle,
    whoKey: 'lent_to',
    who: loan.contactName,
    date: loan.loanDate,
  );
  if (!confirmed || !context.mounted) return false;

  try {
    await returnLoan(context, loan);
  } catch (e) {
    debugPrint('Return of a lent book failed: $e');
    if (context.mounted) _say(context, 'error_returning_book');
    return false;
  }
  if (context.mounted) {
    _say(context, 'book_returned');
    context.read<BookRefreshNotifier>().refresh();
  }
  return true;
}

Future<bool?> _giveBack(BuildContext context, List<Book> books) async {
  final copyRepo = context.read<CopyRepository>();
  final byId = {for (final book in books) book.id: book};
  final borrowed = [
    for (final copy in await context.read<LoanRepository>().getBorrowedCopies())
      if (copy.id != null && byId.containsKey(copy.bookId)) copy,
  ];
  if (borrowed.isEmpty) return null;
  if (!context.mounted) return false;

  final copy = await pickCopyToGiveBack(context, borrowed);
  if (copy == null || !context.mounted) return false;
  final book = byId[copy.bookId]!;
  final confirmed = await _confirm(
    context,
    title: book.title,
    whoKey: 'borrowed_from',
    who: BorrowedCopyDisplay.fromCopy(copy).lenderName,
    date: copy.acquisitionDate ?? '',
  );
  if (!confirmed) return false;

  final copiesBefore = await copyRepo.getBookCopies(copy.bookId);
  if (!context.mounted) return false;
  try {
    await giveBackBook(
      context,
      copy.id!,
      book: book,
      copiesBefore: copiesBefore,
    );
  } catch (e) {
    debugPrint('Return of a borrowed book failed: $e');
    if (context.mounted) _say(context, 'error_giving_back_book');
    return false;
  }
  return true;
}

/// Shows the book, who is at the other end and since when. A borrowed copy
/// may lack the last two.
Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String whoKey,
  required String who,
  required String date,
}) => showScanDialog(
  context,
  title: title,
  message: [
    if (who.isNotEmpty)
      '${TranslationService.translate(context, whoKey)}: $who',
    if (date.isNotEmpty) returnDateLabel(context, date),
  ].join('\n'),
  actionKey: 'record_return',
);

void _say(BuildContext context, String key) => ScaffoldMessenger.of(
  context,
).showSnackBar(
  SnackBar(content: Text(TranslationService.translate(context, key))),
);
