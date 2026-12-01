import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/utils/books_count_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// "12 books" as a screen reader hears a section count, shared by the
// dashboard and the library sections.
void main() {
  setUp(() {
    TranslationService.setPoTranslationsForTest({
      'en': {
        'dashboard_books_count': '%d book',
        'dashboard_books_count_plural': '%d books',
      },
    });
  });

  tearDown(() => TranslationService.setPoTranslationsForTest({}));

  testWidgets('singular for one book, plural otherwise', (tester) async {
    late BuildContext captured;
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ChangeNotifierProvider<ThemeProvider>.value(
        value: ThemeProvider(),
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              captured = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    expect(booksCountLabel(captured, 1), '1 book');
    expect(booksCountLabel(captured, 0), '0 books');
    expect(booksCountLabel(captured, 12), '12 books');
  });
}
