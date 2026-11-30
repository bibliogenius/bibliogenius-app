import 'package:flutter/material.dart';

import '../utils/book_status.dart';

/// The status of a book drawn over its cover: the status icon alone, on a
/// round pill in the colours of [statusBadgeColors]. A printed label hid the
/// artwork for what it told; it stays one hover away in the tooltip, and
/// reaches the screen reader (Rule A1).
class StatusIconPill extends StatelessWidget {
  /// The status to draw, or null for a value outside the active vocabulary.
  final BookStatus? status;

  /// The translated name of the status, in its natural case.
  final String label;

  /// Opens the status picker; null where the status cannot be changed.
  final VoidCallback? onTap;

  /// Whether the cover leaves room for the larger pill. A narrow cover (under
  /// 120 px) gets the smaller one.
  final bool roomy;

  const StatusIconPill({
    super.key,
    required this.status,
    required this.label,
    this.onTap,
    this.roomy = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = statusBadgeColors(status);
    return Semantics(
      label: label,
      button: onTap != null,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.all(roomy ? 5 : 4),
            decoration: BoxDecoration(
              color: colors.background,
              shape: BoxShape.circle,
              border: statusPillCoverBorder(colors.foreground),
            ),
            child: Icon(
              status?.icon ?? Icons.menu_book,
              size: roomy ? 14 : 12,
              color: colors.foreground,
            ),
          ),
        ),
      ),
    );
  }
}
