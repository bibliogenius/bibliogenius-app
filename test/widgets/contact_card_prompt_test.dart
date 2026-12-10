import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bibliogenius/providers/hub_directory_provider.dart';
import 'package:bibliogenius/services/ffi_service.dart';
import 'package:bibliogenius/services/online_services_consent.dart';
import 'package:bibliogenius/src/rust/api/frb.dart' as frb;
import 'package:bibliogenius/widgets/contact_card_prompt.dart';

class _MockFfiService extends FfiService {
  _MockFfiService() : super.forTest();

  List<frb.FrbHubFollow> followers = [];
  int followerReads = 0;

  frb.FrbDirectoryConfig? config = const frb.FrbDirectoryConfig(
    nodeId: 'node-local',
    isListed: true,
    requiresApproval: true,
    acceptFrom: 'anyone',
    allowBorrowing: true,
  );

  @override
  Future<List<frb.FrbHubFollow>> hubDirectoryListFollowers() async {
    followerReads++;
    return followers;
  }

  @override
  Future<frb.FrbDirectoryConfig?> hubDirectoryGetConfig() async => config;
}

frb.FrbHubFollow _follow({required String status}) => frb.FrbHubFollow(
  id: 1,
  followerNodeId: 'node-follower',
  followedNodeId: 'node-local',
  status: status,
  createdAt: '2026-08-24T10:00:00Z',
);

/// ADR-067 D9: who gets asked to fill their contact card, and who is left
/// alone. The invitation only earns its place when its absence has a victim.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockFfiService ffi;

  Future<HubDirectoryProvider> provider({
    required String storedContact,
    required List<frb.FrbHubFollow> followers,
    bool hubEnabled = true,
    bool registered = true,
    String? audience,
  }) async {
    SharedPreferences.setMockInitialValues({
      'hub_contact_info': storedContact,
      'hub_directory_enabled': hubEnabled,
      'hub_contact_audience': ?audience,
    });
    ffi = _MockFfiService()..followers = followers;
    if (!registered) ffi.config = null;
    final p = HubDirectoryProvider(ffi: ffi);
    await p.loadHubEnabled();
    await p.loadConfig();
    await p.loadContactInfo();
    await p.loadFollowers();
    return p;
  }

  test('offered when a follower has no way to reach us', () async {
    final p = await provider(
      storedContact: '',
      followers: [_follow(status: 'active')],
    );
    expect(shouldOfferContactPrompt(p), isTrue);
  });

  test('never offered once the card carries something', () async {
    final p = await provider(
      storedContact: 'federico.calo@pm.me',
      followers: [_follow(status: 'active')],
    );
    expect(shouldOfferContactPrompt(p), isFalse);
  });

  test(
    'a note alone still counts as filled: the owner made a choice',
    () async {
      final p = await provider(
        storedContact: 'Ask at the desk',
        followers: [_follow(status: 'active')],
      );
      expect(shouldOfferContactPrompt(p), isFalse);
    },
  );

  test('not offered with no follower: nobody is waiting on it', () async {
    final p = await provider(storedContact: '', followers: []);
    expect(shouldOfferContactPrompt(p), isFalse);
  });

  test('a pending follower does not trigger it', () async {
    final p = await provider(
      storedContact: '',
      followers: [_follow(status: 'pending')],
    );
    expect(shouldOfferContactPrompt(p), isFalse);
  });

  test('offered with the directory off: the card is not a directory '
      'attribute', () async {
    // Paired peers follow us through the silent, unlisted registration, so
    // an empty card has victims whether or not the directory switch is on.
    final p = await provider(
      storedContact: '',
      followers: [_follow(status: 'active')],
      hubEnabled: false,
    );
    expect(shouldOfferContactPrompt(p), isTrue);
  });

  test('not offered before registration on the hub', () async {
    final p = await provider(
      storedContact: '',
      followers: [_follow(status: 'active')],
      registered: false,
    );
    expect(shouldOfferContactPrompt(p), isFalse);
  });

  // What the contacts tab loads when it opens, before asking
  // [shouldOfferContactPrompt]. The tab makes this call on its own, so the
  // follower read is the one hub call to weigh.
  group('loadContactPromptInputs', () {
    Future<HubDirectoryProvider> fresh({
      String storedContact = '',
      bool hubEnabled = false,
      bool registered = true,
      String? consent = 'granted',
    }) async {
      SharedPreferences.setMockInitialValues({
        'hub_contact_info': storedContact,
        'hub_directory_enabled': hubEnabled,
        OnlineServicesConsent.prefKey: ?consent,
      });
      ffi = _MockFfiService()..followers = [_follow(status: 'active')];
      if (!registered) ffi.config = null;
      final p = HubDirectoryProvider(ffi: ffi);
      await p.loadHubEnabled();
      await p.loadConfig();
      return p;
    }

    test('directory off: a registered library with an empty card still '
        'gets the invitation', () async {
      final p = await fresh();
      await loadContactPromptInputs(p);
      expect(ffi.followerReads, 1);
      expect(shouldOfferContactPrompt(p), isTrue);
    });

    test('a filled card never costs a hub call', () async {
      final p = await fresh(storedContact: 'a@b.co');
      await loadContactPromptInputs(p);
      expect(ffi.followerReads, 0);
    });

    test('no hub call once the online services consent is withdrawn', () async {
      // Opening a tab is not a gesture of the user (ADR-073 D1).
      final p = await fresh(consent: 'withdrawn');
      await loadContactPromptInputs(p);
      expect(ffi.followerReads, 0);
      expect(shouldOfferContactPrompt(p), isFalse);
    });

    test('no hub call before registration', () async {
      final p = await fresh(registered: false);
      await loadContactPromptInputs(p);
      expect(ffi.followerReads, 0);
    });
  });

  // The invitation at pairing and borrow time asks about the card as seen by
  // paired libraries: those are the people it is about to be needed by.
  group('shouldInviteContactCard', () {
    test(
      'asks when the card is empty and paired libraries receive it',
      () async {
        final p = await provider(storedContact: '', followers: []);
        expect(p.contactAudience.pairedPeers, isTrue);
        expect(p.shouldInviteContactCard, isTrue);
      },
    );

    test('never asks once the card carries something', () async {
      final p = await provider(storedContact: 'Ask at the desk', followers: []);
      expect(p.shouldInviteContactCard, isFalse);
    });

    test('never asks when the owner unticked paired libraries', () async {
      // They chose not to share it with peers: asking again at every pairing
      // would argue with that choice.
      final p = await provider(
        storedContact: '',
        followers: [],
        audience: 'directory',
      );
      expect(p.shouldInviteContactCard, isFalse);
    });

    test(
      'never asks before registration: the card would reach nobody',
      () async {
        final p = await provider(
          storedContact: '',
          followers: [],
          registered: false,
        );
        expect(p.shouldInviteContactCard, isFalse);
      },
    );
  });
}
