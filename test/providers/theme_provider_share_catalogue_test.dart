// The catalogue is readable on the Wi-Fi before pairing only if the owner
// said so. The embedded server enforces it from the module list, so what these
// tests pin is what that list carries, and that nothing else opens it.

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/providers/theme_provider.dart';
import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/services/auth_service.dart';
import 'package:bibliogenius/src/rust/api/frb.dart' show FrbSearchSettings;
import 'package:bibliogenius/src/rust/frb_generated.dart';

/// The module id, as `catalogue_gate.rs` reads it in the Rust core.
const _module = 'share_catalogue_before_pairing';

class _SearchSettingsFfi implements RustLibApi {
  @override
  Future<FrbSearchSettings>
  crateApiFrbInstallationProfileGetSearchSettings() async =>
      const FrbSearchSettings(fallbackPreferences: {}, apiKeys: {});

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Stands in for the app-wide ApiService and records the lists it is sent.
class _RecordingApiService extends ApiService {
  _RecordingApiService()
    : super(AuthService(), baseUrl: 'http://localhost:0', useFfi: true);

  final sent = <List<String>>[];

  /// What `updateProfile` answers when the embedded server cannot be reached:
  /// a 200 flagged as not persisted.
  bool serverReachable = true;

  @override
  Future<Response> updateProfile({required Map<String, dynamic> data}) async {
    sent.add(List<String>.from(data['enabled_modules'] as List));
    return Response(
      requestOptions: RequestOptions(path: '/api/profile'),
      statusCode: 200,
      extra: serverReachable ? null : {ApiService.notPersistedFlag: true},
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    dotenv.testLoad(fileInput: '');
    RustLib.initMock(api: _SearchSettingsFfi());
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  tearDown(() => ThemeProvider.mdnsAnnounceOverride = null);

  test('closed for an install that never chose, new or updated', () async {
    final provider = ThemeProvider();
    await provider.loadSettings();

    expect(provider.shareCatalogueBeforePairing, isFalse);
  });

  test('each change reaches the server through the given ApiService', () async {
    final api = _RecordingApiService();
    final provider = ThemeProvider();

    await provider.setShareCatalogueBeforePairing(true, apiService: api);
    await provider.setShareCatalogueBeforePairing(false, apiService: api);

    expect(api.sent, hasLength(2));
    expect(api.sent.first, contains(_module));
    expect(api.sent.last, isNot(contains(_module)));
  });

  test('a change the server did not get leaves the switch as it was', () async {
    // Closing it on screen while the server still serves the catalogue would
    // be a false promise.
    final api = _RecordingApiService();
    final provider = ThemeProvider();
    await provider.setShareCatalogueBeforePairing(true, apiService: api);

    api.serverReachable = false;
    final applied = await provider.setShareCatalogueBeforePairing(
      false,
      apiService: api,
    );

    expect(applied, isFalse);
    expect(provider.shareCatalogueBeforePairing, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('shareCatalogueBeforePairing'), isTrue);
  });

  test('the choice survives a restart', () async {
    await ThemeProvider().setShareCatalogueBeforePairing(
      true,
      apiService: _RecordingApiService(),
    );

    final restarted = ThemeProvider();
    await restarted.loadSettings();

    expect(restarted.shareCatalogueBeforePairing, isTrue);
  });

  test('turning Wi-Fi discovery on does not open the catalogue', () async {
    ThemeProvider.mdnsAnnounceOverride =
        (
          String libraryName,
          int port, {
          String? libraryId,
          String? ed25519PublicKey,
          String? x25519PublicKey,
        }) async => true;
    final provider = ThemeProvider();

    await provider.setNetworkDiscoveryEnabled(true);

    expect(provider.networkEnabled, isTrue);
    expect(provider.shareCatalogueBeforePairing, isFalse);
  });
}
