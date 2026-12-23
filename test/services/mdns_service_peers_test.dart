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
    MdnsService.clock = DateTime.now;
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

  // The platform reports a device once, when it appears, and again only
  // after it has reported it gone. A device that stays on the network must
  // therefore stay in the list, however long ago it was found.
  test('a device found long ago stays in the list and with the engine', () {
    var now = DateTime(2026, 12, 23, 10, 0);
    MdnsService.clock = () => now;
    MdnsService.addPeerForTest(announced('Mac'), '192.168.1.25');
    final publishedBefore = published.length;

    now = now.add(const Duration(minutes: 10));

    expect(MdnsService.peers.map((p) => p.name), ['Mac']);
    expect(MdnsService.getPeersJson(), hasLength(1));
    expect(
      published,
      hasLength(publishedBefore),
      reason: 'reading the list takes nothing away from the engine',
    );
  });

  test('only a device found recently counts as freshly discovered', () {
    var now = DateTime(2026, 12, 23, 10, 0);
    MdnsService.clock = () => now;
    MdnsService.addPeerForTest(announced('Mac'), '192.168.1.25');

    expect(MdnsService.isUrlDiscovered('http://192.168.1.25:8000/'), isTrue);

    now = now.add(const Duration(minutes: 10));
    expect(
      MdnsService.isUrlDiscovered('http://192.168.1.25:8000/'),
      isFalse,
      reason: 'an old sighting must not lift a sync backoff',
    );

    // Found again, for instance after the device came back on the network.
    MdnsService.addPeerForTest(announced('Mac'), '192.168.1.25');
    expect(MdnsService.isUrlDiscovered('http://192.168.1.25:8000/'), isTrue);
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
