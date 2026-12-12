import 'package:flutter_test/flutter_test.dart';

import 'package:bibliogenius/models/catalog_push_mode.dart';
import 'package:bibliogenius/models/hub_directory.dart';

HubFollow _follower({
  required int id,
  String status = 'active',
  String? key = 'abababababababababababababababababababababababababababababababab',
  String? version = '1.3.0+600',
  String? readerStatus = 'reader',
}) => HubFollow(
  id: id,
  followerNodeId: 'reader-$id',
  followedNodeId: 'owner',
  status: status,
  createdAt: '2026-10-19T00:00:00Z',
  followerX25519PublicKey: key,
  followerAppVersion: version,
  catalogReaderStatus: readerStatus,
);

void main() {
  group('compareAppVersions', () {
    test('orders by major, minor, patch', () {
      expect(compareAppVersions('1.3.0', '1.2.9'), greaterThan(0));
      expect(compareAppVersions('1.2.9', '1.3.0'), lessThan(0));
      expect(compareAppVersions('2.0.0', '1.9.9'), greaterThan(0));
      expect(compareAppVersions('1.3.0', '1.3.0'), 0);
    });

    test('a build number only breaks a tie when both carry one', () {
      expect(compareAppVersions('1.3.0+601', '1.3.0+600'), greaterThan(0));
      expect(compareAppVersions('1.3.0+600', '1.3.0'), 0);
      expect(compareAppVersions('1.3.0', '1.3.0+600'), 0);
    });

    test('a short core is padded with zeros', () {
      expect(compareAppVersions('1.3', '1.3.0'), 0);
      expect(compareAppVersions('2', '1.9.9'), greaterThan(0));
    });

    test('an unparseable version is the lowest there is', () {
      expect(compareAppVersions('dev', '1.3.0'), lessThan(0));
      expect(compareAppVersions('1.3.0', ''), greaterThan(0));
      expect(compareAppVersions('x', 'y'), 0);
    });
  });

  group('decideCatalogPushMode', () {
    test('a public library stays in clear whatever its followers run', () {
      final mode = decideCatalogPushMode(
        isListed: true,
        requiresApproval: false,
        followers: [_follower(id: 1)],
      );
      expect(mode, CatalogPushMode.clear);
    });

    test('an unlisted library with no follower encrypts', () {
      final mode = decideCatalogPushMode(
        isListed: false,
        requiresApproval: true,
        followers: const [],
      );
      expect(mode, CatalogPushMode.encrypted);
    });

    test('encrypts when every active follower can read it', () {
      final mode = decideCatalogPushMode(
        isListed: true,
        requiresApproval: true,
        followers: [
          _follower(id: 1),
          _follower(id: 2, version: '1.4.2+700'),
          // Not readers: pending and rejected follows do not count.
          _follower(id: 3, status: 'pending', version: '1.0.0'),
          _follower(id: 4, status: 'rejected', version: null),
        ],
      );
      expect(mode, CatalogPushMode.encrypted);
    });

    test('one follower below the floor keeps the catalog in clear', () {
      final mode = decideCatalogPushMode(
        isListed: false,
        requiresApproval: true,
        followers: [_follower(id: 1), _follower(id: 2, version: '1.2.3+498')],
      );
      expect(mode, CatalogPushMode.clear);
    });

    test('an unknown version reads as too old', () {
      final mode = decideCatalogPushMode(
        isListed: false,
        requiresApproval: true,
        followers: [_follower(id: 1, version: null)],
      );
      expect(mode, CatalogPushMode.clear);
    });

    test('a follower without a key cannot be wrapped for', () {
      final mode = decideCatalogPushMode(
        isListed: false,
        requiresApproval: true,
        followers: [_follower(id: 1, key: null)],
      );
      expect(mode, CatalogPushMode.clear);
    });

    test('an active follower off the readers list does not count', () {
      // An ex-peer still following on an old build: it gets no wrap, so it
      // must not hold every real reader back in clear either (R1+).
      final mode = decideCatalogPushMode(
        isListed: false,
        requiresApproval: true,
        followers: [
          _follower(id: 1),
          _follower(id: 2, version: '1.2.3+498', readerStatus: 'not_reader'),
          _follower(id: 3, key: null, readerStatus: 'not_reader'),
        ],
      );
      expect(mode, CatalogPushMode.encrypted);
    });

    test('a follower whose key changed is no reader: the catalog stays '
        'encrypted', () {
      // A reinstall, or a key the hub substituted: the follower gets no
      // wrap until the owner approves or pairs it again, and must not push
      // the catalog back to clear for everyone (rule (b)).
      final mode = decideCatalogPushMode(
        isListed: false,
        requiresApproval: true,
        followers: [
          _follower(id: 1),
          _follower(id: 2, readerStatus: 'key_mismatch'),
        ],
      );
      expect(mode, CatalogPushMode.encrypted);
    });

    test('the version of a follower whose key changed is not consulted', () {
      // Whatever the hub says about its build: it is not a reader.
      for (final version in <String?>['1.2.3+498', null, '']) {
        final mode = decideCatalogPushMode(
          isListed: false,
          requiresApproval: true,
          followers: [
            _follower(id: 1),
            _follower(id: 2, version: version, readerStatus: 'key_mismatch'),
          ],
        );
        expect(mode, CatalogPushMode.encrypted, reason: 'version $version');
      }
    });

    test('a follower whose key the hub no longer returns is no reader', () {
      final mode = decideCatalogPushMode(
        isListed: false,
        requiresApproval: true,
        followers: [
          _follower(id: 1, key: null, readerStatus: 'key_mismatch'),
        ],
      );
      expect(mode, CatalogPushMode.encrypted);
    });

    test('a public library stays in clear even with a key mismatch', () {
      final mode = decideCatalogPushMode(
        isListed: true,
        requiresApproval: false,
        followers: [_follower(id: 1, readerStatus: 'key_mismatch')],
      );
      expect(mode, CatalogPushMode.clear);
    });

    test('a follower the owner never let in keeps the catalog in clear', () {
      // Approved without a key to pin, or followed while the library was
      // public: it gets no wrap, so encrypting would lock it out.
      final mode = decideCatalogPushMode(
        isListed: false,
        requiresApproval: true,
        followers: [
          _follower(id: 1),
          _follower(id: 2, key: null, readerStatus: 'unknown'),
        ],
      );
      expect(mode, CatalogPushMode.clear);
    });

    test('an unknown reader status is judged on the follower alone', () {
      expect(
        decideCatalogPushMode(
          isListed: false,
          requiresApproval: true,
          followers: [_follower(id: 1, readerStatus: null)],
        ),
        CatalogPushMode.encrypted,
      );
      expect(
        decideCatalogPushMode(
          isListed: false,
          requiresApproval: true,
          followers: [
            _follower(id: 1, version: '1.2.3', readerStatus: null),
          ],
        ),
        CatalogPushMode.clear,
      );
    });

    test('the floor is the version that ships the reader', () {
      expect(encryptedCatalogMinAppVersion, '1.3.0');
      expect(
        followerCanReadEncryptedCatalog(_follower(id: 1, version: '1.3.0')),
        isTrue,
      );
      expect(
        followerCanReadEncryptedCatalog(_follower(id: 1, version: '1.2.99')),
        isFalse,
      );
    });
  });

  // ADR-077 D5: the covers of an encrypted catalog are encrypted only when
  // every follower and every paired peer runs a build that opens them.
  group('decideCatalogPush', () {
    const coverFloor = '1.6.0';
    HubFollow coverReader(int id, {String version = '1.6.0+520'}) =>
        _follower(id: id, version: version);

    CatalogPush decide({
      bool isListed = false,
      bool requiresApproval = true,
      required List<HubFollow> followers,
      List<String?> peerLibraryUuids = const [],
    }) => decideCatalogPush(
      isListed: isListed,
      requiresApproval: requiresApproval,
      followers: followers,
      peerLibraryUuids: peerLibraryUuids,
      coverMinAppVersion: coverFloor,
    );

    test('a clear catalog keeps clear covers, whatever the readers run', () {
      expect(
        decide(
          isListed: true,
          requiresApproval: false,
          followers: [coverReader(1)],
          peerLibraryUuids: ['reader-1'],
        ),
        CatalogPush.clear,
      );
      // A follower too old for the catalog itself.
      expect(
        decide(followers: [_follower(id: 1, version: '1.2.3')]),
        CatalogPush.clear,
      );
    });

    test('every reader on the cover build: catalog and covers encrypted', () {
      expect(
        decide(
          followers: [coverReader(1), coverReader(2, version: '1.7.0')],
          peerLibraryUuids: ['reader-1'],
        ),
        CatalogPush.encryptedWithEncryptedCovers,
      );
      expect(
        decide(followers: const []),
        CatalogPush.encryptedWithEncryptedCovers,
      );
    });

    test('a reader on a build that reads the catalog but not the covers '
        'keeps the covers clear', () {
      expect(
        decide(followers: [coverReader(1), _follower(id: 2)]),
        CatalogPush.encryptedWithClearCovers,
      );
    });

    test('a follower whose key changed counts for the covers, on an old '
        'build', () {
      // It still holds cover addresses in the entries it cached: an old
      // build would hand it an encrypted blob as an image.
      expect(
        decide(
          followers: [
            coverReader(1),
            _follower(id: 2, version: '1.5.1', readerStatus: 'key_mismatch'),
          ],
        ),
        CatalogPush.encryptedWithClearCovers,
      );
      for (final version in <String?>[null, '']) {
        expect(
          decide(
            followers: [
              _follower(id: 2, version: version, readerStatus: 'key_mismatch'),
            ],
          ),
          CatalogPush.encryptedWithClearCovers,
          reason: 'version "$version"',
        );
      }
      expect(
        decide(
          followers: [
            _follower(id: 2, version: '1.6.0', readerStatus: 'key_mismatch'),
          ],
        ),
        CatalogPush.encryptedWithEncryptedCovers,
      );
    });

    test('a follower the owner withdrew does not hold the covers back', () {
      expect(
        decide(
          followers: [
            coverReader(1),
            _follower(id: 2, version: '1.2.3', readerStatus: 'not_reader'),
          ],
        ),
        CatalogPush.encryptedWithEncryptedCovers,
      );
    });

    test('follows that are not active are not consulted', () {
      expect(
        decide(
          followers: [
            coverReader(1),
            _follower(id: 2, status: 'pending', version: '1.0.0'),
            _follower(id: 3, status: 'rejected', version: null),
            _follower(id: 4, status: 'blocked', version: '1.0.0'),
          ],
        ),
        CatalogPush.encryptedWithEncryptedCovers,
      );
    });

    test('a paired peer with no matching follower keeps the covers clear', () {
      expect(
        decide(
          followers: [coverReader(1)],
          peerLibraryUuids: ['reader-1', 'some-other-library'],
        ),
        CatalogPush.encryptedWithClearCovers,
      );
    });

    test('a pending pairing counts like any other row', () {
      // The decision is given every row: a pending one is a uuid like the
      // others, and matches nothing until its library follows.
      expect(
        decide(followers: [coverReader(1)], peerLibraryUuids: ['pending-peer']),
        CatalogPush.encryptedWithClearCovers,
      );
    });

    test('a paired peer without a library uuid matches nothing', () {
      for (final uuid in <String?>[null, '']) {
        expect(
          decide(followers: [coverReader(1)], peerLibraryUuids: [uuid]),
          CatalogPush.encryptedWithClearCovers,
          reason: 'uuid "$uuid"',
        );
      }
    });

    test('a paired peer must match a follower that is a reader', () {
      for (final status in <String?>['key_mismatch', 'not_reader', null]) {
        expect(
          decide(
            followers: [
              _follower(id: 1, version: '1.6.0', readerStatus: status),
            ],
            peerLibraryUuids: ['reader-1'],
          ),
          CatalogPush.encryptedWithClearCovers,
          reason: 'status $status',
        );
      }
    });

    test('a paired peer must match an active follow', () {
      expect(
        decide(
          followers: [_follower(id: 1, status: 'pending', version: '1.6.0')],
          peerLibraryUuids: ['reader-1'],
        ),
        CatalogPush.encryptedWithClearCovers,
      );
    });

    test('a paired peer whose follower runs an old build keeps the covers '
        'clear', () {
      expect(
        decide(followers: [_follower(id: 1)], peerLibraryUuids: ['reader-1']),
        CatalogPush.encryptedWithClearCovers,
      );
    });

    test('library uuids are compared as the core compares them', () {
      // Trimmed and in lower case: a peers row written otherwise is still
      // the follower's library, and must not keep the covers clear forever.
      for (final written in ['READER-1', ' reader-1 ', 'Reader-1']) {
        expect(
          decide(followers: [coverReader(1)], peerLibraryUuids: [written]),
          CatalogPush.encryptedWithEncryptedCovers,
          reason: '"$written"',
        );
      }
      expect(
        decide(followers: [coverReader(1)], peerLibraryUuids: ['reader-10']),
        CatalogPush.encryptedWithClearCovers,
      );
      // The follower side too: the hub writes node ids, not this device.
      const upper = HubFollow(
        id: 9,
        followerNodeId: ' READER-9 ',
        followedNodeId: 'owner',
        status: 'active',
        createdAt: '2026-10-19T00:00:00Z',
        followerX25519PublicKey: 'ab',
        followerAppVersion: '1.6.0',
        catalogReaderStatus: 'reader',
      );
      expect(
        decideCatalogPush(
          isListed: false,
          requiresApproval: true,
          followers: const [upper],
          peerLibraryUuids: const ['reader-9'],
          coverMinAppVersion: coverFloor,
        ),
        CatalogPush.encryptedWithEncryptedCovers,
      );
      expect(
        decide(followers: [coverReader(1)], peerLibraryUuids: ['   ']),
        CatalogPush.encryptedWithClearCovers,
      );
    });

    test('the catalog mode of each state', () {
      expect(CatalogPush.clear.mode, CatalogPushMode.clear);
      expect(
        CatalogPush.encryptedWithClearCovers.mode,
        CatalogPushMode.encrypted,
      );
      expect(
        CatalogPush.encryptedWithEncryptedCovers.mode,
        CatalogPushMode.encrypted,
      );
      expect(CatalogPush.clear.encryptsCovers, isFalse);
      expect(CatalogPush.encryptedWithClearCovers.encryptsCovers, isFalse);
      expect(CatalogPush.encryptedWithEncryptedCovers.encryptsCovers, isTrue);
    });

    test('the cover floor is never below the catalog floor', () {
      expect(
        compareAppVersions(
          encryptedCoverMinAppVersion,
          encryptedCatalogMinAppVersion,
        ),
        greaterThanOrEqualTo(0),
      );
    });
  });
}
