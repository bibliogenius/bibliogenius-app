import 'package:dio/dio.dart';

/// The `code` the local backend sets on a failed peer sync when the peer
/// answers with the same library uuid but another signing key (a reinstall
/// that lost its keys). Mirrors `no_plaintext_fallback_error` in the Rust
/// core.
const peerKeysChangedCode = 'peer_keys_changed';

/// Thrown by `ApiService.syncPeer` when the peer answers under new keys: the
/// pairing cannot work any more, and the owner must remove the peer and scan
/// its QR code again.
class PeerKeysChangedException implements Exception {
  const PeerKeysChangedException();

  @override
  String toString() => 'PeerKeysChangedException: $peerKeysChangedCode';
}

/// The `code` of a failed sync answer from the local backend, or null when
/// the failure names none.
String? peerSyncErrorCode(Object error) => _syncErrorField(error, 'code');

/// The `error` message of a failed sync answer from the local backend, or
/// null when the body carries none. It tells apart the failures that all
/// answer 502 (peer offline, peer error, another library at the address...).
String? peerSyncErrorMessage(Object error) => _syncErrorField(error, 'error');

/// [error] for a debug log line, followed by the backend `error` message
/// when the answer carries one. Only that field is added, never the body.
String describePeerSyncErrorForLog(Object error) {
  final message = peerSyncErrorMessage(error);
  return message == null ? '$error' : '$error (backend: $message)';
}

/// The `error` the local backend forwards when a library keeps its catalogue
/// closed to devices it is not connected to. Mirrors `CATALOGUE_NOT_SHARED` in
/// the Rust core.
const catalogueNotSharedCode = 'catalogue_not_shared';

/// Whether [error] is a library answering that its catalogue shows only once
/// connected, as opposed to a library that cannot be reached.
bool isCatalogueNotShared(Object error) =>
    _syncErrorField(error, 'error') == catalogueNotSharedCode;

/// The `error` a library that has not accepted ours yet answers in place of
/// its catalogue. The local backend forwards it with a 403 on the network
/// routes, and the relayed manifest carries it as is. Mirrors
/// `CONNECTION_PENDING` in the Rust core.
const connectionPendingCode = 'connection_pending';

/// Whether [error] is a library answering that it has not accepted ours yet.
bool isConnectionPending(Object error) =>
    _syncErrorField(error, 'error') == connectionPendingCode;

/// Whether a relayed [answer] (the manifest) says the same.
bool isConnectionPendingAnswer(Object? answer) =>
    answer is Map && answer['error'] == connectionPendingCode;

String? _syncErrorField(Object error, String key) {
  if (error is! DioException) return null;
  final data = error.response?.data;
  if (data is! Map) return null;
  final value = data[key];
  return value is String ? value : null;
}
