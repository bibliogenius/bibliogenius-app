import 'dart:async';

import 'package:bibliogenius/providers/book_completion_provider.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/src/rust/api/frb.dart' as frb;

/// The engine's single-book fill, driven by the test: each asked book waits
/// on a gate until [answer] opens it.
class FakeBookFillFfi extends FfiService {
  FakeBookFillFfi() : super.forTest();

  final Map<String, Completer<frb.FrbBookFill>> fills = {};
  final List<String> asked = [];
  final List<({String batchId, String bookId})> undone = [];

  @override
  Future<frb.FrbBookFill> metadataFillBook(
    String bookId, {
    List<String>? languages,
  }) {
    asked.add(bookId);
    return (fills[bookId] ??= Completer<frb.FrbBookFill>()).future;
  }

  /// What the next undo answers: a count of reverted fields, or an error
  /// when null.
  int? undoAnswer = 1;

  @override
  Future<int> metadataFillUndoBook(String batchId, String bookId) async {
    undone.add((batchId: batchId, bookId: bookId));
    final answer = undoAnswer;
    if (answer == null) throw StateError('undo failed');
    return answer;
  }

  void answer(String bookId, List<String> fields) => fills[bookId]!.complete(
    frb.FrbBookFill(batchId: 'batch-$bookId', fields: fields),
  );
}

/// A completion provider that never touches the device: online by default,
/// and the fill is the fake above.
BookCompletionProvider testBookCompletionProvider(
  FakeBookFillFfi ffi, {
  bool online = true,
}) => BookCompletionProvider(ffi: ffi, isOnline: () async => online);
