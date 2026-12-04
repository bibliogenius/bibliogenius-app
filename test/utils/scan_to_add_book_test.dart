import 'package:bibliogenius/utils/scan_to_add_book.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Stand-in routes: /scan pops [scanResult], /books/add records its extra
/// and pops [addResult].
GoRouter _router({
  required String? scanResult,
  required Object? addResult,
  required List<Object?> addExtras,
}) {
  Widget popper(Object? value) => Builder(
    builder: (context) => TextButton(
      onPressed: () => context.pop(value),
      child: const Text('done'),
    ),
  );
  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SizedBox()),
      GoRoute(path: '/scan', builder: (_, _) => popper(scanResult)),
      GoRoute(
        path: '/books/add',
        builder: (_, state) {
          addExtras.add(state.extra);
          return popper(addResult);
        },
      ),
    ],
  );
}

void main() {
  testWidgets('scanned ISBN opens the add-book form and returns its result', (
    tester,
  ) async {
    final extras = <Object?>[];
    final router = _router(
      scanResult: '9782070368228',
      addResult: 'new-book-id',
      addExtras: extras,
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    final result = scanThenAddBook(router);
    await tester.pumpAndSettle();
    await tester.tap(find.text('done')); // scan screen pops the ISBN
    await tester.pumpAndSettle();
    await tester.tap(find.text('done')); // add-book form saves
    await tester.pumpAndSettle();

    expect(extras, [
      {'isbn': '9782070368228'},
    ]);
    expect(await result, 'new-book-id');
  });

  testWidgets('cancelled scan does not open the add-book form', (tester) async {
    final extras = <Object?>[];
    final router = _router(
      scanResult: null,
      addResult: 'unused',
      addExtras: extras,
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    final result = scanThenAddBook(router);
    await tester.pumpAndSettle();
    await tester.tap(find.text('done'));
    await tester.pumpAndSettle();

    expect(extras, isEmpty);
    expect(await result, isNull);
  });
}
