/// Feedback shown after a borrower-initiated return.
///
/// The backend removes the local copy whether or not it managed to tell the
/// lender, so the two outcomes are indistinguishable from the HTTP status. When
/// the lender was not reached the book stays out on loan on their side, and the
/// user is the only one who can close it: saying "returned successfully" there
/// costs them the one moment they could have acted.
library;

import 'package:flutter/material.dart';

import '../services/translation_service.dart';
import 'return_outcome.dart';

/// Foreground of both pills, pinned rather than inherited.
///
/// Material 3 draws SnackBar content in `colorScheme.onInverseSurface`, which
/// flips with the theme: on a fixed background that yields dark text on orange in
/// the dark theme, around 3.3:1. Fixing both ends keeps the pair deterministic.
const _onFeedback = Colors.white;

/// Backgrounds chosen for contrast against [_onFeedback], not for hue alone.
/// White on `Colors.green` is 2.8:1 and on `Colors.orange.shade900` 3.8:1; both
/// fail WCAG 2.1 AA for normal text. These clear it: 5.1:1 and 5.6:1.
const _successBackground = Color(0xFF2E7D32); // green.shade800
const _warningBackground = Color(0xFFBF360C); // deepOrange.shade900

/// Neutral: a reminder, neither a success nor a failure. 10.9:1.
const _reminderBackground = Color(0xFF37474F); // blueGrey.shade800

/// The SnackBar for a return, by what happened on the lender's side.
///
/// The failed case is deliberately slower to dismiss: it asks the user to do
/// something, where the success case only confirms. So is the return of a
/// book borrowed from a directory library, which sends nothing by design
/// (ADR-078 D7): it reminds the user to tell that library, without the
/// colour or the wording of a failure.
SnackBar returnOutcomeSnackBar(BuildContext context, ReturnOutcome outcome) {
  if (outcome == ReturnOutcome.directoryLoan) {
    return SnackBar(
      content: Text(
        TranslationService.translate(context, 'book_returned_directory_loan'),
        style: const TextStyle(color: _onFeedback),
      ),
      backgroundColor: _reminderBackground,
      duration: const Duration(seconds: 8),
    );
  }

  if (outcome == ReturnOutcome.lenderNotified) {
    return SnackBar(
      content: Text(
        TranslationService.translate(context, 'book_returned_success'),
        style: const TextStyle(color: _onFeedback),
      ),
      backgroundColor: _successBackground,
    );
  }

  return SnackBar(
    content: Text(
      TranslationService.translate(
        context,
        'book_returned_lender_not_notified',
      ),
      style: const TextStyle(color: _onFeedback),
    ),
    backgroundColor: _warningBackground,
    duration: const Duration(seconds: 8),
  );
}
