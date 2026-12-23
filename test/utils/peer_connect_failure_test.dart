import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bibliogenius/utils/peer_connect_failure.dart';

Response _answer(int? status, Object? data) => Response(
  requestOptions: RequestOptions(path: '/api/peers/connect'),
  statusCode: status,
  data: data,
);

void main() {
  late List<String> logged;
  late DebugPrintCallback printer;

  setUp(() {
    logged = [];
    printer = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) =>
        logged.add(message ?? '');
  });

  tearDown(() => debugPrint = printer);

  test('an answer that went through is not a failure', () {
    expect(connectPeerFailureKey(_answer(200, {'id': 3})), isNull);
    expect(connectPeerFailureKey(_answer(201, null)), isNull);
    expect(connectPeerFailureKey(_answer(null, null)), isNull);
    expect(logged, isEmpty);
  });

  test('an error answer gives the generic message, its detail the log', () {
    final key = connectPeerFailureKey(
      _answer(502, {
        'error': 'Could not reach peer - check network and URL',
        'status': null,
      }),
    );

    expect(key, 'connection_failed');
    expect(logged.single, contains('status=502'));
    expect(logged.single, contains('Could not reach peer'));
  });

  test('a peer that does not answer has its own message', () {
    expect(
      connectPeerFailureKey(
        _answer(502, {
          'error': 'Connection timed out - peer may be offline',
          'code': 'peer_unreachable',
        }),
      ),
      'pairing_error_unreachable',
    );
  });

  test('a device without a local address has its own message', () {
    expect(
      connectPeerFailureKey(
        _answer(503, {
          'error': 'No valid LAN IP available for P2P handshake',
          'code': 'no_local_address',
        }),
      ),
      'connection_no_local_address',
    );
  });

  test('an unknown code falls back on the generic message', () {
    expect(
      connectPeerFailureKey(_answer(500, {'error': 'x', 'code': 'other'})),
      'connection_failed',
    );
  });

  test('a relay mailbox that is gone keeps its own message', () {
    expect(
      connectPeerFailureKey(
        _answer(404, {'error': 'peer_relay_mailbox_expired'}),
      ),
      'peer_relay_mailbox_expired',
    );
  });

  test('nothing of the body is logged beyond a shortened error', () {
    final key = connectPeerFailureKey(
      _answer(500, {
        'error': 'x' * 500,
        'relay_write_token': 'secret-token',
      }),
    );

    expect(key, 'connection_failed');
    expect(logged.single, isNot(contains('secret-token')));
    expect(logged.single.length, lessThan(300));
  });

  test('a body that is not a map is not logged', () {
    final key = connectPeerFailureKey(_answer(500, 'secret-token in a page'));

    expect(key, 'connection_failed');
    expect(logged.single, isNot(contains('secret-token')));
  });
}
