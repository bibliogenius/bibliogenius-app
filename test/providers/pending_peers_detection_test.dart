import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bibliogenius/providers/pending_peers_provider.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/auth_service.dart';

/// Serves whatever peers response the test sets, as often as it is asked.
class _FakeApiService extends ApiService {
  _FakeApiService() : super(AuthService(), baseUrl: 'http://localhost:0');

  Response peersResponse = _failure();

  static Response _failure() => Response(
    requestOptions: RequestOptions(path: '/api/peers'),
    statusCode: 500,
    // What the real getPeers returns when the local server does not answer.
    data: {'error': 'connection refused', 'data': []},
  );

  void servePeers(List<int> ids) => peersResponse = Response(
    requestOptions: RequestOptions(path: '/api/peers'),
    statusCode: 200,
    data: {
      // Untyped, as decoded JSON is.
      'data': <dynamic>[
        for (final id in ids)
          {'id': id, 'name': 'Peer $id', 'connection_status': 'accepted'},
      ],
    },
  );

  @override
  Future<Response> getPeers() async => peersResponse;

  @override
  Future<Response> getPendingPeers() async => Response(
    requestOptions: RequestOptions(path: '/api/peers/requests'),
    statusCode: 200,
    data: {'requests': []},
  );
}

void main() {
  late _FakeApiService api;
  late PendingPeersProvider provider;
  late List<int> announced;

  setUp(() async {
    api = _FakeApiService();
    announced = [];
    provider = PendingPeersProvider(api)
      ..onNewPeerDetected = (peer) => announced.add(peer['id'] as int);
    // Let the constructor's own refresh settle on the failing response.
    await provider.refresh();
    await Future<void>.delayed(Duration.zero);
  });

  tearDown(() => provider.dispose());

  test('a failed first peers call does not make every peer look new', () async {
    api.servePeers([1, 2, 3]);
    await provider.refresh();

    expect(announced, isEmpty);
  });

  test('a peer added after a reliable list is announced once', () async {
    api.servePeers([1, 2, 3]);
    await provider.refresh();

    api.servePeers([1, 2, 3, 4]);
    await provider.refresh();
    await provider.refresh();

    expect(announced, [4]);
  });

  test('a failed call between two reliable lists announces nothing', () async {
    api.servePeers([1, 2, 3]);
    await provider.refresh();

    api.peersResponse = _FakeApiService._failure();
    await provider.refresh();
    api.servePeers([1, 2, 3]);
    await provider.refresh();

    expect(announced, isEmpty);
  });
}
