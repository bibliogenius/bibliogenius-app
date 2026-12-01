import 'package:flutter_test/flutter_test.dart';

import 'package:bibliogenius/providers/metadata_fill_provider.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/src/rust/api/frb.dart' as frb;

// ---------------------------------------------------------------------------
// The "undo all" bar of the completeness screen names the last campaign. A
// book completed on its own right after it was saved has a batch of its own:
// it must show in the recent list, with its per-book undo, without taking the
// bar away from the campaign of hundreds of books that ran before it.
// ---------------------------------------------------------------------------

class _FakeFfiService extends FfiService {
  _FakeFfiService(this.recent) : super.forTest();

  final List<frb.FrbFilledBook> recent;

  @override
  Future<List<frb.FrbFilledBook>> metadataFillRecent({int limit = 50}) async =>
      recent;
}

frb.FrbFilledBook _book(String id, String batchId) => frb.FrbFilledBook(
  bookId: id,
  title: 'Book $id',
  fields: [
    frb.FrbFilledField(
      journalId: id.hashCode,
      batchId: batchId,
      field: 'summary',
      value: 'A summary',
    ),
  ],
);

Future<MetadataFillProvider> _loaded(List<frb.FrbFilledBook> recent) async {
  final provider = MetadataFillProvider(ffi: _FakeFfiService(recent));
  addTearDown(provider.dispose);
  await provider.loadRecent();
  return provider;
}

void main() {
  test('a book completed on its own does not replace the campaign', () async {
    final provider = await _loaded([
      _book('single', 'batch-single'),
      _book('a', 'batch-campaign'),
      _book('b', 'batch-campaign'),
    ]);

    expect(provider.recent, hasLength(3));
    expect(provider.lastBatch, (batchId: 'batch-campaign', books: 2));
  });

  test('the newest campaign is the one offered', () async {
    final provider = await _loaded([
      _book('a', 'batch-new'),
      _book('b', 'batch-new'),
      _book('c', 'batch-old'),
      _book('d', 'batch-old'),
    ]);

    expect(provider.lastBatch, (batchId: 'batch-new', books: 2));
  });

  test('nothing but single books: no bar, each keeps its own undo', () async {
    final provider = await _loaded([
      _book('one', 'batch-one'),
      _book('two', 'batch-two'),
    ]);

    expect(provider.lastBatch, isNull);
  });
}
