import 'package:bibliogenius/utils/accessible_color.dart';
import 'package:bibliogenius/utils/book_status.dart';
import 'package:bibliogenius/widgets/status_label_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// The status pill that names the status in words (book page, library list):
// the same icon and colours as the round pill on the covers, plus the label.
void main() {
  const reading = BookStatus(
    value: 'reading',
    label: 'Reading',
    icon: Icons.auto_stories,
    color: Colors.blue,
  );

  Future<void> pump(
    WidgetTester tester,
    StatusLabelPill pill, {
    ThemeData? theme,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(body: Center(child: pill)),
    ),
  );

  testWidgets('shows the status icon and its label, in the badge colours', (
    tester,
  ) async {
    await pump(
      tester,
      const StatusLabelPill(status: reading, label: 'Reading'),
    );

    final colors = statusBadgeColors(reading);
    final icon = tester.widget<Icon>(find.byIcon(Icons.auto_stories));
    final text = tester.widget<Text>(find.text('Reading'));
    expect(icon.color, colors.foreground);
    expect(text.style!.color, colors.foreground);
  });

  test('every status label reads at AA on its pill, in any theme', () {
    // The pill colours do not depend on the theme: an opaque ground, so the
    // page behind (cream, white or dark) never decides the contrast.
    for (final status in [...individualStatuses, ...librarianStatuses]) {
      final colors = statusBadgeColors(status);
      expect(
        contrastRatio(colors.foreground, colors.background),
        greaterThanOrEqualTo(4.5),
        reason: status.value,
      );
    }
  });

  testWidgets('a tappable pill is a 44 px button announced once', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pump(
      tester,
      StatusLabelPill(status: reading, label: 'Reading', onTap: () => taps++),
    );

    expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
    expect(
      tester.getSize(find.byType(StatusLabelPill)).height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getSemantics(find.byType(StatusLabelPill)),
      matchesSemantics(label: 'Reading', isButton: true, hasTapAction: true),
    );

    await tester.tap(find.byType(StatusLabelPill));
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('a read-only pill has no chevron and is no button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      const StatusLabelPill(status: reading, label: 'Reading'),
    );

    expect(find.byIcon(Icons.arrow_drop_down), findsNothing);
    expect(
      tester.getSemantics(find.byType(StatusLabelPill)),
      matchesSemantics(label: 'Reading'),
    );
    handle.dispose();
  });

  testWidgets('a value outside the vocabulary gets the neutral pill', (
    tester,
  ) async {
    await pump(tester, const StatusLabelPill(status: null, label: 'Unknown'));

    expect(find.byIcon(Icons.menu_book), findsOneWidget);
  });
}
