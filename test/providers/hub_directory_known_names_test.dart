import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/services/device_service.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/src/rust/api/frb.dart' as frb;

/// The names of followed libraries are kept on the device, so a library
/// that is followed but not paired keeps its name on screen while the hub
/// cannot be reached (directory off, online consent withdrawn, offline).

const _knownNamesKey = 'hub_follow_known_names';

class _MockDeviceService extends DeviceService {
  @override
  Future<String?> getDeviceModel() async => 'TestDevice';

  @override
  Future<String?> getDeviceFingerprint() async => 'fp-test';

  @override
  Future<String?> getAppVersion() async => '1.0.0';
}

class _MockFfiService extends FfiService {
  _MockFfiService() : super.forTest();

  /// Followed node ids the hub returns; null makes the hub unreachable.
  List<String>? following = const [];

  int getProfileCallCount = 0;

  @override
  Future<List<frb.FrbHubFollow>> hubDirectoryListFollowing() async {
    final nodes = following;
    if (nodes == null) throw 'Network error: hub unreachable';
    return [
      for (final (i, node) in nodes.indexed)
        frb.FrbHubFollow(
          id: i + 1,
          followerNodeId: 'self',
          followedNodeId: node,
          status: 'active',
          createdAt: '2026-12-10T00:00:00Z',
        ),
    ];
  }

  @override
  Future<frb.FrbHubProfile?> hubDirectoryGetProfile(String nodeId) async {
    getProfileCallCount++;
    if (following == null) throw 'Network error: hub unreachable';
    return frb.FrbHubProfile(
      nodeId: nodeId,
      displayName: 'Library $nodeId',
      bookCount: 0,
      requiresApproval: false,
    );
  }
}

HubDirectoryProvider _provider(_MockFfiService ffi) =>
    HubDirectoryProvider(ffi: ffi, deviceService: _MockDeviceService());

Future<Map<String, dynamic>> _storedNames() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_knownNamesKey);
  return raw == null ? {} : jsonDecode(raw) as Map<String, dynamic>;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a name learned for a followed library survives a restart', () async {
    final ffi = _MockFfiService()..following = ['node-0001'];
    await _provider(ffi).loadFollowing();
    await pumpEventQueue();

    // Next launch, hub out of reach.
    final offline = _MockFfiService()..following = null;
    final restarted = _provider(offline);
    await restarted.loadKnownFollowNames();

    expect(restarted.displayNameFor('node-0001'), 'Library node-0001');
    expect(offline.getProfileCallCount, 0);
  });

  test('a library no longer followed loses its kept name', () async {
    SharedPreferences.setMockInitialValues({
      _knownNamesKey: jsonEncode({'node-0001': 'One', 'node-0002': 'Two'}),
    });
    final ffi = _MockFfiService()..following = ['node-0001'];
    final provider = _provider(ffi);
    await provider.loadKnownFollowNames();
    await provider.loadFollowing();
    await pumpEventQueue();

    // node-0001 is kept, under the name the hub gives now (a rename is
    // picked up); node-0002 is dropped.
    expect(await _storedNames(), {'node-0001': 'Library node-0001'});
    expect(provider.displayNameFor('node-0002'), isNull);
  });

  test('a follow list read before the stored names keeps out the stale '
      'ones', () async {
    SharedPreferences.setMockInitialValues({
      _knownNamesKey: jsonEncode({'node-0001': 'One', 'node-0002': 'Two'}),
    });
    final ffi = _MockFfiService()..following = ['node-0001'];
    final provider = _provider(ffi);
    await provider.loadFollowing();
    await provider.loadKnownFollowNames();

    expect(provider.displayNameFor('node-0002'), isNull);
  });

  test('an unreachable hub prunes nothing', () async {
    SharedPreferences.setMockInitialValues({
      _knownNamesKey: jsonEncode({'node-0001': 'One', 'node-0002': 'Two'}),
    });
    final ffi = _MockFfiService()..following = null;
    final provider = _provider(ffi);
    await provider.loadKnownFollowNames();
    await provider.loadFollowing();
    await pumpEventQueue();

    expect(await _storedNames(), {'node-0001': 'One', 'node-0002': 'Two'});
    expect(provider.displayNameFor('node-0002'), 'Two');
  });

  test('a manual refresh of the name cache keeps the kept names', () async {
    SharedPreferences.setMockInitialValues({
      _knownNamesKey: jsonEncode({'node-0001': 'One'}),
    });
    final ffi = _MockFfiService()..following = null;
    final provider = _provider(ffi);
    await provider.loadKnownFollowNames();
    provider.invalidateNameCache();

    expect(provider.displayNameFor('node-0001'), 'One');
  });

  test('a corrupt stored value is ignored', () async {
    SharedPreferences.setMockInitialValues({_knownNamesKey: '{not json'});
    final provider = _provider(_MockFfiService()..following = null);
    await provider.loadKnownFollowNames();

    expect(provider.displayNameFor('node-0001'), isNull);
  });
}
