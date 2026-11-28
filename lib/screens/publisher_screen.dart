import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/repositories/book_repository.dart';
import '../models/book.dart';
import '../models/book_sequence.dart';
import '../providers/book_refresh_notifier.dart';
import '../providers/theme_provider.dart';
import '../services/translation_service.dart';
import '../theme/app_design.dart';
import '../utils/publisher_suggestions.dart';
import '../widgets/book_cover_grid.dart';
import '../widgets/dashboard_section.dart';

/// The books of the library from one publisher, opened from a book page.
///
/// Modelled on the author page (ADR-061), without its discovery half: a
/// publisher's catalogue is too wide to suggest from, and the recommendations
/// already weigh a shared publisher.
///
/// Identity is string-keyed: the route carries the name as the book spells
/// it, and the books match through [publisherMatchKey], the key of the
/// publisher field's suggestions. Spellings that differ by case, accents or
/// spacing share a page; real variants ("Gallimard", "Gallimard Jeunesse")
/// do not.
class PublisherScreen extends StatefulWidget {
  const PublisherScreen({super.key, required this.publisherName});

  /// Display name as it appears on the book that led here.
  final String publisherName;

  @override
  State<PublisherScreen> createState() => _PublisherScreenState();
}

class _PublisherScreenState extends State<PublisherScreen> {
  List<Book>? _books;
  BookRefreshNotifier? _refresh;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // A book opened from here and edited (a cover added, a title fixed)
      // or deleted signals it on the way back: reload, or the grid would
      // keep showing the book as it was.
      _refresh = context.read<BookRefreshNotifier>()..addListener(_load);
      _load();
    });
  }

  @override
  void dispose() {
    _refresh?.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    final repository = context.read<BookRepository>();
    final key = publisherMatchKey(widget.publisherName);

    // No publisher filter crosses the FFI, so the selection happens here,
    // over the list the repository already serves.
    List<Book> books;
    try {
      books = key.isEmpty
          ? const []
          : (await repository.getBooks())
                .where((b) => publisherMatchKey(b.publisher) == key)
                .toList();
    } catch (e) {
      debugPrint('PublisherScreen: books failed: $e');
      books = const [];
    }
    if (!mounted) return;
    setState(() => _books = books);
  }

  @override
  Widget build(BuildContext context) {
    final books = _books;
    final coverExtent = context.select<ThemeProvider, double>(
      (t) => t.homeCoverExtent,
    );

    return Scaffold(
      appBar: AppBar(
        // The page IS this publisher: a heading, never a link.
        title: Semantics(header: true, child: Text(widget.publisherName)),
      ),
      body: books == null
          ? const Center(child: CircularProgressIndicator())
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDesign.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: FriezeSectionHeader(
                        icon: Icons.menu_book_outlined,
                        title: TranslationService.translate(
                          context,
                          'publisher_page_in_library',
                          params: {'count': '${books.length}'},
                        ),
                      ),
                    ),
                    if (books.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          TranslationService.translate(
                            context,
                            'publisher_page_no_local_books',
                          ),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      )
                    else
                      // Built lazily: a publisher can account for a large
                      // share of the library.
                      Expanded(
                        child: BookCoverGrid(
                          books: books,
                          coverSize: coverExtent,
                          onBookTap: (book) => context.push(
                            '/books/${book.id}',
                            extra: BookSequence.routeExtra(books, book),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
