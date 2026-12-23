import 'package:bonsoir/bonsoir.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/data/repositories/contact_repository.dart';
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
      BonsoirService(
        name: 'Nearby library',
        type: kServiceType,
        port: 8000,
      ),
      '192.168.1.64',
    );
    api = _Api();
    flashes = FlashMessageProvider();
  });

  tearDown(MdnsService.resetPeersForTest);

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
          ChangeNotifierProvider<HubDirectoryProvider>(create: (_) => _Hub()),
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
                builder: (_, _) => const NetworkScreen(),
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
}
