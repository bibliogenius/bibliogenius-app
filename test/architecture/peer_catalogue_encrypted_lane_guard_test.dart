// Architecture guard: the app does not read a paired library's catalogue by
// dialling the peer itself.
//
// A peer's catalogue is fetched through the local Rust backend
// (`/api/peers/proxy_search`), which tries the end-to-end encrypted lane
// first. A Dart call that dials the peer's `/api/books` directly never gives
// that lane a chance: the catalogue of a paired library then crosses the local
// network in clear even though both sides hold keys.
//
// What this guard covers, and what it does not: it is a textual scan of
// `lib/` that fails when the removed direct call comes back, under its old
// name or through the same helper or URL. It does not prove that no catalogue
// ever travels in clear: the backend itself still falls back to the peer's
// public catalogue when the encrypted lane fails or cannot be used, and a
// direct dial written another way would get past this scan.
//
// The only direct dials left are the two HTTP-mode branches of `ApiService`
// (`useFfi == false`, no local backend to route through).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const apiService = 'lib/services/api_service.dart';

  // The helper that performs the plain HTTP catalogue read.
  final directDial = RegExp(r'\b_fetchPeerCatalogWithEtag\s*\(');
  // The former screen-facing entry point that bypassed the backend.
  final bypassEntryPoint = RegExp(r'\bgetPeerBooksDelta\b');
  // A peer catalogue URL built outside ApiService.
  final catalogueUrl = RegExp(r'/api/books\?owned_only');

  String rel(File f) => f.path.replaceAll(r'\', '/');

  List<File> dartFiles() {
    final libDir = Directory('lib');
    expect(
      libDir.existsSync(),
      isTrue,
      reason:
          'Guard must run from the package root (where lib/ lives). '
          'Run it via `flutter test`.',
    );
    final files = libDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    // Self-check: an empty result must mean "no offender", not "scanned
    // nothing".
    expect(
      files.any((f) => rel(f) == apiService),
      isTrue,
      reason:
          'Scan did not find api_service.dart; the working directory or '
          'lib/ layout changed and the guard would pass vacuously.',
    );
    return files;
  }

  test('no screen or widget dials a peer catalogue in clear', () {
    final offenders = <String>[
      for (final f in dartFiles())
        if (rel(f) != apiService &&
            (catalogueUrl.hasMatch(f.readAsStringSync()) ||
                bypassEntryPoint.hasMatch(f.readAsStringSync())))
          rel(f),
    ]..sort();

    expect(
      offenders,
      isEmpty,
      reason:
          'These files read a peer catalogue without going through the '
          'local backend, so the encrypted lane is never tried. Use '
          'ApiService.getPeerBooksPage / getPeerBooksByUrl instead:\n'
          '${offenders.join('\n')}',
    );
  });

  test(
    'ApiService keeps the plain catalogue read to its HTTP-mode branches',
    () {
      final source = File(apiService).readAsStringSync();

      expect(
        bypassEntryPoint.hasMatch(source),
        isFalse,
        reason:
            'getPeerBooksDelta dialled the peer in clear from FFI mode. Do not '
            'bring it back: route catalogue reads through the local backend.',
      );

      // One declaration, one recursive call draining delta windows, and the two
      // HTTP-mode call sites (getPeerBooksByUrl, getPeerBooksPage).
      expect(
        directDial.allMatches(source).length,
        4,
        reason:
            'A new call to _fetchPeerCatalogWithEtag appeared (or one went '
            'away). Each call reads a peer catalogue over plain HTTP: it must '
            'sit behind `useFfi == false`. Update this count only after '
            'checking that.',
      );
    },
  );
}
