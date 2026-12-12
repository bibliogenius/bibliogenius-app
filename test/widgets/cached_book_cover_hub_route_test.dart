import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/auth_service.dart';
import 'package:bibliogenius/widgets/cached_book_cover.dart';
import 'package:bibliogenius/widgets/peer_book_cover_cache_manager.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// A cover stored on the configured hub may be encrypted for the readers of
/// its library (ADR-077): the cover widget reads it through the core route,
/// and keeps the hub address as the key of the image cache, since the port
/// of the route may differ from one run to the next.
const _hub = 'https://hub.example.org';
const _cover =
    '$_hub/api/directory/0197f2a4-0000-7000-8000-00000000aaaa'
    '/covers/0197f2a4-1111-7222-8333-444455556666?v=2026-12-12T10:00:00';

Future<CachedNetworkImage> _pumpCover(
  WidgetTester tester, {
  required String imageUrl,
  bool isPeerCover = true,
}) async {
  final api = ApiService(
    AuthService(),
    baseUrl: 'http://localhost:8001',
    useFfi: true,
  );
  await tester.pumpWidget(
    Provider<ApiService>.value(
      value: api,
      child: MaterialApp(
        home: Scaffold(
          body: CachedBookCover(
            imageUrl: imageUrl,
            width: 40,
            height: 60,
            isPeerCover: isPeerCover,
            semanticLabel: null,
          ),
        ),
      ),
    ),
  );
  return tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
}

void main() {
  late int savedPort;
  setUp(() {
    savedPort = ApiService.httpPort;
    CachedBookCover.configuredHubUrl = () => _hub;
    PeerBookCoverCacheManager.resetForTest();
    PeerBookCoverCacheManager.removeFileImpl = (_) {};
    BookCoverCacheManager.resetEvictedForTest();
    BookCoverCacheManager.removeFileImpl = (_) {};
  });
  tearDown(() {
    ApiService.httpPort = savedPort;
    CachedBookCover.resetConfiguredHubUrlForTest();
  });

  final route =
      '/api/peers/hub-cover?url=${Uri.encodeQueryComponent(_cover)}';

  testWidgets('a cover of the configured hub is read through the core '
      'route', (tester) async {
    ApiService.httpPort = 8010;

    final image = await _pumpCover(tester, imageUrl: _cover);

    expect(image.imageUrl, 'http://127.0.0.1:8010$route');
  });

  testWidgets('its cache key is the hub address with its version tag, the '
      'same across two ports of the route', (tester) async {
    ApiService.httpPort = 8010;
    final first = await _pumpCover(tester, imageUrl: _cover);
    await tester.pumpWidget(const SizedBox());
    ApiService.httpPort = 8011;
    final second = await _pumpCover(tester, imageUrl: _cover);

    expect(first.imageUrl, isNot(second.imageUrl));
    expect(first.cacheKey, _cover);
    expect(second.cacheKey, _cover);
  });

  testWidgets('a cover drawn outside a peer view is routed too', (
    tester,
  ) async {
    // A borrowed book kept in the local library carries the lender's hub
    // cover address.
    ApiService.httpPort = 8010;

    final image = await _pumpCover(
      tester,
      imageUrl: _cover,
      isPeerCover: false,
    );

    expect(image.imageUrl, 'http://127.0.0.1:8010$route');
    expect(image.cacheKey, _cover);
  });

  testWidgets('an address on another host is drawn as given', (tester) async {
    const web = 'https://covers.openlibrary.org/b/isbn/1-M.jpg';

    final image = await _pumpCover(tester, imageUrl: web);

    expect(image.imageUrl, web);
    expect(image.cacheKey, isNull);
  });

  testWidgets('without a configured hub its covers are drawn as given', (
    tester,
  ) async {
    CachedBookCover.configuredHubUrl = () => null;

    final image = await _pumpCover(tester, imageUrl: _cover);

    expect(image.imageUrl, _cover);
    expect(image.cacheKey, isNull);
  });

  testWidgets('a failed load drops the entry filed under the hub address, '
      'not under the route', (tester) async {
    ApiService.httpPort = 8010;

    final image = await _pumpCover(tester, imageUrl: _cover);
    image.errorListener!(Exception('404'));

    expect(PeerBookCoverCacheManager.hasBeenEvictedThisSession(_cover), isTrue);
    expect(
      PeerBookCoverCacheManager.hasBeenEvictedThisSession(image.imageUrl),
      isFalse,
    );
  });

  testWidgets('a cover precached for its box is found by the cover', (
    tester,
  ) async {
    ApiService.httpPort = 8010;
    late BuildContext context;
    final api = ApiService(
      AuthService(),
      baseUrl: 'http://localhost:8001',
      useFfi: true,
    );
    await tester.pumpWidget(
      Provider<ApiService>.value(
        value: api,
        child: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );

    final provider = CachedBookCover.precacheProvider(context, _cover, (
      80,
      null,
    ), isPeerCover: true);
    final network = (provider as ResizeImage).imageProvider
        as CachedNetworkImageProvider;

    expect(network.url, 'http://127.0.0.1:8010$route');
    expect(network.cacheKey, _cover);
  });
}
