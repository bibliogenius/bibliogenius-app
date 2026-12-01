import 'package:flutter/material.dart';

import '../services/translation_service.dart';

/// The line the book page shows where a summary will land, while the engine
/// asks the slow sources for it after the book was saved (ADR-040).
///
/// The text carries the meaning on its own: the spinner is decoration, kept
/// out of the semantics tree, and replaced by a still icon when the reader
/// asked for reduced motion.
class SummarySearchLine extends StatelessWidget {
  const SummarySearchLine({super.key});

  static const double _markSize = 16;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Row(
      children: [
        ExcludeSemantics(
          child: SizedBox(
            width: _markSize,
            height: _markSize,
            child: reduceMotion
                ? Icon(Icons.hourglass_empty, size: _markSize, color: color)
                : CircularProgressIndicator(strokeWidth: 2, color: color),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            TranslationService.translate(context, 'book_summary_searching'),
            style: theme.textTheme.bodyMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// The notice under a summary the engine added on its own, with the undo
/// that takes back everything that fill wrote.
///
/// Said in words, with an icon as a second cue and nothing by colour alone.
/// The undo keeps a 48 px target although it reads as a link.
class AutoAddedNotice extends StatelessWidget {
  const AutoAddedNotice({super.key, required this.onUndo});

  /// Null while the undo runs: the button is switched off, not removed.
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(Icons.auto_awesome_outlined, size: 16, color: color),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                TranslationService.translate(context, 'book_auto_added_label'),
                style: theme.textTheme.bodySmall?.copyWith(color: color),
              ),
            ),
          ],
        ),
        TextButton(
          key: const Key('autoAddedUndoButton'),
          onPressed: onUndo,
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          // Read on its own by a screen reader moving from button to
          // button: the spoken name says what is undone.
          child: Text(
            TranslationService.translate(context, 'action_undo'),
            semanticsLabel: TranslationService.translate(
              context,
              'book_auto_added_undo_hint',
            ),
          ),
        ),
      ],
    );
  }
}
