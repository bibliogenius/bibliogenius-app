import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../utils/book_status.dart';

/// The status of a book named in words, where a card or page has room for
/// them (book page, library list). Same icon and same colours as the round
/// [StatusIconPill] on the covers, so a status looks alike wherever it shows;
/// the label is added, and a chevron when a tap opens the status picker.
///
/// The colours come from [statusBadgeColors]: an opaque ground and a dark
/// shade of the hue at 6:1 on it, so the label reads at AA (Rule A2) on any
/// theme, light or dark. The status colour itself, as text, falls under 3:1
/// on a light page for orange or green.
class StatusLabelPill extends StatelessWidget {
  /// The status to name, or null for a value outside the active vocabulary.
  final BookStatus? status;

  /// The translated name of the status, in its natural case.
  final String label;

  /// Opens the status picker; null where the status cannot be changed.
  final VoidCallback? onTap;

  const StatusLabelPill({
    super.key,
    required this.status,
    required this.label,
    this.onTap,
  });

  /// The tap target both platforms ask for, around the smaller pill.
  static const double _minTapHeight = 44;

  static const double _radius = 20;

  @override
  Widget build(BuildContext context) {
    final colors = statusBadgeColors(status);
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(_radius),
        border: statusPillCoverBorder(colors.foreground),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        // The row still reports its label's baseline (the icons have none),
        // so a caller can set the pill on the line of a title next to it.
        children: [
          _NoBaseline(
            child: Icon(
              status?.icon ?? Icons.menu_book,
              size: 16,
              color: colors.foreground,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: colors.foreground,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            _NoBaseline(
              child: Icon(
                Icons.arrow_drop_down,
                size: 18,
                color: colors.foreground,
              ),
            ),
          ],
        ],
      ),
    );

    // The label is announced once, as a button when a tap changes it; the
    // icons are decoration.
    return Semantics(
      label: label,
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: onTap == null
          ? pill
          : ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _minTapHeight),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(_radius),
                  // A Column rather than an Align: it reports the label's
                  // baseline during dry layout too, which the list card's
                  // IntrinsicHeight asks for.
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [pill],
                  ),
                ),
              ),
            ),
    );
  }
}

/// A child that offers no baseline, so its row takes the label's.
///
/// An [Icon] centres its glyph with a [Center], which cannot report a
/// baseline during dry layout: the list card measures its height with an
/// [IntrinsicHeight], and a row aligned on the title's baseline then asks
/// every pill child for one and fails. The icons are decoration, the label
/// is the line of writing.
class _NoBaseline extends SingleChildRenderObjectWidget {
  const _NoBaseline({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderNoBaseline();
}

class _RenderNoBaseline extends RenderProxyBox {
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => null;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;
}
