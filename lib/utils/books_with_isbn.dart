import '../models/book.dart';
import 'isbn_validator.dart';

/// The books of [books] recorded under [isbn], whether either side is written
/// as an ISBN-10 or an ISBN-13, with or without hyphens.
///
/// A value with the length of an ISBN but a wrong check digit only matches
/// itself; any other value matches nothing.
Iterable<Book> booksWithIsbn(Iterable<Book> books, String isbn) {
  final key = _isbnKey(isbn);
  if (key == null) return const [];
  return books.where((b) => b.isbn != null && _isbnKey(b.isbn!) == key);
}

String? _isbnKey(String isbn) {
  final digits = isbn.replaceAll(RegExp(r'[^0-9Xx]'), '').toUpperCase();
  if (digits.length != 10 && digits.length != 13) return null;
  return IsbnValidator.canonicalKey(digits);
}
