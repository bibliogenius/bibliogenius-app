import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mock_classes.dart';

class _LibraryApi extends ApiService {
  _LibraryApi(this.isbns) : super(MockAuthService(), baseUrl: 'http://mock');

  final List<String?>? isbns;

  @override
  Future<List<Book>> getBooks({
    String? status,
    String? author,
    String? title,
    String? tag,
  }) async {
    if (isbns == null) throw Exception('library not readable');
    return [
      for (final (i, isbn) in isbns!.indexed)
        Book(id: '$i', title: 'Book $i', isbn: isbn),
    ];
  }
}

void main() {
  Future<String?> find(String isbn, List<String?>? recorded) async =>
      (await _LibraryApi(recorded).findBookByIsbn(isbn))?.id;

  test('an ISBN-13 finds the book recorded under its ISBN-10', () async {
    expect(await find('9780306406157', [null, '0306406152']), '1');
  });

  test('an ISBN-10 finds the book recorded under its ISBN-13', () async {
    expect(await find('0306406152', ['9782070368228', '9780306406157']), '1');
  });

  test('hyphens and spaces do not matter, on either side', () async {
    expect(await find('978-0-306-40615-7', ['0 306 40615 2']), '0');
    expect(await find('9780306406157', ['978-0-306-40615-7']), '0');
  });

  test('an ISBN-10 ending in X is matched, in either case', () async {
    expect(await find('9780975229804', ['097522980X']), '0');
    expect(await find('0-9752298-0-x', ['9780975229804']), '0');
  });

  test('a 979 ISBN, which has no ISBN-10, matches itself', () async {
    expect(await find('9791032305690', ['9791032305690']), '0');
  });

  test('a wrong check digit matches the same value only', () async {
    expect(await find('9780306406158', ['978-0-306-40615-8']), '0');
    expect(await find('9780306406158', ['9780306406157']), isNull);
    expect(await find('9780306406157', ['9780306406158']), isNull);
  });

  test('a value that is no ISBN matches nothing, not even itself', () async {
    expect(await find('12345', ['12345']), isNull);
    expect(await find('', ['']), isNull);
  });

  test('an unreadable library finds nothing', () async {
    expect(await find('9780306406157', null), isNull);
  });
}
