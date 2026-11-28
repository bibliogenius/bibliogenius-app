import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/translation_service.dart';
import 'name_link.dart';

/// The publisher of a book, as a link to the publisher page: the books of
/// the library from that publisher. A book without a publisher shows a
/// plain dash, with nothing to tap.
class PublisherLink extends StatelessWidget {
  const PublisherLink({super.key, required this.publisher, this.style});

  /// The book's `publisher` field, as stored.
  final String? publisher;

  /// Style of the dash shown when there is no publisher; the link keeps
  /// its size and weight, in the primary colour that marks a link.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final name = publisher?.trim() ?? '';
    if (name.isEmpty) return Text('-', style: style);

    final theme = Theme.of(context);
    return NameLink(
      name: name,
      maxLines: 1,
      style: (style ?? const TextStyle()).copyWith(
        color: theme.colorScheme.primary,
        fontWeight: FontWeight.w600,
      ),
      semanticLabel: TranslationService.translate(
        context,
        'publisher_page_open_semantic',
        params: {'publisher': name},
      ),
      onTap: () => context.push('/publishers/${Uri.encodeComponent(name)}'),
    );
  }
}
