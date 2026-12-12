// Guard: a cover a peer published is drawn by `CachedBookCover` only.
//
// A cover stored on the hub may be encrypted for the readers of its library
// (ADR-077). `CachedBookCover` asks `CoverUrlResolver.hubCoverRoute` and
// reads such an address through the core, which decrypts it. A screen that
// hands the address to an image widget of its own shows the placeholder for
// every encrypted cover, and nothing fails: the directory catalog sheet and
// the two loan tiles shipped that way while every cover was still clear.
//
// A hub cover address is not only met in peer views: loan and request
// payloads carry it, so a borrowed book kept in the local library has one.
// The rule is therefore on the widgets, not on the screens: a network image
// is drawn outside `CachedBookCover` only at the sites listed here, none of
// which is given an address a peer published.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A network image built without `CachedBookCover`.
final _rawNetworkImage = RegExp(
  r'\b(?:CachedNetworkImage|CachedNetworkImageProvider|NetworkImage|'
  r'FadeInImage\.(?:assetNetwork|memoryNetwork))\s*\(|\bImage\.network\s*\(',
);

/// The sites allowed to, by file: how many, and what they draw. Adding a
/// site here states that its address never comes from a peer, a loan, a
/// request or the directory.
const _allowed = <String, (int, String)>{
  'lib/widgets/cached_book_cover.dart': (3, 'the one reader of covers'),
  // Avatars and decoration.
  'lib/screens/peer_detail_screen.dart': (1, 'avatar'),
  'lib/screens/network_screen.dart': (1, 'avatar'),
  'lib/screens/profile_screen.dart': (1, 'avatar'),
  'lib/widgets/genie_app_bar.dart': (1, 'avatar'),
  'lib/widgets/library_avatar.dart': (1, 'avatar'),
  'lib/widgets/avatar_customizer.dart': (1, 'avatar'),
  'lib/screens/book_copies_screen.dart': (1, 'background texture'),
  // Results of a lookup in public sources, before the book exists here.
  'lib/screens/add_book_screen.dart': (2, 'public source search results'),
  'lib/screens/scan_screen.dart': (3, 'public source lookup results'),
  'lib/screens/borrow_book_screen.dart': (2, 'public source lookup results'),
  'lib/widgets/edition_picker_sheet.dart': (1, 'public source editions'),
  'lib/widgets/work_edition_card.dart': (1, 'public source editions'),
  'lib/screens/collection/import_curated_list_screen.dart': (
    1,
    'cover of a curated list from the shipped catalogue',
  ),
};

/// A cover fetched straight from a cache manager, without a widget: it
/// lands in the entry `CachedBookCover` reads, so it must be fetched from
/// the same place and under the same key.
final _directCacheFetch = RegExp(
  r'\.(?:getSingleFile|getFileStream|getImageFile|getFile|downloadFile)\s*\(',
);

void main() {
  test('a cover is fetched from a cache manager only by the memory game '
      'check, which asks where a hub cover is read', () {
    final callers = <String, int>{};
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final path = file.path.replaceAll(r'\', '/');
      if (path.startsWith('lib/src/rust/')) continue;
      final count = _directCacheFetch
          .allMatches(file.readAsStringSync())
          .length;
      if (count > 0) callers[path] = count;
    }

    expect(callers, {'lib/services/memory_cover_check.dart': 1});

    final check = File(
      'lib/services/memory_cover_check.dart',
    ).readAsStringSync();
    expect(check, contains('CachedBookCover.hubCoverSource('));
    expect(
      RegExp(
        r'fetchCoverFile\(\s*hubCover\?\.url \?\? coverUrl,\s*'
        r'key: hubCover\?\.cacheKey,',
      ).hasMatch(check),
      isTrue,
      reason: 'the one fetch takes its address and key from that answer',
    );
  });

  test('a network image is drawn outside CachedBookCover only at the listed '
      'sites', () {
    final found = <String, int>{};
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      // Windows lists these paths with backslashes.
      final path = file.path.replaceAll(r'\', '/');
      if (path.startsWith('lib/src/rust/')) continue;
      final count = _rawNetworkImage.allMatches(file.readAsStringSync()).length;
      if (count > 0) found[path] = count;
    }

    final unexpected = <String>[
      for (final entry in found.entries)
        if (entry.value > (_allowed[entry.key]?.$1 ?? 0))
          '${entry.key}: ${entry.value} network image(s), '
              '${_allowed[entry.key]?.$1 ?? 0} allowed',
    ];
    expect(
      unexpected,
      isEmpty,
      reason:
          'Draw a cover with CachedBookCover: a cover a peer published may '
          'be encrypted on the hub (ADR-077) and only that widget reads it '
          'through the core. A new site that never receives such an address '
          'is added to the list, with what it draws.',
    );

    final stale = <String>[
      for (final entry in _allowed.entries)
        if ((found[entry.key] ?? 0) < entry.value.$1)
          '${entry.key}: ${found[entry.key] ?? 0} found, '
              '${entry.value.$1} listed',
    ];
    expect(stale, isEmpty, reason: 'lower the allowance of a site that went');
  });

  test('the screens that show covers peers published use CachedBookCover', () {
    for (final path in [
      'lib/screens/library_catalog_screen.dart',
      'lib/screens/borrow_requests_screen.dart',
      'lib/screens/peer_book_list_screen.dart',
    ]) {
      final source = File(path).readAsStringSync();
      expect(_rawNetworkImage.hasMatch(source), isFalse, reason: path);
    }
  });

  test('CachedBookCover asks the resolver for every network cover', () {
    final source = File(
      'lib/widgets/cached_book_cover.dart',
    ).readAsStringSync();

    expect(
      RegExp(r'CoverUrlResolver\.hubCoverRoute\(').allMatches(source),
      hasLength(1),
      reason: 'one place decides what goes to the core route',
    );
    // Every network image the widget builds takes its address from that
    // decision, never from the address it was given.
    final built = RegExp(
      r'\b(?:CachedNetworkImage|CachedNetworkImageProvider)\(\s*'
      r'(?:key: [^\n]*\n\s*)?(?:imageUrl: )?(\w+(?:\.\w+)?)',
    ).allMatches(source).map((m) => m.group(1)).toList();
    expect(built, ['source.url', 'resolvedUrl', 'source.url']);
  });

  test('the route the resolver names is the one the core serves', () {
    final resolver = File('lib/utils/cover_url_resolver.dart')
        .readAsStringSync();
    expect(resolver, contains("'/api/peers/hub-cover'"));
    // The core declares its routes under `/api`.

    final core = File('../bibliogenius/src/api/mod.rs');
    if (!core.existsSync()) {
      markTestSkipped('the core is not checked out next to the app');
      return;
    }
    expect(core.readAsStringSync(), contains('.route("/peers/hub-cover", get('));
  });
}
