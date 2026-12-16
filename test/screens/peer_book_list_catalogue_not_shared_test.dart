// A nearby library that keeps its catalogue closed until connected used to
// open on "no books found", as if it were empty. The screen now says the
// catalogue shows once connected, and hands the connection back to the screen
// that opened it.

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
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

/// The screen listens to catalogue changes from the moment it opens.
class _SilentFfi implements RustLibApi {
  @override
  Stream<FrbCatalogChangedEvent> crateApiFrbSubscribeCatalogChanges() =>
      const Stream.empty();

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
  Future<Response> getPeerBooksPage(
    String peerUrl, {
    int page = 0,
    int limit = 20,
  }) async => throw failure;
}

void main() {
  bool? result;

  setUpAll(() => RustLib.initMock(api: _SilentFfi()));

  setUp(() {
    result = null;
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
    int peerId = 0,
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async => result = await context.push<bool>('/lib'),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: '/lib',
          builder: (_, _) => PeerBookListScreen(
            peerId: peerId,
            peerName: 'Neighbour',
            peerUrl: 'http://192.168.1.20:8000',
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<HubDirectoryProvider>(
            create: (_) => HubDirectoryProvider(ffi: FfiService()),
          ),
          Provider<ApiService>.value(value: _RefusingApi(failure)),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.tap(find.text('open'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a nearby library that refuses offers to connect', (
    tester,
  ) async {
    await open(tester, failure: _answer(403, catalogueNotSharedCode));

    expect(find.byType(CatalogueNotSharedState), findsOneWidget);
    expect(find.text('no_books_found'), findsNothing);

    await tester.tap(find.byKey(const Key('connectToSeeCatalogueBtn')));
    await tester.pumpAndSettle();

    expect(result, isTrue, reason: 'the opening screen runs the connection');
  });

  testWidgets('another failure keeps the plain empty state', (tester) async {
    await open(tester, failure: _answer(502, 'Peer returned an error'));

    expect(find.byType(CatalogueNotSharedState), findsNothing);
    expect(find.text('no_books_found'), findsOneWidget);
  });

  testWidgets('a paired library is never told to connect', (tester) async {
    await open(
      tester,
      failure: _answer(403, catalogueNotSharedCode),
      peerId: 7,
    );

    expect(find.byType(CatalogueNotSharedState), findsNothing);
  });
}
