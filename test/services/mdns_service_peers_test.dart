import 'package:bonsoir/bonsoir.dart';
import 'package:flutter/services.dart';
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

  group('the port a device is called on', () {
    int portFor({required int servicePort, String? announcedPort}) {
      MdnsService.resetPeersForTest();
      MdnsService.addPeerForTest(
        BonsoirService(
          name: 'Mac',
          type: kServiceType,
          port: servicePort,
          attributes: {'port': ?announcedPort},
        ),
        '192.168.1.25',
      );
      return MdnsService.peers.single.port;
    }

    // A service that is found but not resolved comes with port 0.
    test('is the one it announces in its attributes', () {
      expect(portFor(servicePort: 0, announcedPort: '8010'), 8010);
      expect(portFor(servicePort: 8001, announcedPort: '8010'), 8010);
      expect(MdnsService.isUrlDiscovered('http://192.168.1.25:8010/'), isTrue);
    });

    test('is the port of the service without a usable attribute', () {
      expect(portFor(servicePort: 8001), 8001);
      for (final invalid in ['', 'abc', '0', '-1', '65536']) {
        expect(
          portFor(servicePort: 8001, announcedPort: invalid),
          8001,
          reason: 'announced port "$invalid"',
        );
      }
    });

    test('is 8000 for a version that announces no port attribute', () {
      expect(portFor(servicePort: 0), 8000);
      expect(portFor(servicePort: 0, announcedPort: 'abc'), 8000);
    });
  });

  group('a service the platform reports', () {
    const channel = MethodChannel('fr.skyost.bonsoir');
    const announcedAttributes = {
      'ip': '192.168.1.25',
      'port': '8010',
      'library_id': 'mac-uuid',
    };
    late List<MethodCall> resolveCalls;
    late MockStreamHandlerEventSink platform;

    Map<String, Object?> event(
      String id,
      String name, {
      String? host,
      int port = 0,
      Map<String, String> attributes = const {},
    }) => {
      'id': id,
      'service': {
        'service.name': name,
        'service.type': kServiceType,
        'service.host': host,
        'service.port': port,
        'service.attributes': attributes,
      },
    };

    Future<void> report(Map<String, Object?> event) async {
      platform.success(event);
      await pumpEventQueue();
    }

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      resolveCalls = [];
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'discovery.initialize') {
          final id = (call.arguments as Map)['id'];
          messenger.setMockStreamHandler(
            EventChannel('fr.skyost.bonsoir.discovery.$id'),
            MockStreamHandler.inline(
              onListen: (_, events) => platform = events,
            ),
          );
        }
        if (call.method == 'discovery.resolveService') resolveCalls.add(call);
        return null;
      });
      addTearDown(() async {
        await MdnsService.stop();
        messenger.setMockMethodCallHandler(channel, null);
      });
      expect(await MdnsService.startDiscovery(), isTrue);
      await pumpEventQueue();
    });

    // Android reports a service by its name only: the address, the port and
    // the attributes come once the app asks for them.
    test('by its name only is resolved, then listed', () async {
      await report(event('discoveryServiceFound', 'Bibliothèque du Mac'));

      expect(MdnsService.peers, isEmpty);
      final arguments = resolveCalls.single.arguments as Map;
      expect(arguments['name'], 'Bibliothèque du Mac');
      expect(arguments['type'], kServiceType);

      await report(
        event(
          'discoveryServiceResolved',
          'Bibliothèque du Mac',
          host: '192.168.1.25',
          port: 8010,
          attributes: announcedAttributes,
        ),
      );

      final peer = MdnsService.peers.single;
      expect(peer.host, '192.168.1.25');
      expect(peer.port, 8010);
      expect(peer.libraryId, 'mac-uuid');
    });

    test('by its name only is resolved even under our own name', () async {
      await MdnsService.startAnnouncing('Ma bibliothèque', 8000);

      await report(event('discoveryServiceFound', 'Ma bibliothèque'));

      expect(resolveCalls, hasLength(1));
    });

    // Apple platforms give the attributes with the first report.
    test('with its attributes is listed without being resolved', () async {
      await report(
        event('discoveryServiceFound', 'Mac', attributes: announcedAttributes),
      );

      expect(resolveCalls, isEmpty);
      expect(MdnsService.peers.single.host, '192.168.1.25');
    });
  });

  test('the announcement carries the port in its attributes', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel('fr.skyost.bonsoir');
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() async {
      await MdnsService.stop();
      messenger.setMockMethodCallHandler(channel, null);
    });

    expect(await MdnsService.startAnnouncing('Mac', 8010), isTrue);

    final start = calls.singleWhere((c) => c.method == 'broadcast.start');
    final arguments = start.arguments as Map;
    expect(arguments['service.port'], 8010);
    expect((arguments['service.attributes'] as Map)['port'], '8010');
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
