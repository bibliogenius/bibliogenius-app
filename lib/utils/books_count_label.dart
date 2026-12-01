import 'package:flutter/widgets.dart';

import '../services/translation_service.dart';

/// "12 books", the size of a section as a screen reader hears it next to its
/// title (dashboard rows, library status sections), singular for one book.
String booksCountLabel(BuildContext context, int count) =>
    TranslationService.translate(
      context,
      count == 1 ? 'dashboard_books_count' : 'dashboard_books_count_plural',
    ).replaceAll('%d', '$count');
