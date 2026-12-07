import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/widgets/book_cover_card.dart';
import 'package:bibliogenius/widgets/status_icon_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The reported bug: on narrow covers (the /books activity carousel is ~80px
// wide) the status pill is anchored right with an intrinsic width and no
// overflow handling, so a long label like "ENVIE DE LIRE" bleeds past the
// cover's left edge and gets clipped to "IVIE DE LIRE". The badge first
// collapsed to the status icon alone below a width threshold; it now does so
// at every width, the printed label hiding the artwork for what it told. The
// label stays in the tooltip and for the screen reader.
void main() {
  late ThemeProvider provider;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    provider = ThemeProvider();
    TranslationService.setPoTranslationsForTest({
      'en': {
        'reading_status_wanting': 'Envie de lire',
        'reading_status_reading': 'En cours',
      },
    });
  });

  tearDown(() => TranslationService.setPoTranslationsForTest({}));

  Future<void> pump(
    WidgetTester tester, {
    required double width,
    String status = 'wanting',
    ValueChanged<String>? onStatusChanged,
  }) {
    return tester.pumpWidget(
      ChangeNotifierProvider<ThemeProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                height: 130,
                child: BookCoverCard(
                  book: Book(
                    title: 'Le Livre',
                    owned: false,
                    readingStatus: status,
                  ),
                  onTap: () {},
                  onStatusChanged: onStatusChanged,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a narrow cover collapses the status pill to its icon', (
    tester,
  ) async {
    await pump(tester, width: 80);

    expect(find.text('ENVIE DE LIRE'), findsNothing);
    // The wanting status icon, announced for the screen reader.
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Envie de lire')), findsOneWidget);
  });

  // Regression: the ownership badge used to add a SECOND heart (filled,
  // top-left) next to the wanting status badge (outline, top-right), telling
  // the same fact twice. On surfaces rendering a status badge, the wished
  // ownership badge stands down; the desaturation still marks possession.
  testWidgets('a wanting book shows one heart, not two', (tester) async {
    await pump(tester, width: 80);

    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNothing);
  });

  testWidgets('a wide cover shows the status icon alone too', (tester) async {
    await pump(tester, width: 200);

    expect(find.text('ENVIE DE LIRE'), findsNothing);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    // The label is one hover away for pointer users, and announced.
    expect(find.byTooltip('Envie de lire'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Envie de lire')), findsOneWidget);
  });

  // The cataloguing vocabulary describes a copy and the engine refuses it on
  // a book: with inventory statuses on, the cover wears no status pill rather
  // than one that opens a picker whose every choice fails.
  testWidgets('inventory statuses leave the status pill out', (tester) async {
    await provider.setInventoryStatusesEnabled(true);
    await pump(tester, width: 200, onStatusChanged: (_) {});

    expect(find.byType(StatusIconPill), findsNothing);
  });

  // With more room around it, the icon grows a little so it stays easy to
  // spot and to press.
  testWidgets('the icon is larger on a wide cover than on a narrow one', (
    tester,
  ) async {
    await pump(tester, width: 80);
    final narrow = tester.getSize(find.byIcon(Icons.favorite_border));
    await pump(tester, width: 200);
    final wide = tester.getSize(find.byIcon(Icons.favorite_border));

    expect(wide.width, greaterThan(narrow.width));
  });

  // The pill opens the status picker: a screen reader must reach it as its own
  // button with a tap action, not as words folded into the card that opens
  // the book.
  for (final width in [80.0, 200.0]) {
    testWidgets('an editable status pill is a button the screen reader can '
        'activate (width $width)', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, width: width, onStatusChanged: (_) {});

      expect(
        tester.getSemantics(find.byType(StatusIconPill)),
        containsSemantics(
          label: 'Envie de lire',
          isButton: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });
  }

  // A reader who cleared the reading status carries an empty string, not
  // null: the value is storable since the "no status" option became real.
  // A badge there would print an untranslated `reading_status_` and claim a
  // state the book does not have.
  testWidgets('a book left without a status wears no status badge', (
    tester,
  ) async {
    await pump(tester, width: 200, status: '');

    expect(find.text('READING_STATUS_'), findsNothing);
    expect(find.byIcon(Icons.remove_circle_outline), findsNothing);
  });
}
