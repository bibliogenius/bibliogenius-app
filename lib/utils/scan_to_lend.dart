import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/repositories/book_repository.dart';
import '../data/repositories/copy_repository.dart';
import '../models/book.dart';
import '../providers/book_refresh_notifier.dart';
import '../services/translation_service.dart';
import 'books_with_isbn.dart';
import 'lend_book.dart';

/// Scans one book and lends it, without going through its page.
///
/// A book missing from the library can be added on the way; it then stays
/// there even when the loan is given up. Returns true once a loan is
/// recorded. [context] may go away as soon as this is called: the flow runs
/// on the root navigator, so a sheet can close itself around the call.
Future<bool> scanToLend(BuildContext context) async {
  final router = GoRouter.of(context);
  final root = Navigator.of(context, rootNavigator: true).context;

  final isbn = await router.push<String>('/scan');
  if (isbn == null || !root.mounted) return false;

  try {
    var book = await _findBook(root, isbn);
    if (!root.mounted) return false;
    if (book == null) {
      if (!await _offerToAdd(root) || !root.mounted) return false;
      final added = await router.push<Object?>(
        '/books/add',
        extra: {'isbn': isbn},
      );
      if (added == null || !root.mounted) return false;
      // The form returns the new book's id, but only `true` for a book added
      // through its online search, which may be another edition.
      book = added is String
          ? await root.read<BookRepository>().getBook(added)
          : await _findBook(root, isbn);
      if (!root.mounted) return false;
      if (book == null) {
        _say(root, 'scan_lend_missing_title');
        return false;
      }
    }

    final refusal = await _refusalFor(root, book);
    if (!root.mounted) return false;
    if (refusal != null) {
      if (await _offerBookPage(root, book, refusal)) {
        router.push('/books/${book.id}');
      }
      return false;
    }

    final lent = await lendBook(root, book, showTitle: true);
    if (lent && root.mounted) root.read<BookRefreshNotifier>().refresh();
    return lent;
  } catch (e) {
    // Not "missing from the library": the library could not be read.
    debugPrint('Scan to lend failed: $e');
    if (root.mounted) _say(root, 'error_loading_library');
    return false;
  }
}

void _say(BuildContext context, String key) => ScaffoldMessenger.of(
  context,
).showSnackBar(
  SnackBar(content: Text(TranslationService.translate(context, key))),
);

/// The book recorded under [isbn]. The same ISBN can sit in several records,
/// one of them in the wishlist: an owned one wins, and among those the first
/// with a copy left to lend. Throws when the library cannot be read.
Future<Book?> _findBook(BuildContext context, String isbn) async {
  final copyRepo = context.read<CopyRepository>();
  final books = await context.read<BookRepository>().getBooks();
  final matches = booksWithIsbn(books, isbn).toList();
  final owned = matches.where((b) => b.owned).toList();
  if (owned.length > 1) {
    for (final book in owned) {
      if (await _hasCopyToLend(copyRepo, book)) return book;
    }
  }
  return owned.firstOrNull ?? matches.firstOrNull;
}

Future<bool> _hasCopyToLend(CopyRepository copyRepo, Book book) async =>
    (await copyRepo.getBookCopies(book.id!)).any((c) => c.isAvailable);

/// Why [book] cannot be lent, as a translation key, under the same rules as
/// the button of its page; null when it can.
Future<String?> _refusalFor(BuildContext context, Book book) async {
  if (!book.owned) return 'scan_lend_not_owned';
  return await _hasCopyToLend(context.read<CopyRepository>(), book)
      ? null
      : 'no_available_copies';
}

Future<bool> _offerToAdd(BuildContext context) => _ask(
  context,
  title: TranslationService.translate(context, 'scan_lend_missing_title'),
  message: TranslationService.translate(context, 'scan_lend_missing_message'),
  actionKey: 'add_to_library',
);

Future<bool> _offerBookPage(BuildContext context, Book book, String reason) =>
    _ask(
      context,
      title: book.title,
      message: TranslationService.translate(context, reason),
      actionKey: 'open_book_page',
    );

/// A dialog rather than a passing message: screen readers read it out when it
/// opens, and it waits for an answer.
Future<bool> _ask(
  BuildContext context, {
  required String title,
  required String message,
  required String actionKey,
}) async {
  final accepted = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(TranslationService.translate(context, 'cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(TranslationService.translate(context, actionKey)),
        ),
      ],
    ),
  );
  return accepted ?? false;
}
