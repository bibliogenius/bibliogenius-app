import 'package:bonsoir/bonsoir.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/services/mdns_service.dart';

void main() {
  late List<List<DiscoveredPeer>> published;

  setUp(() {
    published = [];
    MdnsService.resetPeersForTest();
    MdnsService.peersPublisher = (peers) => published.add(peers);
  });

  tearDown(() {
    MdnsService.resetPeersForTest();
    MdnsService.peersPublisher = (peers) => FfiService().setPeersSeenByApp(peers);
  });

  BonsoirService announced(String name, {Map<String, String>? attributes}) =>
      BonsoirService(
        name: name,
        type: kServiceType,
        port: 8000,
        attributes: attributes ?? const {},
      );

  test('a device found on the network is given to the engine with its keys', () {
    MdnsService.addPeerForTest(
      announced(
        'iPhone',
        attributes: {'ed25519': 'aa' * 32, 'x25519': 'bb' * 32},
      ),
      '192.168.1.64',
    );

    expect(published, hasLength(1));
    final peer = published.single.single;
    expect(peer.addresses, ['192.168.1.64']);
    expect(peer.port, 8000);
    expect(peer.ed25519PublicKey, 'aa' * 32);
    expect(peer.x25519PublicKey, 'bb' * 32);
  });

  test('each change gives the whole list, without doubling a device', () {
    MdnsService.addPeerForTest(announced('one'), '192.168.1.10');
    MdnsService.addPeerForTest(announced('two'), '192.168.1.11');

    expect(published.last, hasLength(2));

    MdnsService.addPeerForTest(announced('two'), '192.168.1.11');
    expect(published.last, hasLength(2), reason: 'the same device is not doubled');
  });

  test('a failing engine call never breaks discovery', () async {
    MdnsService.peersPublisher = (peers) => throw StateError('no engine');

    MdnsService.addPeerForTest(announced('one'), '192.168.1.10');
    await Future<void>.delayed(Duration.zero);

    expect(MdnsService.getPeersJson(), hasLength(1));
  });

  test('the peer reaches the bridge with its keys and an ISO date', () {
    final peer = DiscoveredPeer(
      name: 'iPhone',
      host: '192.168.1.64',
      port: 8000,
      addresses: const ['192.168.1.64'],
      ed25519PublicKey: 'aa' * 32,
      x25519PublicKey: 'bb' * 32,
      discoveredAt: DateTime.utc(2026, 12, 21, 16, 0),
    );

    final frbPeer = FfiService.toFrbPeer(peer);

    expect(frbPeer.ed25519PublicKey, 'aa' * 32);
    expect(frbPeer.x25519PublicKey, 'bb' * 32);
    expect(frbPeer.addresses, ['192.168.1.64']);
    expect(frbPeer.discoveredAt, '2026-12-21T16:00:00.000Z');
  });
}
