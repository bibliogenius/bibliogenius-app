import 'package:flutter/material.dart';

import '../models/copy.dart';
import '../services/translation_service.dart';

/// The copy to lend among [copies], every copy of the book in the order of
/// the copies screen. At least one must be available.
///
/// Asks only when the answer can help: several copies are available and at
/// least one carries a note to tell them apart. Otherwise the first available
/// one is taken. Returns null when the user cancels.
Future<Copy?> pickCopyToLend(BuildContext context, List<Copy> copies) async {
  final available = [
    for (final (index, copy) in copies.indexed)
      if (copy.isAvailable) (number: index + 1, copy: copy),
  ];
  if (available.length == 1 ||
      !available.any((entry) => _noteOf(entry.copy) != null)) {
    return available.first.copy;
  }

  String t(String key) => TranslationService.translate(context, key);
  return showDialog<Copy>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(t('which_copy_to_lend')),
      contentPadding: const EdgeInsets.only(top: 12, bottom: 8),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final (:number, :copy) in available)
              ListTile(
                leading: const Icon(Icons.book_outlined),
                title: Text('${t('copy_label')} $number'),
                subtitle: _details(copy, t('acquisition_date')),
                onTap: () => Navigator.pop(dialogContext, copy),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(t('cancel')),
        ),
      ],
    ),
  );
}

Widget? _details(Copy copy, String dateLabel) {
  final date = copy.acquisitionDate?.trim() ?? '';
  final lines = [?_noteOf(copy), if (date.isNotEmpty) '$dateLabel: $date'];
  return lines.isEmpty ? null : Text(lines.join('\n'));
}

String? _noteOf(Copy copy) {
  final note = copy.notes?.trim() ?? '';
  return note.isEmpty ? null : note;
}
