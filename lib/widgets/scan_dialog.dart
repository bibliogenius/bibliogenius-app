import 'package:flutter/material.dart';

import '../models/book.dart';
import '../services/translation_service.dart';

/// Says something about a scanned book and offers one thing to do about it.
/// Without [actionKey] there is nothing to do but close. Returns true when
/// the user takes the offer.
///
/// A dialog rather than a passing message: screen readers read it out when it
/// opens, and it waits for an answer.
Future<bool> showScanDialog(
  BuildContext context, {
  required String title,
  String? message,
  String? actionKey,
}) async {
  final accepted = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(
            TranslationService.translate(
              context,
              actionKey == null ? 'close' : 'cancel',
            ),
          ),
        ),
        if (actionKey != null)
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(TranslationService.translate(context, actionKey)),
          ),
      ],
    ),
  );
  return accepted ?? false;
}

/// Says why nothing can be done with [book] and offers to open its page.
Future<bool> offerBookPage(BuildContext context, Book book, String reasonKey) =>
    showScanDialog(
      context,
      title: book.title,
      message: TranslationService.translate(context, reasonKey),
      actionKey: 'open_book_page',
    );
