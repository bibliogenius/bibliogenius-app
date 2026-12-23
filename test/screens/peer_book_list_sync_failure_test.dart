// What the page of a library says when a sync fails: a translated message
// and never the text of the exception, and no fresh "synced" label over
// books that come from the copy kept on this device.

import 'dart:async';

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
import 'package:bibliogenius/services/online_services_consent.dart';
import 'package:bibliogenius/services/peer_sync_error.dart'
    show connectionPendingCode;
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/src/rust/api/frb.dart'
    show FrbCatalogChangedEvent, FrbCatalogEntry, FrbHubCatalogResult;
import 'package:bibliogenius/src/rust/frb_generated.dart';

import '../helpers/mock_classes.dart';

const _nodeId = '0e0b3c3e-5a8d-4f7e-9a51-1f1f4a0a2b10';

class _Ffi implements RustLibApi {
  StreamController<FrbCatalogChangedEvent> changes = StreamController();

  /// Where the hub catalogue of the library comes from: "hub" or "cache".
  String hubSource = 'hub';

  /// When set, the hub catalogue only comes back once this completes.
  Completer<void>? hubGate;

  @override
  Stream<FrbCatalogChangedEvent> crateApiFrbSubscribeCatalogChanges() =>
      changes.stream;

  @override
  Future<String> crateApiFrbTryPeerCatalogDeltaDetailed({
    required int peerId,
  }) async => 'applied:0';

  @override
  Future<FrbHubCatalogResult> crateApiFrbHubDirectoryGetCatalogDetailed({
    required String nodeId,
  }) async {
    await hubGate?.future;
    return FrbHubCatalogResult(
      entries: const [
        FrbCatalogEntry(isbn: '9782070360024', title: 'Kept book'),
      ],
      source: hubSource,
      errorCode: hubSource == 'cache' ? 'follow_required' : null,
    );
  }

  @override
  Future<List<FrbCatalogEntry>> crateApiFrbHubDirectoryGetCatalog({
    required String nodeId,
  }) async {
    await hubGate?.future;
    return const [FrbCatalogEntry(isbn: '9782070360024', title: 'Kept book')];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Api extends MockApiService {
  _Api({required this.online, required this.refusal, this.cached = false});

  /// Whether a book of the library is already kept on this device.
  final bool cached;

  final bool online;

  /// The error the library answers a catalogue request with.
  final String refusal;

  @override
  Future<bool> checkPeerConnectivity(
    String url, {
    int timeoutMs = 2000,
  }) async => online;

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
        if (cached) {'id': 1, 'title': 'Cached book'},
      ],
    },
  );

  @override
  Future<Response> getPeerBooksPage(
    String peerUrl, {
    int page = 0,
    int limit = 20,
  }) async {
    final options = RequestOptions(path: '/api/peers/proxy_search');
    throw DioException(
      requestOptions: options,
      response: Response(
        requestOptions: options,
        statusCode: 403,
        data: {'error': refusal},
      ),
    );
  }
}

void main() {
  final ffi = _Ffi();
  setUpAll(() => RustLib.initMock(api: ffi));

  setUp(() {
    ffi.changes = StreamController();
    ffi.hubSource = 'hub';
    ffi.hubGate = null;
    addTearDown(ffi.changes.close);
    SharedPreferences.setMockInitialValues({
      OnlineServicesConsent.prefKey: 'granted',
    });
    // An empty catalogue makes translate() return the key.
    TranslationService.setPoTranslationsForTest({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/connectivity'),
          (call) async => ['wifi'],
        );
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    required bool online,
    String? nodeId,
    String refusal = 'Pairing ended',
    bool cached = false,
  }) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<HubDirectoryProvider>(
            create: (_) => HubDirectoryProvider(ffi: FfiService()),
          ),
          Provider<ApiService>.value(
            value: _Api(online: online, refusal: refusal, cached: cached),
          ),
        ],
        child: MaterialApp(
          home: PeerBookListScreen(
            peerId: 7,
            peerName: 'Neighbour',
            peerUrl: 'http://192.168.1.20:8000',
            nodeId: nodeId,
          ),
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets('a sync that fails shows a translated message, not the '
      'exception', (tester) async {
    await open(tester, online: true);

    await tester.tap(find.byTooltip('sync_library'));
    await settle(tester);

    expect(find.text('sync_failed'), findsOneWidget);
    expect(find.textContaining('DioException'), findsNothing);
    expect(find.textContaining('Pairing ended'), findsNothing);
  });

  testWidgets('books from the copy kept on this device are not shown as '
      'just synced', (tester) async {
    ffi.hubSource = 'cache';

    await open(tester, online: false, nodeId: _nodeId);

    expect(find.text('Kept book'), findsOneWidget);
    expect(find.text('synced_just_now'), findsNothing);
  });

  testWidgets('a hub catalogue that comes back late does not fill the page '
      'of a library that has not accepted ours', (tester) async {
    ffi.hubSource = 'cache';
    final gate = ffi.hubGate = Completer<void>();

    await open(
      tester,
      online: true,
      nodeId: _nodeId,
      refusal: connectionPendingCode,
    );
    expect(find.text('connection_pending_approval'), findsOneWidget);

    gate.complete();
    await settle(tester);

    expect(find.text('Kept book'), findsNothing);
    expect(find.text('connection_pending_approval'), findsOneWidget);
  });

  testWidgets('nor does it add books to that page when a cached book was '
      'shown first', (tester) async {
    ffi.hubGate = Completer<void>();

    await open(
      tester,
      online: true,
      nodeId: _nodeId,
      refusal: connectionPendingCode,
      cached: true,
    );
    expect(find.text('connection_pending_approval'), findsOneWidget);

    ffi.hubGate!.complete();
    await settle(tester);

    expect(find.text('Kept book'), findsNothing);
    expect(find.text('connection_pending_approval'), findsOneWidget);
  });

  testWidgets('books read from the hub are shown as just synced', (
    tester,
  ) async {
    await open(tester, online: false, nodeId: _nodeId);

    expect(find.text('Kept book'), findsOneWidget);
    expect(find.text('synced_just_now'), findsOneWidget);
  });
}
