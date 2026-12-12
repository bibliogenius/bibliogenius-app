import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _FakePathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _FakePathProviderPlatform(this.rootPath);

  final String rootPath;

  @override
  Future<String?> getApplicationSupportPath() async => rootPath;

  @override
  Future<String?> getTemporaryPath() async => rootPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => rootPath;
}

/// What the reader side of ADR-077 relies on in the image cache, pinned
/// here because none of it is ours: it is the behaviour of
/// flutter_cache_manager, and an upgrade that changed it would take a
/// peer's covers away whenever the hub or a key cannot be reached.
///
/// The cover widget fetches a hub cover from the core route and files it
/// under the hub address (see `cached_book_cover_hub_route_test.dart`); the
/// cache managers of the app use the same HTTP file service as this one for
/// such an address.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const hubAddress =
      'https://hub.example.org/api/directory/node-1/covers/book-1'
      '?v=2026-12-12T10:00:00';
  String routeOn(int port) =>
      'http://127.0.0.1:$port/api/peers/hub-cover'
      '?url=${Uri.encodeQueryComponent(hubAddress)}';
  const jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0xFF, 0xD9];

  late Directory root;
  late CacheManager manager;
  late http.Response Function(http.Request) answer;
  late List<Uri> asked;
  var run = 0;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('hub_cover_cache_rules');
    PathProviderPlatform.instance = _FakePathProviderPlatform(root.path);
    asked = [];
    final key = 'hubCoverCacheRules${run++}';
    manager = CacheManager(
      Config(
        key,
        repo: JsonCacheInfoRepository(databaseName: key),
        fileService: HttpFileService(
          httpClient: MockClient((request) async {
            asked.add(request.url);
            return answer(request);
          }),
        ),
      ),
    );
  });

  tearDown(() async {
    await manager.dispose();
    if (await root.exists()) await root.delete(recursive: true);
  });

  /// A cover the route served, already due for a refresh.
  Future<void> cacheAnExpiredCover() async {
    answer = (_) => http.Response.bytes(
      jpeg,
      200,
      // The library reads `max-age=0` as no statement at all (a week).
      headers: {'content-type': 'image/jpeg', 'cache-control': 'no-cache'},
    );
    await manager.getFileStream(routeOn(8010), key: hubAddress).drain<void>();
    expect(await manager.getFileFromCache(hubAddress), isNotNull);
  }

  /// What the image widget receives: the files, then the errors.
  Future<({List<FileInfo> files, List<Object> errors})> load(int port) async {
    final files = <FileInfo>[];
    final errors = <Object>[];
    await manager
        .getFileStream(routeOn(port), key: hubAddress)
        .handleError(errors.add)
        .forEach((response) {
          if (response is FileInfo) files.add(response);
        });
    return (files: files, errors: errors);
  }

  test('a cover cached under the hub address is found from another port of '
      'the route', () async {
    await cacheAnExpiredCover();
    answer = (_) => http.Response('', 503);

    final loaded = await load(8011);

    expect(loaded.files, hasLength(1));
    expect(await loaded.files.single.file.readAsBytes(), jpeg);
    expect(asked.last.port, 8011, reason: 'refreshed on the current port');
  });

  for (final status in [503, 500, 400]) {
    test('a cached cover stays when the route answers $status', () async {
      await cacheAnExpiredCover();
      answer = (_) => http.Response('', status);

      final loaded = await load(8010);

      expect(loaded.files, hasLength(1));
      expect(loaded.errors, isEmpty, reason: 'the widget hears nothing');
      expect(await manager.getFileFromCache(hubAddress), isNotNull);
    });
  }

  test('a cached cover stays when the route does not answer', () async {
    await cacheAnExpiredCover();
    answer = (_) => throw const SocketException('connection refused');

    final loaded = await load(8010);

    expect(loaded.files, hasLength(1));
    expect(loaded.errors, isEmpty);
    expect(await manager.getFileFromCache(hubAddress), isNotNull);
  });

  test('a cached cover goes when the route answers 404', () async {
    await cacheAnExpiredCover();
    answer = (_) => http.Response('', 404);

    final loaded = await load(8010);

    expect(loaded.errors, hasLength(1));
    expect(await manager.getFileFromCache(hubAddress), isNull);
  });

  test('a cover the route serves is valid for the 24 hours it announces',
      () async {
    answer = (_) => http.Response.bytes(
      jpeg,
      200,
      headers: {
        'content-type': 'image/jpeg',
        'cache-control': 'public, max-age=86400',
      },
    );
    final before = DateTime.now();

    final loaded = await load(8010);
    await load(8010);

    final validFor = loaded.files.single.validTill.difference(before);
    expect(validFor.inMinutes, inInclusiveRange(24 * 60 - 1, 24 * 60 + 1));
    expect(asked, hasLength(1), reason: 'not asked again while valid');
  });
}
