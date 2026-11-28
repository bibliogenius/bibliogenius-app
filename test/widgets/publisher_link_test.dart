import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/widgets/publisher_link.dart';

/// The book-page entry point of the publisher page: the publisher value is
/// a route when there is a publisher, plain text otherwise.
void main() {
  late ThemeProvider theme;
  late List<String> visited;

  Widget harness(String? publisher) {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              Scaffold(body: PublisherLink(publisher: publisher)),
        ),
        GoRoute(
          path: '/publishers/:name',
          builder: (context, state) {
            visited.add(state.pathParameters['name'] ?? '');
            return const Scaffold(body: Text('publisher page'));
          },
        ),
      ],
    );
    return ChangeNotifierProvider<ThemeProvider>.value(
      value: theme,
      child: MaterialApp.router(routerConfig: router),
    );
  }

  setUp(() {
    visited = [];
    theme = ThemeProvider();
    TranslationService.setPoTranslationsForTest({
      'en': {'publisher_page_open_semantic': 'Books published by {publisher}'},
    });
  });

  testWidgets('a tap opens the publisher page, the name kept whole', (
    tester,
  ) async {
    await tester.pumpWidget(harness('Actes Sud / Babel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Actes Sud / Babel'));
    await tester.pumpAndSettle();

    expect(visited, ['Actes Sud / Babel']);
    expect(find.text('publisher page'), findsOneWidget);
  });

  testWidgets('announced as a button with a translated label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(harness('Gallimard'));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.byType(PublisherLink)),
      containsSemantics(
        label: 'Books published by Gallimard',
        isButton: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('no publisher: a dash, and nothing to tap', (tester) async {
    await tester.pumpWidget(harness('  '));
    await tester.pumpAndSettle();

    expect(find.text('-'), findsOneWidget);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('the name is trimmed before it travels', (tester) async {
    await tester.pumpWidget(harness(' Seuil '));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Seuil'));
    await tester.pumpAndSettle();

    expect(visited, ['Seuil']);
  });
}
