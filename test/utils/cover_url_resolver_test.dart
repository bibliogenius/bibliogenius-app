import 'package:flutter_test/flutter_test.dart';
import 'package:bibliogenius/utils/cover_url_resolver.dart';

void main() {
  group('CoverUrlResolver.isServableRemotely', () {
    test('accepts http and https only', () {
      expect(CoverUrlResolver.isServableRemotely('http://a'), isTrue);
      expect(CoverUrlResolver.isServableRemotely('https://a'), isTrue);
      expect(
        CoverUrlResolver.isServableRemotely('/api/books/1/cover'),
        isFalse,
      );
      expect(CoverUrlResolver.isServableRemotely('/var/mobile/c.jpg'), isFalse);
      expect(CoverUrlResolver.isServableRemotely(''), isFalse);
      expect(CoverUrlResolver.isServableRemotely('file:///x'), isFalse);
    });
  });

  group('CoverUrlResolver.resolveForLocal', () {
    test('returns persisted cover URL when present', () {
      final out = CoverUrlResolver.resolveForLocal(
        coverUrl: 'https://cdn/x.jpg',
        isbn: '9781234567890',
      );
      expect(out, 'https://cdn/x.jpg');
    });

    test('falls back to OpenLibrary M when cover is null', () {
      final out = CoverUrlResolver.resolveForLocal(
        coverUrl: null,
        isbn: '9781234567890',
      );
      expect(
        out,
        'https://covers.openlibrary.org/b/isbn/9781234567890-M.jpg?default=false',
      );
    });

    test('falls back to OpenLibrary L when large requested', () {
      final out = CoverUrlResolver.resolveForLocal(
        coverUrl: null,
        isbn: '9781234567890',
        large: true,
      );
      expect(
        out,
        'https://covers.openlibrary.org/b/isbn/9781234567890-L.jpg?default=false',
      );
    });

    test('empty cover URL triggers fallback', () {
      final out = CoverUrlResolver.resolveForLocal(
        coverUrl: '',
        isbn: '9781234567890',
      );
      expect(
        out,
        'https://covers.openlibrary.org/b/isbn/9781234567890-M.jpg?default=false',
      );
    });

    test('returns null when neither cover nor ISBN are available', () {
      expect(
        CoverUrlResolver.resolveForLocal(coverUrl: null, isbn: null),
        isNull,
      );
      expect(CoverUrlResolver.resolveForLocal(coverUrl: '', isbn: ''), isNull);
      expect(
        CoverUrlResolver.resolveForLocal(coverUrl: '', isbn: null),
        isNull,
      );
    });
  });

  group('CoverUrlResolver.resolveForPeer', () {
    const peerUrl = 'http://192.168.1.10:3000';

    test('HTTP URL passes through', () {
      final out = CoverUrlResolver.resolveForPeer(
        coverUrl: 'https://hub/covers/7',
        bookId: '7',
        peerUrl: peerUrl,
      );
      expect(out, 'https://hub/covers/7');
    });

    test('/api path is routed through the local cover-proxy', () {
      final out = CoverUrlResolver.resolveForPeer(
        coverUrl: '/api/books/42/cover',
        bookId: '42',
        peerUrl: peerUrl,
      );
      final expectedPeer = Uri.encodeQueryComponent(peerUrl);
      expect(out, '/api/peers/cover-proxy?peer_url=$expectedPeer&book_id=42');
    });

    test('local filesystem path returns null (no OpenLibrary fallback)', () {
      // Key non-regression: the peer is the authoritative source of its
      // covers. Falling back to OpenLibrary here would show a different
      // image to the visitor than to the uploader.
      final out = CoverUrlResolver.resolveForPeer(
        coverUrl: '/var/mobile/cover_42.jpg',
        bookId: '42',
        peerUrl: peerUrl,
      );
      expect(out, isNull);
    });

    test('null or empty cover returns null', () {
      expect(
        CoverUrlResolver.resolveForPeer(
          coverUrl: null,
          bookId: '42',
          peerUrl: peerUrl,
        ),
        isNull,
      );
      expect(
        CoverUrlResolver.resolveForPeer(
          coverUrl: '',
          bookId: '42',
          peerUrl: peerUrl,
        ),
        isNull,
      );
    });

    test('/api path without book id returns null', () {
      final out = CoverUrlResolver.resolveForPeer(
        coverUrl: '/api/books/42/cover',
        bookId: null,
        peerUrl: peerUrl,
      );
      expect(out, isNull);
    });
  });

  // ADR-077: a cover stored on the configured hub is read through the core,
  // which decrypts it when the hub holds it encrypted.
  group('CoverUrlResolver.hubCoverRoute', () {
    const hub = 'https://hub.example.org';
    const node = '0197f2a4-0000-7000-8000-00000000aaaa';
    const book = '0197f2a4-1111-7222-8333-444455556666';
    const cover = '$hub/api/directory/$node/covers/$book?v=2026-12-12T10:00:00';

    test('a cover of the configured hub goes to the route, address and '
        'version tag included', () {
      final route = CoverUrlResolver.hubCoverRoute(cover, hubBaseUrl: hub);

      expect(route, isNotNull);
      final uri = Uri.parse('http://127.0.0.1:8000${route!}');
      expect(uri.path, '/api/peers/hub-cover');
      expect(uri.queryParameters, {'url': cover});
    });

    test('a cover without a version tag goes to the route too', () {
      const untagged = '$hub/api/directory/$node/covers/$book';
      expect(
        CoverUrlResolver.hubCoverRoute(untagged, hubBaseUrl: hub),
        '/api/peers/hub-cover?url=${Uri.encodeQueryComponent(untagged)}',
      );
    });

    test('the hub address may end with a slash or carry a path', () {
      expect(
        CoverUrlResolver.hubCoverRoute(cover, hubBaseUrl: '$hub/'),
        isNotNull,
      );
      const nested = 'https://example.org/hub';
      expect(
        CoverUrlResolver.hubCoverRoute(
          '$nested/api/directory/$node/covers/$book',
          hubBaseUrl: nested,
        ),
        isNotNull,
      );
      expect(
        CoverUrlResolver.hubCoverRoute(
          'https://example.org/api/directory/$node/covers/$book',
          hubBaseUrl: nested,
        ),
        isNull,
      );
    });

    test('an address on another host, port or scheme is left alone', () {
      const path = '/api/directory/$node/covers/$book';
      for (final other in [
        'https://other.example.org$path',
        'https://hub.example.org.evil.test$path',
        'https://hub.example.org:8443$path',
        'http://hub.example.org$path',
        // Same port as the hub, so only the scheme tells them apart.
        'http://hub.example.org:443$path',
        'https://user@hub.example.org$path',
        'https://user:secret@hub.example.org$path',
        'https://covers.openlibrary.org/b/isbn/9782070360024-M.jpg',
      ]) {
        expect(
          CoverUrlResolver.hubCoverRoute(other, hubBaseUrl: hub),
          isNull,
          reason: other,
        );
      }
    });

    test('the default port of the scheme is the hub port', () {
      expect(
        CoverUrlResolver.hubCoverRoute(
          'https://hub.example.org:443/api/directory/$node/covers/$book',
          hubBaseUrl: hub,
        ),
        isNotNull,
      );
    });

    test('a hub address that is not a cover is left alone', () {
      for (final other in [
        '$hub/api/directory/$node',
        '$hub/api/directory/$node/covers/',
        '$hub/api/directory//covers/$book',
        '$hub/api/directory/$node/covers/$book/extra',
        '$hub/api/directory/$node/covers/a.jpg',
        '$hub/api/directory/a/b/covers/$book',
        '$hub/api/other/$node/covers/$book',
        '$hub/api/directory/$node/covers/${'a' * 65}',
        '/api/directory/$node/covers/$book',
        '/api/books/42/cover',
        '/var/mobile/covers/42.jpg',
        '',
      ]) {
        expect(
          CoverUrlResolver.hubCoverRoute(other, hubBaseUrl: hub),
          isNull,
          reason: other,
        );
      }
    });

    test('without a configured hub nothing goes to the route', () {
      for (final none in <String?>[null, '', 'not a url', '/relative']) {
        expect(
          CoverUrlResolver.hubCoverRoute(cover, hubBaseUrl: none),
          isNull,
          reason: '$none',
        );
      }
    });
  });
}
