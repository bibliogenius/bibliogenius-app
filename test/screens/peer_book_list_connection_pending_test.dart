// A paired library that has not accepted ours yet used to open on "no books
// found", as if it were empty. The screen now says the connection waits for
// the owner's approval.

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
import 'package:bibliogenius/services/peer_sync_error.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/src/rust/api/frb.dart' show FrbCatalogChangedEvent;
import 'package:bibliogenius/src/rust/frb_generated.dart';
import 'package:bibliogenius/widgets/network_empty_state.dart';

import '../helpers/mock_classes.dart';

/// The screen listens to catalogue changes from the moment it opens; a test
/// feeds them through [changes]. A delta sync applies nothing.
class _Ffi implements RustLibApi {
  StreamController<FrbCatalogChangedEvent> changes = StreamController();

  @override
  Stream<FrbCatalogChangedEvent> crateApiFrbSubscribeCatalogChanges() =>
      changes.stream;

  @override
  Future<String> crateApiFrbTryPeerCatalogDeltaDetailed({
    required int peerId,
  }) async => 'applied:0';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DioException _answer(int status, String error) {
  final options = RequestOptions(path: '/api/peers/proxy_search');
  return DioException(
    requestOptions: options,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: {'error': error},
    ),
  );
}

/// A library that answers on the network and refuses with [failure].
class _RefusingApi extends MockApiService {
  _RefusingApi(this.failure);

  final DioException failure;

  @override
  Future<bool> checkPeerConnectivity(
    String url, {
    int timeoutMs = 2000,
  }) async => true;

  @override
  Future<String?> fetchPeerLibraryUuid(
    String peerUrl, {
    int timeoutMs = 2000,
  }) async => null;

  @override
  Future<Response> getCachedPeerBooks(String peerUrl) async => Response(
    requestOptions: RequestOptions(path: '/api/peers/cache'),
    statusCode: 200,
    data: {'books': <dynamic>[]},
  );

  @override
  Future<Response> getPeerBooksPage(
    String peerUrl, {
    int page = 0,
    int limit = 20,
  }) async => throw failure;
}

void main() {
  final ffi = _Ffi();
  setUpAll(() => RustLib.initMock(api: ffi));

  setUp(() {
    ffi.changes = StreamController();
    addTearDown(ffi.changes.close);
    SharedPreferences.setMockInitialValues({});
    // An empty catalogue makes translate() return the key.
    TranslationService.setPoTranslationsForTest({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/connectivity'),
          (call) async => ['wifi'],
        );
  });

  Future<void> open(
    WidgetTester tester, {
    required DioException failure,
    int peerId = 7,
  }) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<HubDirectoryProvider>(
            create: (_) => HubDirectoryProvider(ffi: FfiService()),
          ),
          Provider<ApiService>.value(value: _RefusingApi(failure)),
        ],
        child: MaterialApp(
          home: PeerBookListScreen(
            peerId: peerId,
            peerName: 'Neighbour',
            peerUrl: 'http://192.168.1.20:8000',
          ),
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a paired library waiting for approval says so', (tester) async {
    await open(tester, failure: _answer(403, connectionPendingCode));

    expect(find.byType(ConnectionPendingState), findsOneWidget);
    expect(find.text('connection_pending_approval'), findsOneWidget);
    expect(find.text('connection_pending_hint'), findsOneWidget);
    expect(find.text('no_books_found'), findsNothing);
  });

  testWidgets('a library accepting ours, books or none, stops waiting', (
    tester,
  ) async {
    await open(tester, failure: _answer(403, connectionPendingCode));
    expect(find.byType(ConnectionPendingState), findsOneWidget);

    // Accepting sends catalog_changed; the library shares no book.
    ffi.changes.add(
      const FrbCatalogChangedEvent(
        peerId: 7,
        peerLibraryUuid: '',
        deltaApplied: true,
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(ConnectionPendingState), findsNothing);
    expect(find.text('no_books_found'), findsOneWidget);
  });

  testWidgets('another failure keeps the plain empty state', (tester) async {
    await open(tester, failure: _answer(502, 'Peer returned an error'));

    expect(find.byType(ConnectionPendingState), findsNothing);
    expect(find.text('no_books_found'), findsOneWidget);
  });

  testWidgets('a library without a pairing is never said to be waiting', (
    tester,
  ) async {
    await open(tester, failure: _answer(403, connectionPendingCode), peerId: 0);

    expect(find.byType(ConnectionPendingState), findsNothing);
  });
}
