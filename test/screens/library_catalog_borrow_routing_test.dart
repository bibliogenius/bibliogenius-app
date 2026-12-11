import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/models/book.dart';
import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/providers/notification_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/library_catalog_screen.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/auth_service.dart';
import 'package:bibliogenius/services/device_service.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/src/rust/api/frb.dart' as frb;

/// A followed library can also be a paired peer. A borrow request sent from
/// its directory catalog used to go to the hub in every case, where accepting
/// it only changes a status: no borrowed book on one side, no lent copy on
/// the other. A paired peer must get the request through the peer loan flow,
/// which records the loan on both devices.
const _nodeId = '7b0e0d7e-5a43-4d8e-9d0c-2f6a1c3b9e11';
const _peerUrl = 'relay://paired-library';
const _isbn = '9782264085139';
const _title = '1Q84';

class _MockDeviceService extends DeviceService {
  @override
  Future<String?> getDeviceModel() async => 'TestDevice';

  @override
  Future<String?> getDeviceFingerprint() async => 'fp-test-1234';

  @override
  Future<String?> getAppVersion() async => '1.2.3';
}

class _MockFfiService extends FfiService {
  _MockFfiService({this.hubError}) : super.forTest();

  /// What the core throws when the hub request is sent; by default an
  /// error the test does not look at.
  final Object? hubError;

  /// Requests sent to the hub, as (lender node id, isbn, title).
  final List<(String, String, String)> hubRequests = [];

  @override
  Future<List<frb.FrbHubFollow>> hubDirectoryListFollowing() async => [
    const frb.FrbHubFollow(
      id: 1,
      followerNodeId: 'me',
      followedNodeId: _nodeId,
      status: 'active',
      createdAt: '2026-09-01T08:00:00Z',
    ),
  ];

  @override
  Future<frb.FrbHubProfile?> hubDirectoryGetProfile(String nodeId) async =>
      const frb.FrbHubProfile(
        nodeId: _nodeId,
        displayName: 'Paired library',
        bookCount: 1,
        requiresApproval: false,
        allowBorrowing: true,
      );

  @override
  Future<List<frb.FrbCatalogEntry>> hubDirectoryGetCatalog(
    String nodeId,
  ) async => [const frb.FrbCatalogEntry(isbn: _isbn, title: _title)];

  @override
  Future<List<Book>> getBooks({
    String? status,
    String? title,
    String? tag,
  }) async => [];

  @override
  Future<Map<String, String?>?> lookupBookMetadata(
    String isbn, {
    String? lang,
  }) async => null;

  @override
  Future<frb.FrbHubBorrowRequest> hubDirectoryCreateBorrowRequest(
    String lenderNodeId,
    String isbn,
    String bookTitle,
  ) async {
    hubRequests.add((lenderNodeId, isbn, bookTitle));
    throw hubError ??
        StateError('stop after recording: the answer is not under test');
  }
}

class _FakeApi extends ApiService {
  _FakeApi({
    required this.peers,
    this.peersReadable = true,
    this.peerReachable = true,
    this.answerStatus = 200,
    this.answer = const {
      'message': 'Request sent (encrypted)',
      'status': 'pending',
    },
  }) : super(AuthService(), baseUrl: 'http://localhost:0');

  /// Rows of the local peers table.
  final List<Map<String, dynamic>> peers;

  /// False when the local backend fails to list the peers.
  final bool peersReadable;

  /// False when the request cannot be delivered to the peer.
  final bool peerReachable;

  /// What the local backend answers to a request sent to a peer.
  final int answerStatus;
  final Map<String, dynamic> answer;

  /// Requests sent through the peer loan flow, as (peer url, isbn, title).
  final List<(String, String, String)> peerRequests = [];

  /// Like the real one, a failed read comes back as an empty list.
  @override
  Future<Response> getPeers() async => Response(
    requestOptions: RequestOptions(path: '/api/peers'),
    statusCode: peersReadable ? 200 : 500,
    data: {'data': peersReadable ? peers : const []},
  );

  /// Like the real one, a failed read throws.
  @override
  Future<Response> getPeersStrict() async {
    final options = RequestOptions(path: '/api/peers');
    if (!peersReadable) throw DioException(requestOptions: options);
    return Response(
      requestOptions: options,
      statusCode: 200,
      data: {'data': peers},
    );
  }

  @override
  Future<Response> requestBookByUrl(
    String peerUrl,
    String isbn,
    String title, {
    String? bookId,
  }) async {
    peerRequests.add((peerUrl, isbn, title));
    final options = RequestOptions(path: '/api/peers/request_by_url');
    if (!peerReachable) throw DioException(requestOptions: options);
    return Response(
      requestOptions: options,
      statusCode: answerStatus,
      data: answer,
    );
  }
}

Future<void> _pump(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _requestBorrow(
  WidgetTester tester,
  _MockFfiService ffi,
  _FakeApi api,
) async {
  SharedPreferences.setMockInitialValues({});
  AuthService.storage = MockSecureStorage();
  final hub = HubDirectoryProvider(
    ffi: ffi,
    deviceService: _MockDeviceService(),
    apiService: api,
  );
  await hub.loadFollowing();

  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiService>.value(value: api),
        ChangeNotifierProvider<ThemeProvider>.value(value: ThemeProvider()),
        ChangeNotifierProvider<HubDirectoryProvider>.value(value: hub),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) =>
                  LibraryCatalogScreen(nodeId: _nodeId, ffi: ffi),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();

  await tester.tap(find.text(_title).first);
  await _pump(tester);
  await tester.tap(find.text('request_to_borrow'));
  await _pump(tester);
}

const _pairedRow = {
  'id': 60,
  'url': _peerUrl,
  'library_uuid': _nodeId,
  'connection_status': 'accepted',
};

void main() {
  testWidgets('a paired peer gets the request through the peer loan flow', (
    tester,
  ) async {
    final ffi = _MockFfiService();
    final api = _FakeApi(
      peers: [
        {
          'id': 60,
          'url': _peerUrl,
          'library_uuid': _nodeId,
          'connection_status': 'accepted',
        },
      ],
    );

    await _requestBorrow(tester, ffi, api);

    expect(api.peerRequests, [(_peerUrl, _isbn, _title)]);
    expect(ffi.hubRequests, isEmpty);
  });

  testWidgets('a library that is not a paired peer is asked through the hub', (
    tester,
  ) async {
    final ffi = _MockFfiService();
    final api = _FakeApi(peers: const []);

    await _requestBorrow(tester, ffi, api);

    expect(ffi.hubRequests, [(_nodeId, _isbn, _title)]);
    expect(api.peerRequests, isEmpty);
  });

  testWidgets('a pairing not accepted yet does not take the peer loan flow', (
    tester,
  ) async {
    final ffi = _MockFfiService();
    final api = _FakeApi(
      peers: [
        {
          'id': 60,
          'url': _peerUrl,
          'library_uuid': _nodeId,
          'connection_status': 'pending',
        },
      ],
    );

    await _requestBorrow(tester, ffi, api);

    expect(ffi.hubRequests, [(_nodeId, _isbn, _title)]);
    expect(api.peerRequests, isEmpty);
  });

  testWidgets(
    'unreadable peers send nothing rather than fall back on the hub',
    (tester) async {
      final ffi = _MockFfiService();
      final api = _FakeApi(peers: const [_pairedRow], peersReadable: false);

      await _requestBorrow(tester, ffi, api);

      expect(ffi.hubRequests, isEmpty);
      expect(api.peerRequests, isEmpty);
      expect(find.textContaining('error_sending_request'), findsOneWidget);
    },
  );

  testWidgets('a peer that cannot be reached is reported on the page', (
    tester,
  ) async {
    final ffi = _MockFfiService();
    final api = _FakeApi(peers: const [_pairedRow], peerReachable: false);

    await _requestBorrow(tester, ffi, api);

    expect(ffi.hubRequests, isEmpty);
    expect(find.textContaining('error_sending_request'), findsOneWidget);
    // The sheet covers the page that shows the message: it has to close.
    expect(find.text('request_to_borrow'), findsNothing);
  });

  testWidgets('a peer that has no copy left is reported as such', (
    tester,
  ) async {
    final ffi = _MockFfiService();
    final api = _FakeApi(
      peers: const [_pairedRow],
      answer: const {'status': 'rejected', 'reason': 'no_available_copy'},
    );

    await _requestBorrow(tester, ffi, api);

    expect(find.text('borrow_request_rejected_no_copy'), findsOneWidget);
    // The sheet covers the page that shows the message: it has to close.
    expect(find.text('request_to_borrow'), findsNothing);
    expect(find.text('borrow_request_sent'), findsNothing);
  });

  testWidgets('a request already running with this peer is reported', (
    tester,
  ) async {
    final ffi = _MockFfiService();
    final api = _FakeApi(
      peers: const [_pairedRow],
      answerStatus: 409,
      answer: const {'error': 'already_requested'},
    );

    await _requestBorrow(tester, ffi, api);

    expect(find.text('borrow_on_loan'), findsOneWidget);
    expect(find.text('request_to_borrow'), findsNothing);
    expect(ffi.hubRequests, isEmpty);
  });

  testWidgets('a loan accepted on the spot is announced', (tester) async {
    final ffi = _MockFfiService();
    final api = _FakeApi(
      peers: const [_pairedRow],
      answer: const {'message': 'Request auto-accepted', 'status': 'accepted'},
    );

    await _requestBorrow(tester, ffi, api);

    expect(find.text('borrow_request_accepted'), findsOneWidget);
  });

  // ADR-076 D4: the core refuses a duplicate before sending, and the hub
  // bounds the pending requests toward one library. Both get their own
  // translated message instead of the raw error.
  for (final (code, key) in const [
    ('borrow_duplicate', 'hub_borrow_duplicate'),
    ('borrow_pending_limit', 'hub_borrow_pending_limit'),
  ]) {
    testWidgets('the core code $code is shown as $key', (tester) async {
      final ffi = _MockFfiService(hubError: code);
      final api = _FakeApi(peers: const []);

      await _requestBorrow(tester, ffi, api);

      expect(find.text(key), findsOneWidget);
      expect(find.textContaining('error_sending_request'), findsNothing);
    });
  }
}
