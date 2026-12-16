import 'dart:convert';
import 'dart:typed_data';

import 'package:bibliogenius/audio/models/audio_resource.dart';
import 'package:bibliogenius/audio/services/audiobook_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers Litteratureaudio searches with [posts] and fails every other
/// host, so only the Litteratureaudio branch of the search yields a result.
class _LitteratureAudioOnlyAdapter implements HttpClientAdapter {
  _LitteratureAudioOnlyAdapter(this.posts);

  final List<Map<String, dynamic>> posts;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.uri.host != 'www.litteratureaudio.com') {
      return ResponseBody.fromString('', 404);
    }
    return ResponseBody.fromString(
      jsonEncode(posts),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Marcel Schwob's tale "La Peste", as Litteratureaudio publishes it.
final _schwobLaPeste = {
  'id': 1,
  'slug': 'marcel-schwob-la-peste',
  'title': {'rendered': 'La Peste'},
  'meta': {
    'stream':
        'https://www.litteratureaudio.com/mp3/Marcel_Schwob_-_La_Peste.mp3',
  },
};

Future<List<AudioResource>> _search(
  String title,
  String? author, {
  Map<String, dynamic>? post,
}) {
  final dio = Dio()
    ..httpClientAdapter = _LitteratureAudioOnlyAdapter([
      post ?? _schwobLaPeste,
    ]);
  return AudiobookService(dio: dio).searchAllLanguages(
    bookId: 'book-1',
    title: title,
    author: author,
    languages: ['fr'],
  );
}

void main() {
  group('Litteratureaudio search', () {
    test('a recording by another author is not offered', () async {
      // Camus's "La Peste" once got Schwob's tale of the same title: the
      // match checked the title only.
      final results = await _search('La Peste', 'Albert Camus');

      expect(results, isEmpty);
    });

    test('a recording by the same author is offered', () async {
      final results = await _search('La Peste', 'Marcel Schwob');

      expect(results.single.source, AudioSource.litteratureaudio);
    });

    test('an author written "Last, First" still matches', () async {
      final results = await _search('La Peste', 'Schwob, Marcel');

      expect(results.single.source, AudioSource.litteratureaudio);
    });

    test('an author name starting like an article is kept whole', () async {
      // Title normalization strips leading articles ("a", "le", "des"...):
      // applied to "Apollinaire, Guillaume" it gave "pollinaire".
      final results = await _search(
        'Alcools',
        'Apollinaire, Guillaume',
        post: {
          'id': 2,
          'slug': 'guillaume-apollinaire-alcools',
          'title': {'rendered': 'Alcools'},
          'meta': {
            'stream': 'https://www.litteratureaudio.com/mp3/Alcools.mp3',
          },
        },
      );

      expect(results.single.source, AudioSource.litteratureaudio);
    });

    test('a book with no author falls back to the title alone', () async {
      final results = await _search('La Peste', null);

      expect(results.single.source, AudioSource.litteratureaudio);
    });
  });
}
