// A library reached through the relay, whose device is still listed on the
// local network although it left: its page must keep the saved address once
// the discovered one does not answer.

import 'package:bonsoir/bonsoir.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/peer_book_list_screen.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/services/mdns_service.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/src/rust/api/frb.dart'
    show FrbCatalogChangedEvent, FrbCatalogEntry, FrbHubCatalogResult;
import 'package:bibliogenius/src/rust/frb_generated.dart';
import 'package:bibliogenius/widgets/cached_book_cover.dart';

import '../helpers/mock_classes.dart';

const _nodeId = '0e0b3c3e-5a8d-4f7e-9a51-1f1f4a0a2b10';
const _relayUrl = 'relay://mailbox-of-the-neighbour';
const _lanHost = '192.168.1.64';

class _Ffi implements RustLibApi {
  @override
  Stream<FrbCatalogChangedEvent> crateApiFrbSubscribeCatalogChanges() =>
      const Stream.empty();

  @override
  Future<FrbHubCatalogResult> crateApiFrbHubDirectoryGetCatalogDetailed({
    required String nodeId,
  }) async => const FrbHubCatalogResult(entries: [], source: 'hub');

  @override
  Future<List<FrbCatalogEntry>> crateApiFrbHubDirectoryGetCatalog({
    required String nodeId,
  }) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Api extends MockApiService {
  final List<String> probed = [];

  @override
  Future<bool> checkPeerConnectivity(String url, {int timeoutMs = 2000}) async {
    probed.add(url);
    return false;
  }

  @override
  Future<String?> fetchPeerLibraryUuid(
    String peerUrl, {
    int timeoutMs = 2000,
  }) async => null;

  @override
  Future<Response> getCachedPeerBooks(String peerUrl) async => Response(
    requestOptions: RequestOptions(path: '/api/peers/cache'),
    statusCode: 200,
    data: {
      'books': <dynamic>[
        {'id': 1, 'title': 'Cached book', 'cover_url': '/api/books/1/cover'},
      ],
    },
  );
}

void main() {
  setUpAll(() => RustLib.initMock(api: _Ffi()));

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TranslationService.setPoTranslationsForTest({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/connectivity'),
          (call) async => ['wifi'],
        );
    MdnsService.peersPublisher = (_) {};
    MdnsService.resetPeersForTest();
    MdnsService.addPeerForTest(
      BonsoirService(
        name: 'Neighbour',
        type: kServiceType,
        port: 8000,
        attributes: const {'library_id': _nodeId},
      ),
      _lanHost,
    );
  });

  tearDown(() {
    MdnsService.resetPeersForTest();
    MdnsService.peersPublisher = (peers) =>
        FfiService().setPeersSeenByApp(peers);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  List<String?> coverAddresses(WidgetTester tester) => tester
      .widgetList<CachedBookCover>(find.byType(CachedBookCover))
      .map((cover) => cover.imageUrl)
      .toList();

  const coverThroughSavedAddress =
      '/api/peers/cover-proxy'
      '?peer_url=relay%3A%2F%2Fmailbox-of-the-neighbour&book_id=1';

  Future<_Api> open(WidgetTester tester) async {
    final api = _Api();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<HubDirectoryProvider>(
            create: (_) => HubDirectoryProvider(ffi: FfiService()),
          ),
          Provider<ApiService>.value(value: api),
        ],
        child: const MaterialApp(
          home: PeerBookListScreen(
            peerId: 7,
            peerName: 'Neighbour',
            peerUrl: _relayUrl,
            nodeId: _nodeId,
          ),
        ),
      ),
    );
    await settle(tester);
    return api;
  }

  testWidgets('a discovered address that does not answer is not used for the '
      'covers', (tester) async {
    final api = await open(tester);

    expect(
      api.probed,
      ['http://$_lanHost:8000'],
      reason: 'the discovered address was tried first',
    );
    expect(find.text('Cached book'), findsOneWidget);
    expect(coverAddresses(tester), [coverThroughSavedAddress]);
  });

  testWidgets('nor after a sync asked by hand finds it silent again', (
    tester,
  ) async {
    final api = await open(tester);

    await tester.tap(find.byTooltip('sync_library'));
    await settle(tester);

    expect(
      api.probed,
      ['http://$_lanHost:8000', 'http://$_lanHost:8000'],
      reason: 'the sync tried the discovered address again',
    );
    expect(coverAddresses(tester), [coverThroughSavedAddress]);
  });
}
