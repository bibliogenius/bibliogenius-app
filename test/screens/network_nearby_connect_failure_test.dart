import 'package:bonsoir/bonsoir.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/data/repositories/contact_repository.dart';
import 'package:bibliogenius/models/hub_directory.dart';
import 'package:bibliogenius/providers/flash_message_provider.dart';
import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/providers/notification_provider.dart';
import 'package:bibliogenius/providers/pending_peers_provider.dart';
import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/screens/network_screen.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/auth_service.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/services/mdns_service.dart';
import 'package:bibliogenius/services/online_services_consent.dart';
import 'package:bibliogenius/services/sync_service.dart';
import 'package:bibliogenius/services/translation_service.dart';
import 'package:bibliogenius/widgets/contact_card_prompt.dart';
import 'package:bibliogenius/widgets/discover_card.dart';

import '../helpers/mock_classes.dart';
import '../helpers/mock_repositories.dart';

// The connect button of a library found on the local network. The service
// answers a failed handshake with an error response instead of throwing: the
// screen must read it, and say so, before it announces anything.

Response _answer(int status, Object data) => Response(
  requestOptions: RequestOptions(path: '/api/peers/connect'),
  statusCode: status,
  data: data,
);

class _Api extends MockApiService {
  Response connectAnswer = _answer(200, <String, dynamic>{});
  int connectCalls = 0;

  @override
  Future<Response> getLibraryConfig() async =>
      _answer(200, <String, dynamic>{});

  @override
  Future<Response> getPeers() async =>
      _answer(200, <String, dynamic>{'data': <dynamic>[]});

  @override
  Future<Response> getPendingPeers() async =>
      _answer(200, <String, dynamic>{'requests': <dynamic>[]});

  @override
  Future<Response> connectPeer(
    String name,
    String url, {
    String? libraryUuid,
    String? ed25519PublicKey,
    String? x25519PublicKey,
    String? relayUrl,
    String? mailboxId,
    String? relayWriteToken,
    bool localOnly = false,
  }) async {
    connectCalls++;
    return connectAnswer;
  }
}

class _Ffi extends FfiService {
  _Ffi() : super.forTest();

  @override
  void setHubContactAllowed(bool allowed) {}
}

/// A hub that is never contacted. The installation already consents, so the
/// connect button asks nothing, and a successful pairing shows its banner.
class _Hub extends HubDirectoryProvider {
  _Hub()
    : super(
        ffi: _Ffi(),
        onlineServices: OnlineServicesConsent(
          readSignals: () async => const NetworkUseSignals(),
        ),
      );

  @override
  Future<void> loadConfig() async {}

  @override
  Future<bool> ensureRegistered() async => false;

  @override
  Future<void> loadFollowing() async {}

  @override
  Future<void> loadPendingRequests() async {}

  @override
  Future<void> startOnlineServices({Duration? maxWait}) async {}

  @override
  bool get shouldInviteContactCard => true;
}

/// A registered library that someone follows and that left its contact card
/// empty: the screen offers to fill it, on top of the invite banner.
class _FollowedHub extends _Hub {
  @override
  bool get isRegistered => true;

  @override
  Future<void> loadContactInfo() async {}

  @override
  Future<bool> loadFollowers() async => true;

  @override
  List<HubFollow> get followers => const [
    HubFollow(
      id: 1,
      followerNodeId: 'follower',
      followedNodeId: 'me',
      status: 'active',
      createdAt: '2026-01-01T00:00:00Z',
    ),
  ];
}

/// The directory tab with its banners, over [profiles].
class _DirectoryHub extends _Hub {
  _DirectoryHub(this.profiles);

  @override
  final List<HubProfile> profiles;

  @override
  bool get hasMore => false;

  @override
  bool get isDirectoryOnboardingSeen => false;

  @override
  bool listLoading = false;

  @override
  String? searchQuery;

  int directoryLoads = 0;

  @override
  Future<void> loadDirectory({
    String? search,
    String? country,
    int? cityId,
    bool clearLocationFilter = false,
  }) async {
    directoryLoads++;
  }

  @override
  Future<void> loadSameCityHighlight() async {}
}

class _QuietSyncService extends SyncService {
  _QuietSyncService(super.api) : super(isLanEnabled: () => false);

  @override
  Future<void> syncAllPeers() async {}
}

void main() {
  late _Api api;
  late FlashMessageProvider flashes;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'languageCode': 'en',
      OnlineServicesConsent.prefKey: 'granted',
    });
    AuthService.storage = MockSecureStorage();
    // The screen renders its keys.
    TranslationService.setPoTranslationsForTest({'en': <String, String>{}});
    MdnsService.peersPublisher = (_) {};
    MdnsService.resetPeersForTest();
    MdnsService.addPeerForTest(
      BonsoirService(name: 'Nearby library', type: kServiceType, port: 8000),
      '192.168.1.64',
    );
    api = _Api();
    flashes = FlashMessageProvider();
  });

  tearDown(MdnsService.resetPeersForTest);

  Future<void> pumpScreen(
    WidgetTester tester, {
    Size size = const Size(900, 1600),
    HubDirectoryProvider Function() hub = _Hub.new,
    int tab = 0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<HubDirectoryProvider>(create: (_) => hub()),
          ChangeNotifierProvider<FlashMessageProvider>.value(value: flashes),
          ChangeNotifierProvider<PendingPeersProvider>(
            create: (_) => PendingPeersProvider(api),
          ),
          ChangeNotifierProvider<NotificationProvider>(
            create: (_) => NotificationProvider(),
          ),
          Provider<ApiService>.value(value: api),
          Provider<AuthService>.value(value: MockAuthService()),
          Provider<ContactRepository>.value(value: MockContactRepository()),
          Provider<SyncService>.value(value: _QuietSyncService(api)),
        ],
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/network',
            routes: [
              GoRoute(
                path: '/network',
                builder: (_, _) => NetworkScreen(initialIndex: tab),
              ),
            ],
          ),
        ),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> tapConnect(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.person_add));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  /// The screen polls on timers: it is taken down before the test ends.
  Future<void> takeDown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('a refused connection shows an error and no success banner', (
    tester,
  ) async {
    api.connectAnswer = _answer(502, {
      'error': 'Could not reach peer - check network and URL',
      'status': null,
    });
    await pumpScreen(tester);

    await tapConnect(tester);

    expect(api.connectCalls, 1);
    expect(find.text('connection_failed'), findsOneWidget);
    // The English detail of the service stays in the log.
    expect(find.textContaining('Could not reach peer'), findsNothing);
    expect(flashes.allEphemeralFlashes, isEmpty);
    // The library is still listed: the button can be tapped again.
    expect(find.byIcon(Icons.person_add), findsOneWidget);

    await takeDown(tester);
  });

  testWidgets('an accepted connection keeps its success banner', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tapConnect(tester);

    expect(api.connectCalls, 1);
    expect(find.text('connection_failed'), findsNothing);
    expect(flashes.allEphemeralFlashes.single.peerName, 'Nearby library');

    await takeDown(tester);
  });

  group('on a small screen, with both banners', () {
    setUp(() {
      for (var i = 0; i < 8; i++) {
        MdnsService.addPeerForTest(
          BonsoirService(name: 'Library $i', type: kServiceType, port: 8000),
          '192.168.1.${100 + i}',
        );
      }
    });

    final list = find.byKey(const Key('myNetworkList'));

    for (final size in const [Size(360, 640), Size(640, 360)]) {
      testWidgets('the banners scroll away with the list at $size', (
        tester,
      ) async {
        await pumpScreen(tester, size: size, hub: _FollowedHub.new);

        expect(tester.takeException(), isNull);
        expect(find.byType(ContactPromptBanner), findsOneWidget);
        // The app bar and the filters are all that stays in place.
        expect(tester.getSize(list).height, greaterThan(size.height / 3));

        await tester.drag(list, const Offset(0, -3000));
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(ContactPromptBanner).hitTestable(), findsNothing);
        expect(find.text('invite_card_title').hitTestable(), findsNothing);

        await takeDown(tester);
      });
    }

    testWidgets('the add button does not cover the last connect button', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        size: const Size(360, 640),
        hub: _FollowedHub.new,
      );

      await tester.drag(list, const Offset(0, -3000));
      await tester.pump(const Duration(seconds: 1));

      final lastConnect = tester.getRect(
        find.widgetWithIcon(IconButton, Icons.person_add).last,
      );
      final fab = tester.getRect(find.byKey(const Key('networkAddFab')));
      expect(lastConnect.overlaps(fab), isFalse);

      await takeDown(tester);
    });
  });

  group('the directory tab on a small screen', () {
    // The raw keys are wider than the labels and would overflow the card.
    setUp(
      () => TranslationService.setPoTranslationsForTest({
        'en': {'directory_follow': 'Follow', 'directory_request': 'Request'},
      }),
    );

    final list = find.byKey(const Key('directoryList'));
    final banner = find.text('discover_onboard_title');
    final profiles = [
      for (var i = 0; i < 12; i++)
        HubProfile(
          nodeId: 'node-$i',
          displayName: 'Library $i',
          bookCount: 3,
          requiresApproval: true,
        ),
    ];

    for (final size in const [Size(360, 640), Size(640, 360)]) {
      testWidgets('the banners scroll away with the list at $size', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          size: size,
          hub: () => _DirectoryHub(profiles),
          tab: 1,
        );

        expect(tester.takeException(), isNull);
        expect(banner, findsOneWidget);
        expect(tester.getSize(list).height, greaterThan(size.height / 3));

        await tester.drag(list, const Offset(0, -5000));
        await tester.pump(const Duration(seconds: 1));
        expect(banner.hitTestable(), findsNothing);
        final last = tester.getRect(find.byType(DiscoverCard).last);
        final fab = tester.getRect(find.byKey(const Key('networkAddFab')));
        expect(last.overlaps(fab), isFalse);

        await takeDown(tester);
      });
    }

    for (final loading in const [false, true]) {
      testWidgets('pulling down reloads unless a load is running: $loading', (
        tester,
      ) async {
        // Two loads at once would append the same page twice.
        final hub = _DirectoryHub(const [])..listLoading = loading;
        await pumpScreen(tester, hub: () => hub, tab: 1);

        await tester.fling(list, const Offset(0, 400), 1000);
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(hub.directoryLoads, loading ? 0 : 1);

        await takeDown(tester);
      });
    }

    testWidgets('a search hides the banners without dropping their state', (
      tester,
    ) async {
      final hub = _DirectoryHub(profiles);
      await pumpScreen(tester, hub: () => hub, tab: 1);
      final publish = find.byKey(
        const Key('directoryPublishCta'),
        skipOffstage: false,
      );
      final before = tester.element(publish);

      hub.searchQuery = 'library';
      hub.notifyListeners();
      await tester.pump();

      expect(banner, findsNothing);
      // The publish banner finishes its work after the hub answered: it must
      // still be the same one, not a new one.
      expect(tester.element(publish), same(before));

      await takeDown(tester);
    });

    testWidgets('an empty directory fits under the banners', (tester) async {
      await pumpScreen(
        tester,
        size: const Size(640, 360),
        hub: () => _DirectoryHub(const []),
        tab: 1,
      );

      expect(tester.takeException(), isNull);
      await tester.drag(list, const Offset(0, -3000));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('directory_empty').hitTestable(), findsOneWidget);

      await takeDown(tester);
    });
  });
}
