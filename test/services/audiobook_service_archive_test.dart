import 'dart:convert';
import 'dart:typed_data';

import 'package:bibliogenius/audio/models/audio_resource.dart';
import 'package:bibliogenius/audio/services/audiobook_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers Internet Archive searches with [archiveDocs] and fails every other
/// host, so only the Internet Archive branch of the search yields a result.
class _ArchiveOnlyAdapter implements HttpClientAdapter {
  _ArchiveOnlyAdapter(this.archiveDocs);

  final List<Map<String, dynamic>> archiveDocs;
  final List<Uri> archiveRequests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.uri.host != 'archive.org') {
      return ResponseBody.fromString('', 404);
    }
    archiveRequests.add(options.uri);
    return ResponseBody.fromString(
      jsonEncode({
        'response': {'docs': archiveDocs},
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

AudiobookService _serviceWith(_ArchiveOnlyAdapter adapter) {
  final dio = Dio()..httpClientAdapter = adapter;
  return AudiobookService(dio: dio);
}

Future<List<AudioResource>> _searchFrench(AudiobookService service) {
  return service.searchAllLanguages(
    bookId: 'book-1',
    title: "L'Albatros",
    author: 'Charles Baudelaire',
    languages: ['fr'],
  );
}

void main() {
  group('Internet Archive search', () {
    test('language filter also accepts ISO 639-2 codes', () async {
      // Many uploads, Audiocite's among them, tag French as "fre", not
      // "French": a filter on the name alone drops them.
      final adapter = _ArchiveOnlyAdapter([]);
      await _searchFrench(_serviceWith(adapter));

      expect(adapter.archiveRequests, hasLength(1));
      final query = adapter.archiveRequests.single.queryParameters['q'];
      expect(query, contains('language:(French OR fre OR fra)'));
    });

    test(
      'a French search also keeps Audiocite items with no language',
      () async {
        // Audiocite is French-only, yet some of its uploads carry no language
        // field: its collections count as French.
        final adapter = _ArchiveOnlyAdapter([]);
        await _searchFrench(_serviceWith(adapter));

        final query = adapter.archiveRequests.single.queryParameters['q'];
        expect(
          query,
          contains(
            '(language:(French OR fre OR fra) '
            'OR collection:(audiocitenet OR livre_audio))',
          ),
        );
      },
    );

    test('a search without French leaves Audiocite collections out', () async {
      final adapter = _ArchiveOnlyAdapter([]);
      await _serviceWith(adapter).searchAllLanguages(
        bookId: 'book-1',
        title: 'Hamlet',
        author: 'William Shakespeare',
        languages: ['en'],
      );

      final query = adapter.archiveRequests.single.queryParameters['q'];
      expect(query, contains('language:(English OR eng)'));
      expect(query, isNot(contains('audiocitenet')));
    });

    test(
      'an item from the Audiocite collection is credited to Audiocite',
      () async {
        final adapter = _ArchiveOnlyAdapter([
          {
            'identifier': 'charles-baudelaire-_-l-albatros',
            'title': "Charles Baudelaire - L'Albatros",
            'creator': 'Charles Baudelaire',
            'language': 'fre',
            'collection': ['audiocitenet', 'folksoundomy'],
          },
        ]);
        final results = await _searchFrench(_serviceWith(adapter));

        expect(results, hasLength(1));
        expect(results.single.source, AudioSource.audiocite);
        expect(
          results.single.streamUrl,
          'https://archive.org/details/charles-baudelaire-_-l-albatros',
        );
      },
    );

    test(
      'an item outside the Audiocite collections stays Internet Archive',
      () async {
        final adapter = _ArchiveOnlyAdapter([
          {
            'identifier': 'some-other-recording',
            'title': "L'Albatros",
            'creator': 'Charles Baudelaire',
            'language': 'French',
            'collection': ['audio_bookspoetry'],
          },
        ]);
        final results = await _searchFrench(_serviceWith(adapter));

        expect(results, hasLength(1));
        expect(results.single.source, AudioSource.archive);
      },
    );

    test('an Audiocite item is preferred over a better-ranked one', () async {
      // Searching two languages, Internet Archive ranks other French uploads
      // of "Le Horla" before Audiocite's: the credited Audiocite recording
      // should still be the one offered.
      final adapter = _ArchiveOnlyAdapter([
        {
          'identifier': 'maupassant-le-horla',
          'title': 'Le Horla de Guy de Maupassant',
          'language': 'fre',
          'collection': ['audio_bookspoetry'],
        },
        {
          'identifier': 'guy-de-maupassant-_-le-horla',
          'title': 'Guy De Maupassant - Le Horla',
          'language': 'fre',
          'collection': ['audiocitenet', 'folksoundomy'],
        },
      ]);
      final results = await _searchFrench(_serviceWith(adapter));

      expect(results.single.source, AudioSource.audiocite);
      expect(results.single.sourceId, 'guy-de-maupassant-_-le-horla');
    });

    test('an Audiocite item with no language is labelled French', () async {
      final adapter = _ArchiveOnlyAdapter([
        {
          'identifier': 'LaMortDolivierBecaille',
          'title': "La mort d'Olivier Becaille",
          'collection': ['livre_audio'],
        },
      ]);
      final results = await _searchFrench(_serviceWith(adapter));

      expect(results.single.source, AudioSource.audiocite);
      expect(results.single.language, 'fre');
    });

    test('the search asks for the collection field', () async {
      final adapter = _ArchiveOnlyAdapter([]);
      await _searchFrench(_serviceWith(adapter));

      final fields = adapter.archiveRequests.single.queryParametersAll['fl[]'];
      expect(fields?.join(','), contains('collection'));
    });
  });
}
