import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/providers/theme_provider.dart';

import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/widgets/book_completion_notice.dart';

/// The two lines the book page shows around a summary the engine adds after
/// the book was saved: the wait, then the notice with its undo. Pinned here:
/// the wait does not rely on motion, and the undo is a real tap target.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'languageCode': 'en'});
    TranslationService.setPoTranslationsForTest({
      'en': {
        'book_summary_searching': 'Looking for a summary…',
        'book_auto_added_label': 'Added automatically',
        'action_undo': 'Undo',
        'book_auto_added_undo_hint': 'Undo the automatic addition',
      },
    });
  });

  tearDown(() => TranslationService.setPoTranslationsForTest({}));

  Widget wrap(Widget child, {bool reduceMotion = false}) =>
      ChangeNotifierProvider<ThemeProvider>(
        create: (_) => ThemeProvider()..setLocaleSync(const Locale('en')),
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduceMotion),
            child: Scaffold(body: child),
          ),
        ),
      );

  testWidgets('the wait shows its text and a spinner', (tester) async {
    await tester.pumpWidget(wrap(const SummarySearchLine()));

    expect(find.text('Looking for a summary…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('with reduced motion the spinner gives way to a still icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(const SummarySearchLine(), reduceMotion: true),
    );

    expect(find.text('Looking for a summary…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.hourglass_empty), findsOneWidget);
  });

  testWidgets('the notice names what happened in words and offers undo', (
    tester,
  ) async {
    var undone = 0;
    await tester.pumpWidget(wrap(AutoAddedNotice(onUndo: () => undone++)));

    expect(find.text('Added automatically'), findsOneWidget);
    final undo = find.byKey(const Key('autoAddedUndoButton'));
    expect(find.descendant(of: undo, matching: find.text('Undo')), findsOne);

    // Heard out of context, the button still says what it undoes.
    expect(
      find.bySemanticsLabel('Undo the automatic addition'),
      findsOneWidget,
    );

    final size = tester.getSize(undo);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));

    await tester.tap(undo);
    expect(undone, 1);
  });

  testWidgets('the undo is switched off while it runs', (tester) async {
    await tester.pumpWidget(wrap(const AutoAddedNotice(onUndo: null)));

    final button = tester.widget<TextButton>(
      find.byKey(const Key('autoAddedUndoButton')),
    );
    expect(button.onPressed, isNull);
  });
}
