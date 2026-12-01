import 'package:bibliogenius/utils/accessible_color.dart';
import 'package:bibliogenius/widgets/dashboard_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// The "See all" pill writes in the accent, which follows the avatar the
// reader picked: a light accent (amber, yellow) must still read at AA.
void main() {
  for (final accent in [
    Colors.amber,
    Colors.yellow,
    Colors.cyan,
    Colors.blue,
  ]) {
    testWidgets('its label reads at AA with a $accent accent', (tester) async {
      final scheme = ColorScheme.fromSeed(
        seedColor: accent,
      ).copyWith(primary: accent, surface: Colors.white);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(colorScheme: scheme),
          home: Scaffold(
            body: Center(
              child: SeeAllLink(label: 'See all', onTap: () {}),
            ),
          ),
        ),
      );

      final ink = tester.widget<Text>(find.text('See all')).style!.color!;
      final ground = Color.alphaBlend(
        accent.withValues(alpha: 0.08),
        scheme.surface,
      );
      expect(contrastRatio(ink, ground), greaterThanOrEqualTo(4.5));
      final arrow = tester.widget<Icon>(
        find.byIcon(Icons.arrow_forward_rounded),
      );
      expect(arrow.color, ink);
    });
  }

  // On the library home the link sits on the cream page, not on a white
  // card: the page, a shade darker, must not pull the label under AA.
  // Blue is the default accent: computed on the white card alone it landed
  // at 4.43:1 on the cream page.
  for (final accent in [Colors.blue, Colors.red]) {
    testWidgets('its label stays at AA on a page darker than the card '
        '($accent)', (tester) async {
      const cream = Color(0xFFFDFBF7);
      final scheme = ColorScheme.fromSeed(
        seedColor: accent,
      ).copyWith(primary: accent, surface: Colors.white);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(colorScheme: scheme, scaffoldBackgroundColor: cream),
          home: Scaffold(
            body: Center(child: SeeAllLink(label: 'See all', onTap: () {})),
          ),
        ),
      );

      final ink = tester.widget<Text>(find.text('See all')).style!.color!;
      final ground = Color.alphaBlend(accent.withValues(alpha: 0.08), cream);
      expect(contrastRatio(ink, ground), greaterThanOrEqualTo(4.5));
    });
  }

  // A slim pill beside a section title, inside a 44 px tap target.
  testWidgets('a slim pill inside a 44 px tap target', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SeeAllLink(label: 'See all', onTap: () => taps++),
          ),
        ),
      ),
    );

    final link = tester.getRect(find.byType(SeeAllLink));
    final pill = tester.getRect(
      find
          .ancestor(of: find.text('See all'), matching: find.byType(Container))
          .first,
    );
    expect(link.height, greaterThanOrEqualTo(44));
    expect(pill.height, lessThanOrEqualTo(34));

    // Just above the visible pill, still inside the target.
    await tester.tapAt(Offset(pill.center.dx, (link.top + pill.top) / 2));
    expect(taps, 1);
  });

  testWidgets('a section context reaches the screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SeeAllLink(
            label: 'See all',
            semanticsLabel: 'See all, Reading',
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('See all, Reading'), findsOneWidget);
    handle.dispose();
  });
}
