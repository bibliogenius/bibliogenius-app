import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:bibliogenius/providers/book_completion_provider.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/src/rust/api/frb.dart' as frb;

// ---------------------------------------------------------------------------
// A book is saved before the slow sources have answered; the engine completes
// it afterwards (ADR-040). What is pinned here is the app side of that: the
// fill is asked once per book, never offline and never without an ISBN, the
// "looking for a summary" state ends on its own, and what the fill added can
// be taken back.
// ---------------------------------------------------------------------------

class _FakeFfiService extends FfiService {
  _FakeFfiService() : super.forTest();

  /// One gate per requested book, completed by the test.
  final Map<String, Completer<frb.FrbBookFill>> fills = {};

  /// Every fill asked, in order, with the languages it carried.
  final List<({String bookId, List<String>? languages})> asked = [];

  /// Every undo asked, in order.
  final List<({String batchId, String bookId})> undone = [];

  @override
  Future<frb.FrbBookFill> metadataFillBook(
    String bookId, {
    List<String>? languages,
  }) {
    asked.add((bookId: bookId, languages: languages));
    return (fills[bookId] ??= Completer<frb.FrbBookFill>()).future;
  }

  bool failUndo = false;

  @override
  Future<int> metadataFillUndoBook(String batchId, String bookId) async {
    undone.add((batchId: batchId, bookId: bookId));
    if (failUndo) throw StateError('undo failed');
    return 2;
  }

  void answer(String bookId, List<String> fields) => fills[bookId]!.complete(
    frb.FrbBookFill(batchId: 'batch-$bookId', fields: fields),
  );
}

/// Lets the provider's pending futures run.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late _FakeFfiService ffi;
  late int changes;

  BookCompletionProvider build({
    bool online = true,
    Duration searchingFor = const Duration(seconds: 30),
    Duration changeCoalescing = Duration.zero,
  }) {
    final provider = BookCompletionProvider(
      ffi: ffi,
      isOnline: () async => online,
      onBookChanged: () => changes++,
      searchingFor: searchingFor,
      changeCoalescing: changeCoalescing,
    );
    addTearDown(provider.dispose);
    return provider;
  }

  setUp(() {
    ffi = _FakeFfiService();
    changes = 0;
  });

  test('a saved book with an ISBN is completed, with the languages', () async {
    final provider = build();

    provider.request('b1', isbn: '9782070368228', languages: ['fr', 'en']);
    await _settle();

    expect(ffi.asked, hasLength(1));
    expect(ffi.asked.single.bookId, 'b1');
    expect(ffi.asked.single.languages, ['fr', 'en']);
    expect(provider.isSearching('b1'), isTrue);
    expect(provider.addedTo('b1'), isNull);
  });

  test('the same book is never asked twice', () async {
    final provider = build();

    provider.request('b1', isbn: '9782070368228');
    provider.request('b1', isbn: '9782070368228');
    await _settle();
    ffi.answer('b1', const []);
    await _settle();
    provider.request('b1', isbn: '9782070368228');
    await _settle();

    expect(ffi.asked, hasLength(1));
  });

  test('a book without an ISBN is not asked about', () async {
    final provider = build();

    provider.request('b1', isbn: null);
    provider.request('b2', isbn: '  ');
    provider.request(null, isbn: '9782070368228');
    await _settle();

    expect(ffi.asked, isEmpty);
    expect(provider.isSearching('b1'), isFalse);
  });

  test('nothing is asked or shown offline, and the book can be asked '
      'again later', () async {
    final offline = build(online: false);
    offline.request('b1', isbn: '9782070368228');
    await _settle();

    expect(ffi.asked, isEmpty);
    expect(offline.isSearching('b1'), isFalse);

    // The request was not spent: once back online it goes through.
    var online = false;
    final provider = BookCompletionProvider(
      ffi: ffi,
      isOnline: () async => online,
    );
    addTearDown(provider.dispose);
    provider.request('b1', isbn: '9782070368228');
    await _settle();
    online = true;
    provider.request('b1', isbn: '9782070368228');
    await _settle();

    expect(ffi.asked, hasLength(1));
  });

  test('what the fill added is exposed, and the lists are told', () async {
    final provider = build();
    var notified = 0;
    provider.addListener(() => notified++);

    provider.request('b1', isbn: '9782070368228');
    await _settle();
    ffi.answer('b1', const ['summary', 'publisher']);
    await _settle();
    // The lists are told on a timer of their own, even a zero one.
    await _settle();

    expect(provider.isSearching('b1'), isFalse);
    expect(provider.addedTo('b1')?.fields, ['summary', 'publisher']);
    expect(provider.addedTo('b1')?.addedSummary, isTrue);
    expect(changes, 1);
    expect(notified, greaterThanOrEqualTo(2));
  });

  test('a fill that found nothing ends in silence', () async {
    final provider = build();

    provider.request('b1', isbn: '9782070368228');
    await _settle();
    ffi.answer('b1', const []);
    await _settle();

    expect(provider.isSearching('b1'), isFalse);
    expect(provider.addedTo('b1'), isNull);
    expect(changes, 0);
  });

  test('a fill that fails ends in silence', () async {
    final provider = build();

    provider.request('b1', isbn: '9782070368228');
    await _settle();
    ffi.fills['b1']!.completeError('lookup failed');
    await _settle();

    expect(provider.isSearching('b1'), isFalse);
    expect(provider.addedTo('b1'), isNull);
  });

  test('the searching state gives up on its own, a late answer still '
      'lands', () async {
    final provider = build(searchingFor: const Duration(milliseconds: 20));

    provider.request('b1', isbn: '9782070368228');
    await _settle();
    expect(provider.isSearching('b1'), isTrue);

    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(provider.isSearching('b1'), isFalse);

    ffi.answer('b1', const ['summary']);
    await _settle();
    expect(provider.addedTo('b1')?.addedSummary, isTrue);
  });

  test('undo takes back every field the fill added', () async {
    final provider = build();
    provider.request('b1', isbn: '9782070368228');
    await _settle();
    ffi.answer('b1', const ['summary', 'publisher']);
    await _settle();
    changes = 0;

    final reverted = await provider.undo('b1');
    await _settle();

    expect(reverted, 2);
    expect(ffi.undone.single, (batchId: 'batch-b1', bookId: 'b1'));
    expect(provider.addedTo('b1'), isNull);
    expect(changes, 1);
    // Undone on purpose: the book is not completed again behind the reader.
    provider.request('b1', isbn: '9782070368228');
    await _settle();
    expect(ffi.asked, hasLength(1));
  });

  test('fills landing close together tell the lists once', () async {
    // A batch scan queues its books: each fill would otherwise reload every
    // list of the app on its own.
    final provider = build(
      changeCoalescing: const Duration(milliseconds: 30),
    );
    for (final id in ['b1', 'b2', 'b3']) {
      provider.request(id, isbn: '9782070368228');
    }
    await _settle();
    for (final id in ['b1', 'b2', 'b3']) {
      ffi.answer(id, const ['summary']);
      await _settle();
    }

    expect(changes, 0, reason: 'held back until the window closes');
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(changes, 1);
    // The books themselves are not held back: their pages listen directly.
    expect(provider.addedTo('b3'), isNotNull);
  });

  test('a failed undo keeps what was added, to be tried again', () async {
    final provider = build();
    provider.request('b1', isbn: '9782070368228');
    await _settle();
    ffi.answer('b1', const ['summary']);
    await _settle();
    changes = 0;
    ffi.failUndo = true;

    expect(await provider.undo('b1'), isNull);
    expect(provider.addedTo('b1'), isNotNull);
    expect(changes, 0);
  });

  test('leaving the book page forgets the notice, not the request', () async {
    final provider = build();
    provider.request('b1', isbn: '9782070368228');
    await _settle();
    ffi.answer('b1', const ['summary']);
    await _settle();

    provider.dismiss('b1');

    expect(provider.addedTo('b1'), isNull);
    provider.request('b1', isbn: '9782070368228');
    await _settle();
    expect(ffi.asked, hasLength(1));
  });
}
