import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/copy.dart';
import '../models/loan.dart';
import '../services/translation_service.dart';
import '../utils/borrowed_copy_display.dart';

/// The loan that comes back among [loans], active loans of one book. Asks
/// only when there are several. Returns null when the user cancels.
Future<Loan?> pickReturnedLoan(BuildContext context, List<Loan> loans) => _pick(
  context,
  loans,
  titleKey: 'which_loan_returned',
  name: (loan) => loan.contactName,
  date: (loan) => loan.loanDate,
);

/// The copy that goes back to its lender among [copies], borrowed copies of
/// one book. Asks only when there are several. Returns null when the user
/// cancels.
Future<Copy?> pickCopyToGiveBack(BuildContext context, List<Copy> copies) =>
    _pick(
      context,
      copies,
      titleKey: 'which_lender_returned',
      name: (copy) => BorrowedCopyDisplay.fromCopy(copy).lenderName,
      date: (copy) => copy.acquisitionDate ?? '',
    );

/// The date tells apart two entries of the same name.
Future<T?> _pick<T>(
  BuildContext context,
  List<T> entries, {
  required String titleKey,
  required String Function(T) name,
  required String Function(T) date,
}) async {
  if (entries.length == 1) return entries.single;

  return showDialog<T>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(TranslationService.translate(context, titleKey)),
      contentPadding: const EdgeInsets.only(top: 12, bottom: 8),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final entry in entries)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(name(entry)),
                subtitle: Text(returnDateLabel(context, date(entry))),
                onTap: () => Navigator.pop(dialogContext, entry),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(TranslationService.translate(context, 'cancel')),
        ),
      ],
    ),
  );
}

/// The day of [date], an ISO date, written for the user's language.
String returnDateLabel(BuildContext context, String date) {
  final day = DateTime.tryParse(date);
  if (day == null) return date;
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.yMMMd(locale).format(day.toLocal());
}
