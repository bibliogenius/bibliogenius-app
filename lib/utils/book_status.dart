import 'package:flutter/material.dart';
import '../services/translation_service.dart';

class BookStatus {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const BookStatus({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });
}

/// WCAG 2.1 AA (RGAA 3.2) contrast ratio between [a] and [b], from 1 to 21.
double textContrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (lighter, darker) = la > lb ? (la, lb) : (lb, la);
  return (lighter + 0.05) / (darker + 0.05);
}

/// Ratio a status pill's text aims for. The text is 10 px bold, which WCAG 2.1
/// AA (RGAA 3.2) holds to 4.5:1; the margin above that floor keeps it readable
/// through rounding and screen differences.
const double _pillTextContrast = 6.0;

/// How far a pill's ground moves from the status colour towards white.
const double _pillGroundLightening = 0.45;

/// Pill colours by status colour, worked out once: every card of a grid asks
/// for them. Bounded by the status palettes below, a dozen colours at most.
final Map<int, ({Color background, Color foreground})> _pillColorsCache = {};

/// Outline of a status pill drawn over a cover: a faint line of its text
/// colour, [foreground], which marks the edge of the pill where the artwork is
/// as light as its ground. The list card's pill sits on the card surface and
/// goes without.
Border statusPillCoverBorder(Color foreground) => Border.fromBorderSide(
  BorderSide(color: foreground.withValues(alpha: 0.25)),
);

/// The fill and the text colour of a status pill, shared by every card that
/// draws one (library grid, library list, dashboard) so a status wears the
/// same colours on all of them.
///
/// The fill is the status colour softened towards white: laid flat over a
/// cover, the saturated colour drew the eye before the artwork did. It stays
/// opaque, as a translucent one lets the cover underneath decide the contrast.
/// The text is a dark shade of the same hue (navy on blue, forest on green)
/// rather than black, darkened until it reaches 6:1 on that fill; black is the
/// fallback should no shade get there. A [status] outside the active
/// vocabulary (null) gets the neutral blue-grey of "no status".
({Color background, Color foreground}) statusBadgeColors(BookStatus? status) {
  final hue = (status?.color ?? Colors.blueGrey).withValues(alpha: 1);
  return _pillColorsCache.putIfAbsent(hue.toARGB32(), () {
    final fill = Color.lerp(hue, Colors.white, _pillGroundLightening)!;
    final hsl = HSLColor.fromColor(hue);
    for (var lightness = hsl.lightness; lightness > 0; lightness -= 0.01) {
      final tint = hsl.withLightness(lightness).toColor();
      if (textContrastRatio(tint, fill) >= _pillTextContrast) {
        return (background: fill, foreground: tint);
      }
    }
    return (background: fill, foreground: Colors.black);
  });
}

/// The value a book carries when the reader recorded no reading intent: they
/// own it, have not read it, are not reading it, and have not planned to.
///
/// Spelled as the empty string, never null: the column behind it is NOT NULL,
/// and a book decoded from any payload always carries the field. The Rust
/// write gate accepts it alongside the five reading statuses
/// (`models::book::NO_READING_STATUS`).
const String noReadingStatus = '';

/// Whether [value] names an actual reading status.
///
/// Badges key on this rather than on a null check: a book whose status was
/// explicitly cleared holds an empty string, and a badge built for it prints
/// an untranslated `reading_status_` and claims a state the book does not have.
bool hasReadingStatus(String? value) =>
    value != null && value != noReadingStatus;

/// Whether a card wears the reading-status pill for a book stored with
/// [status].
///
/// Never with inventory statuses on: the pill opens the status picker, which
/// would offer the cataloguing vocabulary there, and the engine refuses every
/// value of it in `books.reading_status`.
bool showsReadingStatusPill(String? status, bool useInventoryStatuses) =>
    !useInventoryStatuses && hasReadingStatus(status);

// Status options for individual/personal libraries. The last entry is the
// absence of a status, offered like any other choice: without it, clearing a
// status is only reachable by guessing that re-tapping the active chip undoes
// it.
//
// This list must offer every value the service gate stores
// (`models::book::READING_STATUSES`), not merely the ones worth advertising:
// `storableReadingStatus` keeps a book's status across an edit only when it is
// listed here and rewrites anything else to the default, so a status left out
// here is a status silently destroyed on the next save. A test in `test/utils/book_status_test.dart`
// holds the two lists together.
const List<BookStatus> individualStatuses = [
  BookStatus(
    value: 'to_read',
    label: 'to_read_status',
    icon: Icons.bookmark_border,
    color: Colors.orange,
  ),
  BookStatus(
    value: 'reading',
    label: 'currently_reading',
    icon: Icons.auto_stories,
    color: Colors.blue,
  ),
  BookStatus(
    value: 'read',
    label: 'read_status',
    icon: Icons.check_circle,
    color: Colors.green,
  ),
  // Placed next to `read`: both end a reading, and a reader looking for "I am
  // done with this one" should find the two outcomes together.
  //
  // Labelled with the display key rather than a picker-specific one: the five
  // other entries carry their own (`read_status`, `wishlist_status`...), but
  // `reading_status_abandoned` already reads "Abandonne" in all twelve
  // catalogues, and a duplicate string would only be one more thing to keep in
  // step.
  BookStatus(
    value: 'abandoned',
    label: 'reading_status_abandoned',
    icon: Icons.bookmark_remove_outlined,
    color: Colors.brown,
  ),
  BookStatus(
    value: 'wanting',
    label: 'wishlist_status',
    icon: Icons.favorite_border,
    color: Colors.red,
  ),
  BookStatus(
    value: noReadingStatus,
    label: 'no_reading_status',
    icon: Icons.remove_circle_outline,
    color: Colors.blueGrey,
  ),
];

/// The two loan states of the status menu, drawn like a reading status where
/// the library overview gives them a row. Not reading statuses: they come
/// from the copies and loans, never from `books.reading_status`. Lent takes
/// the deep orange, the plain one is "to read".
const BookStatus lentStatus = BookStatus(
  value: 'lent',
  label: 'reading_status_lent',
  icon: Icons.output,
  color: Colors.deepOrange,
);
const BookStatus borrowedStatus = BookStatus(
  value: 'borrowed',
  label: 'reading_status_borrowed',
  icon: Icons.swap_horiz,
  color: Colors.purple,
);

// Status options for librarian/professional cataloging
const List<BookStatus> librarianStatuses = [
  BookStatus(
    value: 'available',
    label: 'status_available',
    icon: Icons.check_circle_outline,
    color: Colors.green,
  ),
  BookStatus(
    value: 'checked_out',
    label: 'status_checked_out',
    icon: Icons.exit_to_app,
    color: Colors.blue,
  ),
  BookStatus(
    value: 'reference_only',
    label: 'status_reference',
    icon: Icons.lock_outline,
    color: Colors.amber,
  ),
  BookStatus(
    value: 'missing',
    label: 'status_missing',
    icon: Icons.error_outline,
    color: Colors.red,
  ),
  BookStatus(
    value: 'damaged',
    label: 'status_damaged',
    icon: Icons.build_outlined,
    color: Colors.deepOrange,
  ),
  BookStatus(
    value: 'on_order',
    label: 'status_on_order',
    icon: Icons.shopping_cart_outlined,
    color: Colors.indigo,
  ),
];

/// The `.po` key naming a raw `books.reading_status` value, or null when the
/// value belongs to no vocabulary we know.
///
/// Covers more than the five stored reading statuses on purpose: the column is
/// also reached by cr-sqlite replication and by the possession values older
/// payloads overlaid onto it, so a tally over it meets tokens the picker never
/// offers. A null return is the caller's cue to fall back on the raw token
/// rather than draw an anonymous slice.
String? readingStatusLabelKey(String status) {
  switch (status) {
    case noReadingStatus:
      return 'no_reading_status';
    case 'read':
      return 'reading_status_read';
    case 'reading':
      return 'reading_status_reading';
    case 'to_read':
      return 'reading_status_to_read';
    case 'wanting':
      return 'reading_status_wanting';
    case 'abandoned':
      return 'reading_status_abandoned';
    case 'owned':
      return 'owned_status';
    case 'lent':
      return 'reading_status_lent';
    case 'borrowed':
      return 'reading_status_borrowed';
    default:
      return null;
  }
}

/// The translated label for a raw `books.reading_status` value, falling back to
/// a readable form of the token itself for a value we cannot name.
String readingStatusLabel(BuildContext context, String status) {
  final key = readingStatusLabelKey(status);
  return key == null
      ? status.replaceAll('_', ' ')
      : TranslationService.translate(context, key);
}

/// Groups [statuses] into the buckets the reading-status chart draws.
///
/// Both spellings of "nothing recorded" fold onto one bucket: a status the
/// reader cleared is the empty string, a status absent from a decoded payload
/// is null, and drawing them apart would put two unnamed slices side by side.
Map<String, int> tallyReadingStatuses(Iterable<String?> statuses) {
  final counts = <String, int>{};
  for (final status in statuses) {
    final key = hasReadingStatus(status) ? status! : noReadingStatus;
    counts[key] = (counts[key] ?? 0) + 1;
  }
  return counts;
}

// Get status options. When useInventoryStatuses is true, returns the
// cataloguing list (available/checked_out/...); otherwise the personal
// reading list (to_read/reading/read/...).
List<BookStatus> getStatusOptions(
  BuildContext context,
  bool useInventoryStatuses,
) {
  final options = useInventoryStatuses ? librarianStatuses : individualStatuses;
  return options
      .map(
        (s) => BookStatus(
          value: s.value,
          label: TranslationService.translate(context, s.label),
          icon: s.icon,
          color: s.color,
        ),
      )
      .toList();
}

// Get BookStatus object from value
BookStatus? getStatusFromValue(
  BuildContext context,
  String value,
  bool useInventoryStatuses,
) {
  final options = getStatusOptions(context, useInventoryStatuses);
  try {
    return options.firstWhere((s) => s.value == value);
  } catch (e) {
    return null;
  }
}

/// The reading status a new book starts with.
///
/// With inventory statuses on, a book starts without one. The cataloguing
/// vocabulary (`available`, `checked_out`...) describes a copy on a shelf:
/// the engine refuses it in `books.reading_status`, and the availability it
/// expresses is already carried by the copy created with the book.
String getDefaultStatus(bool useInventoryStatuses) {
  return useInventoryStatuses ? noReadingStatus : 'to_read';
}

/// The reading status a form may send back for a book stored with [stored].
///
/// The stored value is kept whenever the engine accepts it, whatever the
/// status mode: with inventory statuses on, the form shows no reading status,
/// and a book must leave an edit with the one it came in with. Anything else
/// (a value left by an older build, a missing one) becomes the default.
String storableReadingStatus(String? stored, bool useInventoryStatuses) {
  // Older payloads spelled the wishlist status `wanted`.
  final status = stored == 'wanted' ? 'wanting' : stored;
  final storable = individualStatuses.any((s) => s.value == status);
  return storable ? status! : getDefaultStatus(useInventoryStatuses);
}

/// Show a bottom sheet to pick a reading status.
/// Returns the selected status value, or null if dismissed.
Future<String?> showReadingStatusPicker(
  BuildContext context, {
  required String? currentStatus,
  required bool useInventoryStatuses,
}) {
  final options = getStatusOptions(context, useInventoryStatuses);

  return showModalBottomSheet<String>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      final cs = Theme.of(ctx).colorScheme;
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                TranslationService.translate(
                  context,
                  'reading_status_picker_title',
                ),
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            const Divider(height: 1),
            ...options.map((status) {
              final isSelected = status.value == (currentStatus ?? '');
              return ListTile(
                leading: Icon(status.icon, color: status.color),
                title: Text(status.label),
                trailing: isSelected
                    ? Icon(Icons.check, color: cs.primary)
                    : null,
                onTap: () => Navigator.of(ctx).pop(status.value),
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}
