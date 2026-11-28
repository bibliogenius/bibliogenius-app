import 'package:flutter/material.dart';

/// A name that opens its own page: an author name (ADR-061), a publisher.
///
/// Colour and weight carry the affordance persistently; the underline is an
/// accent added while the name is hovered OR keyboard-focused. A static
/// underline reads as heavy under a book title, and doubly so when two
/// co-authors each carry one.
///
/// Focus matters as much as hover here: hover is pointer-only, so without
/// the focus half a keyboard user would get nothing but the InkWell's
/// default highlight, and the two modalities would not be at parity.
/// Touch devices show neither and lose nothing, the tap ripple answers.
///
/// Stateful per name rather than one flag for a whole line, so pointing
/// at one co-author does not underline the other.
class NameLink extends StatefulWidget {
  const NameLink({
    super.key,
    required this.name,
    required this.semanticLabel,
    required this.onTap,
    this.style,
    this.maxLines,
  });

  final String name;

  /// What a screen reader announces: where the link leads, translated
  /// (Rules A1/A4).
  final String semanticLabel;

  final VoidCallback onTap;
  final TextStyle? style;

  /// Line cap, the overflow then ends in an ellipsis. Null: no cap.
  final int? maxLines;

  @override
  State<NameLink> createState() => _NameLinkState();
}

class _NameLinkState extends State<NameLink> {
  bool _hovering = false;
  bool _focused = false;

  bool get _accented => _hovering || _focused;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // `excludeSemantics` also drops the InkWell's tap, so the wrapper
    // carries it: a screen reader heard a button it could not press.
    return Semantics(
      button: true,
      excludeSemantics: true,
      onTap: widget.onTap,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovering = true),
        onExit: (_) => setState(() => _hovering = false),
        child: InkWell(
          onTap: widget.onTap,
          onFocusChange: (focused) => setState(() => _focused = focused),
          borderRadius: BorderRadius.circular(4),
          child: Text(
            widget.name,
            maxLines: widget.maxLines,
            overflow: widget.maxLines == null ? null : TextOverflow.ellipsis,
            style: _accented
                ? widget.style?.copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: theme.colorScheme.primary.withValues(
                      alpha: 0.4,
                    ),
                  )
                : widget.style,
          ),
        ),
      ),
    );
  }
}
