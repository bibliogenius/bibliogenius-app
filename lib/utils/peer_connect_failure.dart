import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// The one failure of a connection request that has its own translated
/// message: the peer's relay mailbox is gone, and only a new invitation
/// fixes it.
const _mailboxExpiredKey = 'peer_relay_mailbox_expired';

/// Causes `ApiService.connectLocalPeer` names in the `code` field of its
/// error answers, for the screen to say more than "failed".
const kConnectFailurePeerUnreachable = 'peer_unreachable';
const kConnectFailureNoLocalAddress = 'no_local_address';

const _keyByCode = {
  kConnectFailurePeerUnreachable: 'pairing_error_unreachable',
  kConnectFailureNoLocalAddress: 'connection_no_local_address',
};

const _maxLoggedDetail = 200;

/// The translation key of the message to show when [response], the answer of
/// `ApiService.connectPeer`, reports a failure. Null when the request went
/// through.
///
/// `connectPeer` answers a failed handshake with an error response instead of
/// throwing, so a caller must read it before announcing a success. The detail
/// the service gives is written in English: it goes to the log, shortened and
/// without the rest of the body, and never to the screen.
String? connectPeerFailureKey(Response response) {
  final status = response.statusCode;
  if (status == null || status < 400) return null;
  final data = response.data;
  final detail = data is Map ? data['error']?.toString() : null;
  if (detail == _mailboxExpiredKey) {
    debugPrint('Peer connect failed: status=$status error=$detail');
    return _mailboxExpiredKey;
  }
  debugPrint('Peer connect failed: status=$status error=${_shortened(detail)}');
  final code = data is Map ? data['code'] : null;
  return _keyByCode[code] ?? 'connection_failed';
}

String _shortened(String? detail) {
  if (detail == null) return 'none';
  final line = detail.replaceAll(RegExp(r'\s+'), ' ').trim();
  return line.length <= _maxLoggedDetail
      ? line
      : '${line.substring(0, _maxLoggedDetail)}...';
}
