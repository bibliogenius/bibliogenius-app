// FFI Service - Wrapper for Rust FFI calls
// This service provides a clean interface to the Rust backend via FFI
// Used on native platforms (iOS, Android, macOS, Windows, Linux)

import 'package:flutter/foundation.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart'
    show Int64List;
import '../models/book.dart';
import '../models/collection.dart';
import '../models/collection_book.dart';
import '../models/collection_deletion_preview.dart';
import '../models/contact.dart';
import '../models/cover_candidate.dart';
import '../models/discovery.dart';
import '../models/recommendation.dart';
import '../models/tag.dart';
import '../src/rust/api/frb.dart' as frb;
import 'mdns_service.dart' show DiscoveredPeer;
import 'dart:convert';

/// Converts FrbTag to the Tag model.
/// Note: FrbTag includes parentId directly from Rust.
List<Tag> tagsFromFrb(List<frb.FrbTag> frbTags) {
  return frbTags
      .map(
        (t) => Tag(
          id: t.id,
          name: t.name,
          parentId: t.parentId,
          count: t.count.toInt(),
          totalCount: t.totalCount.toInt(),
          coverPaths: t.coverPaths,
          subtreeCount: t.subtreeCount.toInt(),
          subtreeTotalCount: t.subtreeTotalCount.toInt(),
          // A flat list: the shelf tree widgets build the hierarchy
          // themselves (see flattenShelfTree).
        ),
      )
      .toList();
}

/// Service that wraps the FFI calls to the Rust backend
/// This is used on native platforms instead of HTTP
class FfiService {
  static final FfiService _instance = FfiService._internal();
  factory FfiService() => _instance;
  FfiService._internal();

  /// Constructor for testing: allows subclassing without the singleton.
  @visibleForTesting
  FfiService.forTest();

  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  /// Mark as initialized after RustLib.init() and initBackend() succeed
  void markInitialized() {
    _isInitialized = true;
  }

  /// Health check
  String healthCheck() {
    try {
      return frb.healthCheck();
    } catch (e) {
      debugPrint('FFI healthCheck error: $e');
      return 'ERROR';
    }
  }

  /// Get version
  String getVersion() {
    try {
      return frb.getVersion();
    } catch (e) {
      debugPrint('FFI getVersion error: $e');
      return 'unknown';
    }
  }

  // ============ Library Name ============

  /// Update the library name directly in the Rust DB (library_config + libraries).
  /// Only touches the name field - no other settings are overwritten.
  Future<void> updateLibraryName(String name) async {
    try {
      await frb.updateLibraryNameFfi(name: name);
    } catch (e) {
      debugPrint('FFI updateLibraryName error: $e');
      rethrow;
    }
  }

  // ============ Books ============

  /// Get all books with optional filters
  Future<List<Book>> getBooks({
    String? status,
    String? title,
    String? tag,
  }) async {
    try {
      final frbBooks = await frb.getAllBooks(
        status: status,
        title: title,
        tag: tag,
      );
      return frbBooks.map(_frbBookToBook).toList();
    } catch (e) {
      debugPrint('FFI getBooks error: $e');
      rethrow;
    }
  }

  /// Get a single book by its uuid (cross-device identity).
  Future<Book> getBook(String uuid) async {
    try {
      final frbBook = await frb.getBookByUuid(uuid: uuid);
      return _frbBookToBook(frbBook);
    } catch (e) {
      debugPrint('FFI getBook error: $e');
      rethrow;
    }
  }

  /// Count total books
  Future<int> countBooks() async {
    try {
      final count = await frb.countBooks();
      return count.toInt();
    } catch (e) {
      debugPrint('FFI countBooks error: $e');
      return 0;
    }
  }

  /// Get all tags with counts
  Future<List<Tag>> getTags() async {
    try {
      final frbTags = await frb.getAllTags();

      return tagsFromFrb(frbTags);
    } catch (e) {
      debugPrint('FFI getTags error: $e');
      return [];
    }
  }

  /// Books in the default library view that sit on no shelf. Zero on error:
  /// the card it feeds then simply stays hidden.
  Future<int> countUnshelvedBooks() async {
    try {
      final count = await frb.countUnshelvedBooks();
      return count.toInt();
    } catch (e) {
      debugPrint('FFI countUnshelvedBooks error: $e');
      return 0;
    }
  }

  /// Create a new tag
  Future<Tag> createTag(String name, {String? parentId}) async {
    try {
      final t = await frb.createTag(name: name, parentId: parentId);
      return Tag(
        id: t.id,
        name: t.name,
        parentId: t.parentId,
        count: t.count.toInt(),
      );
    } catch (e) {
      debugPrint('FFI createTag error: $e');
      rethrow;
    }
  }

  /// Update a tag addressed by its uuid. The parent reference is also a uuid.
  Future<Tag> updateTag(String uuid, String name, {String? parentId}) async {
    try {
      final t = await frb.updateTagByUuid(
        uuid: uuid,
        name: name,
        parentId: parentId,
      );
      return Tag(
        id: t.id,
        name: t.name,
        parentId: t.parentId,
        count: t.count.toInt(),
      );
    } catch (e) {
      debugPrint('FFI updateTag error: $e');
      rethrow;
    }
  }

  /// Delete a tag addressed by its uuid (cross-device identity).
  Future<void> deleteTag(String uuid) async {
    try {
      await frb.deleteTagByUuid(uuid: uuid);
    } catch (e) {
      debugPrint('FFI deleteTag error: $e');
      rethrow;
    }
  }

  /// Remove a shelf name from every book's subjects (synthetic shelf delete).
  Future<void> removeSubject(String name) async {
    try {
      await frb.removeSubject(name: name);
    } catch (e) {
      debugPrint('FFI removeSubject error: $e');
      rethrow;
    }
  }

  /// Reorder books by updating shelf positions
  Future<void> reorderBooks(List<String> bookIds) async {
    try {
      await frb.reorderBooks(bookIds: bookIds);
    } catch (e) {
      debugPrint('FFI reorderBooks error: $e');
      rethrow;
    }
  }

  // ============ Contacts ============

  /// Get all contacts with optional filters
  Future<List<Contact>> getContacts({int? libraryId, String? type}) async {
    try {
      final frbContacts = await frb.getAllContacts(
        libraryId: libraryId,
        contactType: type,
      );
      return frbContacts.map(_frbContactToContact).toList();
    } catch (e) {
      debugPrint('FFI getContacts error: $e');
      rethrow;
    }
  }

  /// Get a single contact by ID
  Future<Contact> getContact(String uuid) async {
    try {
      final frbContact = await frb.getContactByUuid(uuid: uuid);
      return _frbContactToContact(frbContact);
    } catch (e) {
      debugPrint('FFI getContact error: $e');
      rethrow;
    }
  }

  /// Count total contacts
  Future<int> countContacts() async {
    try {
      final count = await frb.countContacts();
      return count.toInt();
    } catch (e) {
      debugPrint('FFI countContacts error: $e');
      return 0;
    }
  }

  /// Create a new contact
  Future<Contact> createContact(Contact contact) async {
    try {
      final frbContact = frb.FrbContact(
        // FrbContact.id is the contact's uuid (backend-owned; null on create).
        id: contact.id,
        contactType: contact.type,
        name: contact.name,
        firstName: contact.firstName,
        email: contact.email,
        phone: contact.phone,
        address: contact.address,
        streetAddress: contact.streetAddress,
        postalCode: contact.postalCode,
        city: contact.city,
        country: contact.country,
        latitude: contact.latitude,
        longitude: contact.longitude,
        notes: contact.notes,
        userId: contact.userId,
        libraryOwnerId: contact.libraryOwnerId,
        isActive: contact.isActive,
      );

      final created = await frb.createContact(contact: frbContact);
      return _frbContactToContact(created);
    } catch (e) {
      debugPrint('FFI createContact error: $e');
      rethrow;
    }
  }

  /// Update an existing contact
  Future<Contact> updateContact(Contact contact) async {
    try {
      final frbContact = frb.FrbContact(
        // FrbContact.id is the contact's uuid; the update is addressed by it.
        id: contact.id,
        contactType: contact.type,
        name: contact.name,
        firstName: contact.firstName,
        email: contact.email,
        phone: contact.phone,
        address: contact.address,
        streetAddress: contact.streetAddress,
        postalCode: contact.postalCode,
        city: contact.city,
        country: contact.country,
        latitude: contact.latitude,
        longitude: contact.longitude,
        notes: contact.notes,
        userId: contact.userId,
        libraryOwnerId: contact.libraryOwnerId,
        isActive: contact.isActive,
      );

      final updated = await frb.updateContact(contact: frbContact);
      return _frbContactToContact(updated);
    } catch (e) {
      debugPrint('FFI updateContact error: $e');
      rethrow;
    }
  }

  /// Delete a contact by its uuid (cross-device identity).
  Future<void> deleteContact(String uuid) async {
    try {
      await frb.deleteContactByUuid(uuid: uuid);
    } catch (e) {
      debugPrint('FFI deleteContact error: $e');
      rethrow;
    }
  }

  // ============ Loans ============

  /// Get all loans
  Future<List<frb.FrbLoan>> getAllLoans() async {
    try {
      return await frb.getAllLoans();
    } catch (e) {
      debugPrint('FFI getAllLoans error: $e');
      return [];
    }
  }

  /// Count active loans
  Future<int> countActiveLoans() async {
    try {
      final count = await frb.countActiveLoans();
      return count.toInt();
    } catch (e) {
      debugPrint('FFI countActiveLoans error: $e');
      return 0;
    }
  }

  /// Count returned loans (for cleanup confirmation)
  Future<int> countReturnedLoans() async {
    try {
      final count = await frb.countReturnedLoans();
      return count.toInt();
    } catch (e) {
      debugPrint('FFI countReturnedLoans error: $e');
      return 0;
    }
  }

  /// Delete all returned loans, returns the number deleted
  Future<int> deleteReturnedLoans() async {
    try {
      final count = await frb.deleteReturnedLoans();
      return count.toInt();
    } catch (e) {
      debugPrint('FFI deleteReturnedLoans error: $e');
      rethrow;
    }
  }

  // ============ P2P Request Cleanup ============

  /// Count closed incoming requests (not pending)
  Future<int> countClosedIncomingRequests() async {
    try {
      final count = await frb.countClosedIncomingRequests();
      return count.toInt();
    } catch (e) {
      debugPrint('FFI countClosedIncomingRequests error: $e');
      return 0;
    }
  }

  /// Delete all closed incoming requests, returns the number deleted
  Future<int> deleteClosedIncomingRequests() async {
    try {
      final count = await frb.deleteClosedIncomingRequests();
      return count.toInt();
    } catch (e) {
      debugPrint('FFI deleteClosedIncomingRequests error: $e');
      rethrow;
    }
  }

  /// Count closed outgoing requests (not pending)
  Future<int> countClosedOutgoingRequests() async {
    try {
      final count = await frb.countClosedOutgoingRequests();
      return count.toInt();
    } catch (e) {
      debugPrint('FFI countClosedOutgoingRequests error: $e');
      return 0;
    }
  }

  /// Delete all closed outgoing requests, returns the number deleted
  Future<int> deleteClosedOutgoingRequests() async {
    try {
      final count = await frb.deleteClosedOutgoingRequests();
      return count.toInt();
    } catch (e) {
      debugPrint('FFI deleteClosedOutgoingRequests error: $e');
      rethrow;
    }
  }

  /// Return a loan
  Future<void> returnLoan(String uuid) async {
    try {
      await frb.returnLoanByUuid(uuid: uuid);
    } catch (e) {
      debugPrint('FFI returnLoan error: $e');
      rethrow;
    }
  }

  // ============ E2EE Identity ============

  /// Get the node's E2EE public keys as JSON string, or null if not initialized.
  Future<String?> getPublicKeys() async {
    try {
      return await frb.getPublicKeysFfi();
    } catch (e) {
      debugPrint('FFI getPublicKeys error: $e');
      return null;
    }
  }

  // ============ Books Write Operations ============

  Future<frb.FrbBook> createBook(frb.FrbBook book) async {
    try {
      return await frb.createBook(book: book);
    } catch (e) {
      debugPrint('FFI createBook error: $e');
      rethrow;
    }
  }

  Future<frb.FrbBook> updateBook(String uuid, frb.FrbBook book) async {
    try {
      return await frb.updateBookByUuid(uuid: uuid, book: book);
    } catch (e) {
      debugPrint('FFI updateBook error: $e');
      rethrow;
    }
  }

  Future<void> deleteBook(String uuid) async {
    try {
      await frb.deleteBookByUuid(uuid: uuid);
    } catch (e) {
      debugPrint('FFI deleteBook error: $e');
      rethrow;
    }
  }

  // ============ Cover Enrichment ============

  Future<int> enrichMissingCovers() async {
    try {
      return await frb.enrichMissingCovers();
    } catch (e) {
      debugPrint('FFI enrichMissingCovers error: $e');
      return 0;
    }
  }

  Future<String?> searchCoverForBook(String isbn) async {
    try {
      return await frb.searchCoverForBook(isbn: isbn);
    } catch (e) {
      debugPrint('FFI searchCoverForBook error: $e');
      return null;
    }
  }

  Future<String?> searchCoverByTitle(
    String title,
    String? author, {
    bool enableGoogle = false,
  }) async {
    try {
      debugPrint(
        'FFI searchCoverByTitle: title="$title", author="$author", enableGoogle=$enableGoogle',
      );
      final result = await frb.searchCoverByTitle(
        title: title,
        author: author,
        enableGoogle: enableGoogle,
      );
      debugPrint('FFI searchCoverByTitle: result=$result');
      return result;
    } catch (e) {
      debugPrint('FFI searchCoverByTitle error: $e');
      return null;
    }
  }

  // ============ Cover From A Web Page ============

  /// Fetch the cover of the book shown at [url] (a publisher page or the
  /// image itself). Unlike the searches above, failures are not swallowed:
  /// the Rust side throws a stable error code (a `String`, such as
  /// `no_image_found`) that the caller turns into a message.
  Future<frb.FrbWebCover> fetchCoverFromWebPage(String url, {String? isbn}) =>
      frb.fetchCoverFromWebPage(url: url, isbn: isbn);

  /// Fetch one candidate listed by [fetchCoverFromWebPage], when the user
  /// steps to the next image. Same error codes.
  Future<frb.FrbWebCover> fetchWebCoverImage(String imageUrl) =>
      frb.fetchWebCoverImage(imageUrl: imageUrl);

  /// Look for a book's cover on its publisher's site, found from its ISBN:
  /// the search's steps, then the cover or a stable error code (see
  /// [frb.findCoverOnPublisherSite]).
  Stream<frb.FrbPublisherLookupEvent> findCoverOnPublisherSite({
    required String isbn,
    required String title,
    required String authors,
    String? publisher,
  }) => frb.findCoverOnPublisherSite(
    isbn: isbn,
    title: title,
    authors: authors,
    publisher: publisher,
  );

  /// The publisher's site [findCoverOnPublisherSite] would look on first for
  /// this book, from the engine's table alone: no request is sent.
  Future<String?> publisherSiteFor({required String isbn, String? publisher}) =>
      frb.publisherSiteFor(isbn: isbn, publisher: publisher);

  /// Fetch one candidate listed by [findCoverOnPublisherSite], under the
  /// same rules as the lookup.
  Stream<frb.FrbPublisherLookupEvent> fetchPublisherCoverImage(
    String imageUrl,
  ) => frb.fetchPublisherCoverImage(imageUrl: imageUrl);

  /// Remember that the cover file just saved for [bookId] came from
  /// [imageUrl]. Best effort: losing it only means Open Library will later
  /// not be offered that address.
  Future<void> recordWebCoverOrigin(String bookId, String imageUrl) async {
    try {
      await frb.recordWebCoverOrigin(bookId: bookId, imageUrl: imageUrl);
    } catch (e) {
      debugPrint('FFI recordWebCoverOrigin error: $e');
    }
  }

  // ============ Multi-Cover Search ============

  /// Search ALL enabled cover sources in parallel for a given ISBN.
  /// Returns the candidates for the picker carousel and each source's answer.
  Future<CoverSearchResult> searchAllCoversForBook(String isbn) async {
    try {
      return _toSearchResult(await frb.searchAllCoversForBook(isbn: isbn));
    } catch (e) {
      debugPrint('FFI searchAllCoversForBook error: $e');
      return _bridgeFailure(e);
    }
  }

  /// Search ALL enabled sources by title in parallel for the cover picker.
  Future<CoverSearchResult> searchAllCoversByTitle(
    String title,
    String? author, {
    bool enableGoogle = false,
  }) async {
    try {
      return _toSearchResult(
        await frb.searchAllCoversByTitle(
          title: title,
          author: author,
          enableGoogle: enableGoogle,
        ),
      );
    } catch (e) {
      debugPrint('FFI searchAllCoversByTitle error: $e');
      return _bridgeFailure(e);
    }
  }

  CoverSearchResult _toSearchResult(frb.FrbCoverSearchResult result) {
    return CoverSearchResult(
      candidates: result.candidates
          .map(
            (r) => CoverCandidate(
              url: r.url,
              source: r.source,
              language: r.language,
            ),
          )
          .toList(),
      sources: result.sources
          .map(
            (s) => CoverSourceStatus(
              source: s.source,
              state: s.state,
              detail: s.detail,
            ),
          )
          .toList(),
    );
  }

  /// The bridge itself failing is a search that did not happen, not a book
  /// without a cover: returning an empty candidate list alone would have the
  /// caller announce an absence it never verified.
  CoverSearchResult _bridgeFailure(Object error) => CoverSearchResult(
    candidates: const [],
    sources: [
      CoverSourceStatus(
        source: 'BiblioGenius',
        state: 'unavailable',
        detail: error.toString(),
      ),
    ],
  );

  // ============ Metadata Lookup ============

  /// Look up book metadata from external sources by ISBN.
  /// Returns a map of field names to values, or null if not found.
  Future<Map<String, String?>?> lookupBookMetadata(
    String isbn, {
    String? lang,
  }) async {
    try {
      final meta = await frb.lookupBookMetadata(isbn: isbn, lang: lang);
      if (meta == null) return null;
      return {
        'title': meta.title,
        'author': meta.author,
        'publisher': meta.publisher,
        'publication_year': meta.publicationYear,
        'cover_url': meta.coverUrl,
        'summary': meta.summary,
        'page_count': meta.pageCount?.toString(),
      };
    } catch (e) {
      debugPrint('FFI lookupBookMetadata error: $e');
      return null;
    }
  }

  // ============ Bulk Metadata Gap-Fill (ADR-041) ============

  /// Library completeness statistic over owned books.
  Future<frb.FrbCompletenessStats> metadataFillStats() =>
      frb.metadataFillStats();

  /// Start (or resume) a bulk gap-fill run. Returns the batch id. `languages`
  /// is the user's reading-language config, joined for summary coherence.
  /// `lotLimit` caps how many books this invocation processes before the run
  /// pauses as resumable (the "small batches" nudge); null runs to completion.
  /// `missingField` scopes a fresh run to the books missing that one field; a
  /// resume reuses the scope stored on the run and ignores it.
  Future<String> metadataFillStart({
    List<String>? languages,
    int? lotLimit,
    String? missingField,
  }) => frb.metadataFillStart(
    languages: (languages != null && languages.isNotEmpty)
        ? languages.join(',')
        : null,
    lotLimit: lotLimit,
    missingField: missingField,
  );

  /// Coverless owned books the active sources have already been asked about
  /// and answered empty (the startup sweep's conclusive marker).
  Future<int> metadataFillCoversSourcesHaveNot() async =>
      (await frb.metadataFillCoversSourcesHaveNot()).toInt();

  /// Owned books carrying no author at all. Its own axis: the fill campaign
  /// cannot write an author, so these are counted as complete everywhere else.
  Future<int> metadataFillBooksWithoutAuthor() async =>
      (await frb.metadataFillBooksWithoutAuthor()).toInt();

  /// How many books a run started now would process, narrowed to the books
  /// missing `missingField` when one is given.
  Future<int> metadataFillProcessable({String? missingField}) async =>
      (await frb.metadataFillProcessable(missingField: missingField)).toInt();

  /// Poll current/last run progress (null if never started).
  Future<frb.FrbFillProgress?> metadataFillProgress() =>
      frb.metadataFillProgress();

  /// Request cancellation of the active run.
  Future<void> metadataFillCancel() => frb.metadataFillCancel();

  /// Recently completed books with the still-active fields the fill added.
  Future<List<frb.FrbFilledBook>> metadataFillRecent({int limit = 50}) =>
      frb.metadataFillRecent(limit: limit);

  /// Owned, incomplete books with no ISBN (manual-fix list).
  Future<List<frb.FrbIncompleteBook>> metadataFillBooksWithoutIsbn() =>
      frb.metadataFillBooksWithoutIsbn();

  /// All owned, incomplete books with their missing fields, closest-to-complete
  /// first, for the manual completion overview.
  /// `missingField` / `noIsbnOnly` apply the overview's own filters backend
  /// side, so the capped slice is drawn from the filtered set.
  Future<List<frb.FrbIncompleteBookDetail>> metadataFillIncomplete({
    int? limit,
    String? missingField,
    bool noIsbnOnly = false,
  }) => frb.metadataFillIncomplete(
    limit: limit,
    missingField: missingField,
    noIsbnOnly: noIsbnOnly,
  );

  /// Undo a single filled field. Returns reverted | superseded | not_found.
  Future<String> metadataFillUndoField(int journalId) =>
      frb.metadataFillUndoField(journalId: journalId);

  /// Complete one book that has just been saved: every source is waited for
  /// and what they answer goes into the fields still empty (ADR-040). Can
  /// take many seconds and queues behind other single-book fills: never
  /// await it from a screen. `fields` comes back empty when nothing was added.
  Future<frb.FrbBookFill> metadataFillBook(
    String bookId, {
    List<String>? languages,
  }) => frb.metadataFillBook(
    bookId: bookId,
    languages: (languages != null && languages.isNotEmpty)
        ? languages.join(',')
        : null,
  );

  /// Undo all fields the fill added to one book in a batch. Returns count.
  Future<int> metadataFillUndoBook(String batchId, String bookId) =>
      frb.metadataFillUndoBook(batchId: batchId, bookId: bookId);

  /// Undo every field a whole run added. Returns reverted count.
  Future<int> metadataFillUndoRun(String batchId) =>
      frb.metadataFillUndoRun(batchId: batchId);

  // ============ Reimport to complete (ADR-071) ============

  /// Match parsed file rows against the library and fill what the matched
  /// books are missing (ISBN, publisher, publication year), None-only and
  /// journalled under one batch id. Creates no book and overwrites no value.
  Future<frb.FrbImportCompletionReport> importCompleteFromRows(
    List<frb.FrbImportRow> rows,
  ) => frb.importCompleteFromRows(rows: rows);

  /// Largest same-day group of owned books with no ISBN, or null when the
  /// library has none. Second signal behind the "reimport to complete" banner.
  Future<frb.FrbNoIsbnCluster?> importNoIsbnCluster() =>
      frb.importNoIsbnCluster();

  // ============ Account E2EE Sync ============
  //
  // Thin wrappers over the account-sync FFI. Each returns the raw JSON string
  // the Rust layer produces; the typed parsing lives in AccountSyncProvider.

  /// Cheap signed-in status: plaintext metadata only, no decrypt, no network.
  /// JSON `{signed_in, email, account_id, device_id}`.
  Future<String> accountStatus() => frb.accountStatusFfi();

  /// Score a candidate passphrase locally for the signup strength meter (100%
  /// local). JSON `{score 0-4, length, acceptable, warning, suggestions}`.
  Future<String> accountCheckPassphrase(String passphrase) =>
      frb.accountCheckPassphraseFfi(passphrase: passphrase);

  /// Create a NEW account on this device. Returns status JSON including the
  /// one-time `recovery_phrase` (24-word BIP39) to display ONCE. May fail with
  /// the routable prefixes `E_ACCOUNT_EXISTS` / `E_WEAK_PASSPHRASE`.
  Future<String> accountSignup({
    required String email,
    required String passphrase,
    required String deviceName,
  }) => frb.accountSignupFfi(
    email: email,
    passphrase: passphrase,
    deviceName: deviceName,
  );

  /// Join an EXISTING account with its passphrase (Path A). Returns status JSON.
  Future<String> accountEnrollPassphrase({
    required String email,
    required String passphrase,
    required String deviceName,
  }) => frb.accountEnrollPassphraseFfi(
    email: email,
    passphrase: passphrase,
    deviceName: deviceName,
  );

  /// NEW device, step 1: generate this device's lane key and return the
  /// `bg-pair` QR payload for an authorized device to scan (carries no secret).
  Future<String> accountGetDevicePairingQr(String deviceName) =>
      frb.accountGetDevicePairingQrFfi(deviceName: deviceName);

  /// AUTHORIZED device: seal the trousseau to the scanned `bg-pair` payload and
  /// register the device. Returns the `bg-sealed` payload to show back as a QR.
  Future<String> accountAuthorizeDevice(String pairingQrPayload) =>
      frb.accountAuthorizeDeviceFfi(pairingQrPayload: pairingQrPayload);

  /// NEW device, step 2: open the scanned `bg-sealed` payload with this device's
  /// identity, authenticate, and persist the session. Returns status JSON.
  Future<String> accountEnrollFromSealed(String sealedQrPayload) =>
      frb.accountEnrollFromSealedFfi(sealedQrPayload: sealedQrPayload);

  /// Fetch and adopt the signed device registry (H3). JSON
  /// `{devices:[{device_id, name, is_self}]}`.
  Future<String> accountRefreshDevices() => frb.accountRefreshDevicesFfi();

  /// Remove another device from the account's signed registry (soft revocation:
  /// the device stops syncing but keeps its keys). Refuses the current device.
  /// Returns the refreshed device list JSON, same shape as [accountRefreshDevices].
  ///
  /// With [keepItsData] the backend syncs first and takes over what the device
  /// had sent, and fails when that sync fails. Without it the device is removed
  /// at once, and what the other devices had not received from it is lost to them.
  Future<String> accountRemoveDevice(
    String deviceId, {
    bool keepItsData = true,
  }) => frb.accountRemoveDeviceFfi(
    deviceId: deviceId,
    keepItsData: keepItsData,
  );

  /// Run one sync cycle: refresh the device registry, then (on account-sync
  /// builds) pull/apply and push the data lanes. Returns status JSON
  /// (`{synced, applied?, pushed?, failed?}` or `{synced:false, reason, devices}`).
  /// `failed` counts lanes pulled but not merged: they are skipped so one
  /// unappliable entity cannot freeze the account's sync (ADR-056).
  Future<String> accountSyncNow() => frb.accountSyncNowFfi();

  /// The other devices of the account that announce themselves on the local
  /// network now (ADR-075). JSON `{devices:[{device_id, name}]}`, empty while
  /// the device registry is not held yet. No call to the hub.
  Future<String> accountLanDevices() => frb.accountLanDevicesFfi();

  /// Sync with one device of the account over the local network, without the
  /// hub: pull from it, then ask it to pull from this device (ADR-075, D5).
  /// JSON `{synced, applied?, covers?, failed?, peer?:{pulled, reason?},
  /// all_up_to_date?}` or `{synced:false, reason}` for the states the screen
  /// explains (`restart_required`, `peer_not_seen`, `peer_busy`, `signed_out`,
  /// `data_engine_unavailable`).
  Future<String> accountLanSyncBoth(String peerDeviceId) =>
      frb.accountLanSyncBothFfi(peerDeviceId: peerDeviceId);

  /// The pulls other devices of the account ask this one to make over the
  /// local network (ADR-075). Nobody taps here, so this is how the app learns
  /// that the database changed.
  Stream<frb.FrbAccountLanPulledEvent> accountLanPulls() =>
      frb.subscribeAccountLanPulls();

  /// Give the engine the peers the app sees on the local network, all of them
  /// each time. The app discovers them with the system's own service, not the
  /// engine's, so the exchange between the devices of an account (ADR-075)
  /// knows who is on the network only from here.
  void setPeersSeenByApp(List<DiscoveredPeer> peers) =>
      frb.setPeersSeenByAppFfi(peers: peers.map(toFrbPeer).toList());

  @visibleForTesting
  static frb.FrbDiscoveredPeer toFrbPeer(DiscoveredPeer p) =>
      frb.FrbDiscoveredPeer(
        name: p.name,
        host: p.host,
        port: p.port,
        addresses: p.addresses,
        libraryId: p.libraryId,
        ed25519PublicKey: p.ed25519PublicKey,
        x25519PublicKey: p.x25519PublicKey,
        discoveredAt: p.discoveredAt.toIso8601String(),
      );

  /// Whether this build can actually converge data across devices (compiled with
  /// the `account_sync` feature). The auto-sync scheduler queries this once and
  /// stays fully inert on default builds, where the data leg is a no-op.
  Future<bool> accountSyncCapable() => frb.accountSyncCapableFfi();

  /// Change the account passphrase from this signed-in device (ADR-042 lot B).
  /// The old passphrase is not needed: the device re-wraps the trousseau it
  /// already holds and the hub authenticates the change with the account key.
  /// May fail with the routable prefix `E_WEAK_PASSPHRASE`.
  Future<String> accountChangePassphrase(String newPassphrase) =>
      frb.accountChangePassphraseFfi(newPassphrase: newPassphrase);

  /// Sign out on this device: drop the in-RAM session and delete the encrypted
  /// row. Does not revoke the device server-side. Idempotent.
  Future<String> accountLogout() => frb.accountLogoutFfi();

  // ============ Converters ============

  /// Convert FrbCollection to Collection model
  Collection _frbCollectionToCollection(frb.FrbCollection fc) {
    return Collection(
      id: fc.id,
      name: fc.name,
      description: fc.description,
      source: fc.source,
      createdAt: fc.createdAt,
      updatedAt: fc.updatedAt,
      totalBooks: fc.totalBooks.toInt(),
      ownedBooks: fc.ownedBooks.toInt(),
    );
  }

  /// Convert FrbCollectionBook to CollectionBook model
  CollectionBook _frbCollectionBookToCollectionBook(frb.FrbCollectionBook cb) {
    return CollectionBook(
      bookId: cb.bookId,
      title: cb.title,
      isbn: cb.isbn,
      author: cb.author,
      coverUrl: cb.coverUrl,
      publisher: cb.publisher,
      publicationYear: cb.publicationYear,
      addedAt: DateTime.tryParse(cb.addedAt),
      isOwned: cb.isOwned,
      readingStatus: cb.readingStatus,
      volumeNumber: cb.volumeNumber,
    );
  }

  /// Convert FrbBook to Book model
  Book _frbBookToBook(frb.FrbBook fb) {
    return Book(
      // The FFI `id` is the book's uuid (cross-device identity).
      id: fb.id,
      title: fb.title,
      author: fb.author,
      isbn: fb.isbn,
      summary: fb.summary,
      publisher: fb.publisher,
      publicationYear: fb.publicationYear,
      coverUrl: fb.coverUrl, // largeCoverUrl derived from getter
      readingStatus: fb.readingStatus ?? 'to_read',
      userRating: fb.userRating,
      subjects: fb.subjects != null ? _parseSubjects(fb.subjects!) : null,
      startedReadingAt: fb.startedReadingAt != null
          ? DateTime.tryParse(fb.startedReadingAt!)
          : null,
      finishedReadingAt: fb.finishedReadingAt != null
          ? DateTime.tryParse(fb.finishedReadingAt!)
          : null,
      digitalFormats: fb.digitalFormats,
      owned: fb.owned,
      price: fb.price,
      private: fb.private,
      pageCount: fb.pageCount,
      shelfPosition: fb.shelfPosition,
      addedAt: fb.addedAt != null ? DateTime.tryParse(fb.addedAt!) : null,
      hubCoverUploadFailedAt: fb.hubCoverUploadFailedAt != null
          ? DateTime.tryParse(fb.hubCoverUploadFailedAt!)
          : null,
      // Null on write paths, which do not compute possession. Kept null rather
      // than coerced to false so the UI can tell "not lent" from "unknown".
      isBorrowed: fb.isBorrowed,
      isLent: fb.isLent,
      wanted: fb.wanted,
      wishedBy: fb.wishedBy,
    );
  }

  /// Convert FrbContact to Contact model
  Contact _frbContactToContact(frb.FrbContact fc) {
    return Contact(
      // The FFI `id` is the contact's uuid (cross-device identity).
      id: fc.id,
      type: fc.contactType,
      name: fc.name,
      firstName: fc.firstName,
      email: fc.email,
      phone: fc.phone,
      address: fc.address,
      streetAddress: fc.streetAddress,
      postalCode: fc.postalCode,
      city: fc.city,
      country: fc.country,
      latitude: fc.latitude,
      longitude: fc.longitude,
      notes: fc.notes,
      isActive: fc.isActive,
      userId: fc.userId,
      libraryOwnerId: fc.libraryOwnerId,
    );
  }

  /// Parse subjects JSON string to list
  List<String>? _parseSubjects(String jsonStr) {
    try {
      if (jsonStr.isEmpty) return null;
      final parsed = jsonDecode(jsonStr);
      if (parsed is List) {
        return parsed.map((e) => e.toString()).toList();
      }
      return null;
    } catch (e) {
      debugPrint('Error parsing subjects JSON: $e');
      return null;
    }
  }

  // ============ Memory Game ============

  /// Get available difficulty levels based on books with covers
  Future<List<String>> getMemoryDifficulties() async {
    try {
      return await frb.memoryGameAvailableDifficulties();
    } catch (e) {
      debugPrint('FFI memoryGameAvailableDifficulties error: $e');
      return [];
    }
  }

  /// Set up a new game: returns shuffled card pairs
  Future<frb.FrbMemoryDeal> setupMemoryGame(String difficulty) async {
    try {
      return await frb.memoryGameSetup(difficulty: difficulty);
    } catch (e) {
      debugPrint('FFI memoryGameSetup error: $e');
      rethrow;
    }
  }

  /// Submit a completed game and get the computed score
  Future<frb.FrbMemoryScore> finishMemoryGame({
    required String difficulty,
    required double elapsedSeconds,
    required int errors,
    required int pairsCount,
  }) async {
    try {
      return await frb.memoryGameFinish(
        difficulty: difficulty,
        elapsedSeconds: elapsedSeconds,
        errors: errors,
        pairsCount: pairsCount,
      );
    } catch (e) {
      debugPrint('FFI memoryGameFinish error: $e');
      rethrow;
    }
  }

  /// Get top memory game scores
  Future<List<frb.FrbMemoryScore>> getMemoryTopScores() async {
    try {
      return await frb.memoryGameTopScores();
    } catch (e) {
      debugPrint('FFI memoryGameTopScores error: $e');
      return [];
    }
  }

  /// Get leaderboard (peer scores)
  Future<List<frb.FrbMemoryLeaderboardEntry>> getMemoryLeaderboard() async {
    try {
      return await frb.memoryGameLeaderboard();
    } catch (e) {
      debugPrint('FFI memoryGameLeaderboard error: $e');
      return [];
    }
  }

  /// Refresh network leaderboard: sync with peers then return merged leaderboard
  Future<List<frb.FrbMemoryLeaderboardEntry>> refreshMemoryLeaderboard() async {
    try {
      return await frb.memoryGameRefreshLeaderboard();
    } catch (e) {
      debugPrint('FFI memoryGameRefreshLeaderboard error: $e');
      return [];
    }
  }

  /// Reset all local memory game scores.
  Future<void> resetMemoryScores() async {
    try {
      await frb.memoryGameResetScores();
    } catch (e) {
      debugPrint('FFI memoryGameResetScores error: $e');
    }
  }

  // ============ Sliding Puzzle ============

  /// Get available puzzle difficulty levels based on books with covers
  Future<List<String>> getPuzzleDifficulties() async {
    try {
      return await frb.puzzleAvailableDifficulties();
    } catch (e) {
      debugPrint('FFI puzzleAvailableDifficulties error: $e');
      return [];
    }
  }

  /// Set up a new puzzle: returns a board with shuffled tiles
  Future<frb.FrbPuzzleBoard> setupPuzzle(String difficulty) async {
    try {
      return await frb.puzzleSetup(difficulty: difficulty);
    } catch (e) {
      debugPrint('FFI puzzleSetup error: $e');
      rethrow;
    }
  }

  /// Submit a completed puzzle and get the computed score
  Future<frb.FrbPuzzleScore> finishPuzzle({
    required String difficulty,
    required int gridSize,
    required double elapsedSeconds,
    required int moveCount,
    required int parMoves,
  }) async {
    try {
      return await frb.puzzleFinish(
        difficulty: difficulty,
        gridSize: gridSize,
        elapsedSeconds: elapsedSeconds,
        moveCount: moveCount,
        parMoves: parMoves,
      );
    } catch (e) {
      debugPrint('FFI puzzleFinish error: $e');
      rethrow;
    }
  }

  /// Get top sliding puzzle scores
  Future<List<frb.FrbPuzzleScore>> getPuzzleTopScores() async {
    try {
      return await frb.puzzleTopScores();
    } catch (e) {
      debugPrint('FFI puzzleTopScores error: $e');
      return [];
    }
  }

  /// Get puzzle leaderboard (cached peer scores + local best)
  Future<List<frb.FrbPuzzleLeaderboardEntry>> getPuzzleLeaderboard() async {
    try {
      return await frb.puzzleGameLeaderboard();
    } catch (e) {
      debugPrint('FFI puzzleGameLeaderboard error: $e');
      return [];
    }
  }

  /// Refresh puzzle leaderboard: sync with peers then return merged leaderboard
  Future<List<frb.FrbPuzzleLeaderboardEntry>> refreshPuzzleLeaderboard() async {
    try {
      return await frb.puzzleGameRefreshLeaderboard();
    } catch (e) {
      debugPrint('FFI puzzleGameRefreshLeaderboard error: $e');
      return [];
    }
  }

  /// Reset all local sliding puzzle scores.
  Future<void> resetPuzzleScores() async {
    try {
      await frb.puzzleGameResetScores();
    } catch (e) {
      debugPrint('FFI puzzleGameResetScores error: $e');
    }
  }

  // ============ Hangman (FFI direct) ============

  /// Get available hangman difficulty levels
  Future<List<String>> getHangmanDifficulties() async {
    try {
      return await frb.hangmanAvailableDifficulties();
    } catch (e) {
      debugPrint('FFI hangmanAvailableDifficulties error: $e');
      rethrow;
    }
  }

  /// Set up a new hangman game with the given difficulty.
  /// [excludeBookIds] -- book IDs already played in the current session.
  Future<frb.FrbHangmanSetup> setupHangman(
    String difficulty, {
    List<String> excludeBookIds = const [],
  }) async {
    try {
      return await frb.hangmanSetup(
        difficulty: difficulty,
        excludeBookIds: excludeBookIds,
      );
    } catch (e) {
      debugPrint('FFI hangmanSetup error: $e');
      rethrow;
    }
  }

  /// Submit a completed hangman game and get the score back
  Future<frb.FrbHangmanScore> finishHangman({
    required String bookId,
    required String difficulty,
    required double elapsedSeconds,
    required int errors,
    required int hintsUsed,
    required bool won,
  }) async {
    try {
      return await frb.hangmanFinish(
        bookId: bookId,
        difficulty: difficulty,
        elapsedSeconds: elapsedSeconds,
        errors: errors,
        hintsUsed: hintsUsed,
        won: won,
      );
    } catch (e) {
      debugPrint('FFI hangmanFinish error: $e');
      rethrow;
    }
  }

  /// Get top hangman scores
  Future<List<frb.FrbHangmanScore>> getHangmanTopScores() async {
    try {
      return await frb.hangmanTopScores();
    } catch (e) {
      debugPrint('FFI hangmanTopScores error: $e');
      return [];
    }
  }

  /// Get hangman leaderboard
  Future<List<frb.FrbHangmanLeaderboardEntry>> getHangmanLeaderboard() async {
    try {
      return await frb.hangmanLeaderboard();
    } catch (e) {
      debugPrint('FFI hangmanLeaderboard error: $e');
      return [];
    }
  }

  /// Refresh hangman leaderboard: sync with peers then return merged leaderboard
  Future<List<frb.FrbHangmanLeaderboardEntry>>
  refreshHangmanLeaderboard() async {
    try {
      return await frb.hangmanRefreshLeaderboard();
    } catch (e) {
      debugPrint('FFI hangmanRefreshLeaderboard error: $e');
      return [];
    }
  }

  /// Reset all local hangman scores.
  Future<void> resetHangmanScores() async {
    try {
      await frb.hangmanResetScores();
    } catch (e) {
      debugPrint('FFI hangmanResetScores error: $e');
    }
  }

  // ============ Gamification (FFI direct) ============

  /// Get full gamification status (tracks, streak, achievements, config)
  Future<frb.FrbGamificationStatus> getGamificationStatus() async {
    return await frb.gamificationGetStatus();
  }

  /// Get gamification leaderboard
  Future<frb.FrbLeaderboardResponse> getGamificationLeaderboard() async {
    return await frb.gamificationGetLeaderboard();
  }

  /// Refresh gamification leaderboard
  Future<frb.FrbLeaderboardResponse> refreshGamificationLeaderboard() async {
    return await frb.gamificationRefreshLeaderboard();
  }

  /// Update gamification config
  Future<void> updateGamificationConfig({
    int? readingGoalYearly,
    String? achievementsStyle,
  }) async {
    await frb.gamificationUpdateConfig(
      readingGoalYearly: readingGoalYearly,
      achievementsStyle: achievementsStyle,
    );
  }

  /// Check and unlock eligible achievements
  Future<List<String>> checkAchievements() async {
    return await frb.gamificationCheckAchievements();
  }

  /// Update daily streak
  Future<frb.FrbStreakInfo> updateStreak() async {
    return await frb.gamificationUpdateStreak();
  }

  // ============ Installation profile (search settings) ============

  /// Read the persisted search-source toggles + API keys from the
  /// installation profile. The HTTP `/api/user/status` payload (FFI-mapped
  /// via `gamificationGetStatus`) does not carry these fields, so the
  /// settings screen calls this in addition to it.
  Future<frb.FrbSearchSettings> getSearchSettings() async {
    return await frb.installationProfileGetSearchSettings();
  }

  /// Persist the search-source toggles + API keys directly to the installation
  /// profile (DB). This is the durable write path in FFI mode: it does not rely
  /// on the embedded HTTP server, so toggles survive an app restart even when
  /// that server is down. Symmetric with [getSearchSettings].
  Future<void> setSearchSettings({
    required Map<String, bool> fallbackPreferences,
    required Map<String, String> apiKeys,
  }) async {
    await frb.installationProfileSetSearchSettings(
      fallbackPreferences: fallbackPreferences,
      apiKeys: apiKeys,
    );
  }

  // ============ Collections ============

  /// Get all collections with book counts.
  Future<List<Collection>> getCollections() async {
    try {
      final frbList = await frb.getAllCollections();
      return frbList.map(_frbCollectionToCollection).toList();
    } catch (e) {
      debugPrint('FFI getCollections error: $e');
      rethrow;
    }
  }

  /// Get a single collection by ID, or null if not found.
  Future<Collection?> getCollectionById(String id) async {
    try {
      final fc = await frb.getCollection(id: id);
      return fc == null ? null : _frbCollectionToCollection(fc);
    } catch (e) {
      debugPrint('FFI getCollectionById error: $e');
      rethrow;
    }
  }

  /// Create a new collection.
  Future<Collection> createCollection(
    String name, {
    String? description,
  }) async {
    try {
      final fc = await frb.createCollection(
        name: name,
        description: description,
      );
      return _frbCollectionToCollection(fc);
    } catch (e) {
      debugPrint('FFI createCollection error: $e');
      rethrow;
    }
  }

  /// Rename a collection. The Rust side trims the name and refuses a blank
  /// one, the favorites sentinel, and the typed favorites collection.
  Future<void> renameCollection(String id, String name) async {
    try {
      await frb.renameCollection(id: id, name: name);
    } catch (e) {
      debugPrint('FFI renameCollection error: $e');
      rethrow;
    }
  }

  /// Delete a collection by ID.
  Future<void> deleteCollection(String id) async {
    try {
      await frb.deleteCollection(id: id);
    } catch (e) {
      debugPrint('FFI deleteCollection error: $e');
      rethrow;
    }
  }

  /// Delete a collection along with eligible books (not loaned/borrowed,
  /// not in another collection, not on a shelf). Returns the IDs of books
  /// that were actually removed.
  Future<List<String>> deleteCollectionWithBooks(String id) async {
    try {
      final deleted = await frb.deleteCollectionWithBooks(id: id);
      return deleted.toList();
    } catch (e) {
      debugPrint('FFI deleteCollectionWithBooks error: $e');
      rethrow;
    }
  }

  /// Preview the delete-with-books flow: total, to-delete, to-keep.
  Future<CollectionDeletionPreview> getCollectionDeletionPreview(
    String id,
  ) async {
    try {
      final p = await frb.getCollectionDeletionPreview(id: id);
      return CollectionDeletionPreview(
        totalBooks: p.totalBooks.toInt(),
        toDelete: p.toDelete.toInt(),
        toKeep: p.toKeep.toInt(),
      );
    } catch (e) {
      debugPrint('FFI getCollectionDeletionPreview error: $e');
      rethrow;
    }
  }

  /// Get all books belonging to a collection.
  Future<List<CollectionBook>> getCollectionBooks(String collectionId) async {
    try {
      final frbList = await frb.getCollectionBooks(collectionId: collectionId);
      return frbList.map(_frbCollectionBookToCollectionBook).toList();
    } catch (e) {
      debugPrint('FFI getCollectionBooks error: $e');
      rethrow;
    }
  }

  /// Add a book to a collection (idempotent).
  Future<void> addBookToCollection(String collectionId, String bookId) async {
    try {
      await frb.addBookToCollection(collectionId: collectionId, bookId: bookId);
    } catch (e) {
      debugPrint('FFI addBookToCollection error: $e');
      rethrow;
    }
  }

  /// File a selection of books onto shelves and into collections in one
  /// transaction, optionally removing them from where they were selected.
  /// Returns how many books actually changed.
  Future<int> assignBooks({
    required List<String> bookIds,
    List<String> addShelves = const [],
    List<String> addCollectionIds = const [],
    List<String> removeShelves = const [],
    List<String> removeCollectionIds = const [],
  }) async {
    try {
      return await frb.assignBooksToShelvesAndCollections(
        bookIds: bookIds,
        addShelves: addShelves,
        addCollectionIds: addCollectionIds,
        removeShelves: removeShelves,
        removeCollectionIds: removeCollectionIds,
      );
    } catch (e) {
      debugPrint('FFI assignBooks error: $e');
      rethrow;
    }
  }

  /// Remove a book from a collection.
  Future<void> removeBookFromCollection(
    String collectionId,
    String bookId,
  ) async {
    try {
      await frb.removeBookFromCollection(
        collectionId: collectionId,
        bookId: bookId,
      );
    } catch (e) {
      debugPrint('FFI removeBookFromCollection error: $e');
      rethrow;
    }
  }

  /// Get all collections a book belongs to.
  Future<List<Collection>> getBookCollections(String bookId) async {
    try {
      final frbList = await frb.getBookCollections(bookId: bookId);
      return frbList.map(_frbCollectionToCollection).toList();
    } catch (e) {
      debugPrint('FFI getBookCollections error: $e');
      rethrow;
    }
  }

  /// Replace the set of collections a book belongs to.
  Future<void> updateBookCollections(
    String bookId,
    List<String> collectionIds,
  ) async {
    try {
      await frb.updateBookCollections(
        bookId: bookId,
        collectionIds: collectionIds,
      );
    } catch (e) {
      debugPrint('FFI updateBookCollections error: $e');
      rethrow;
    }
  }

  /// Mark a collection as a series (`source = 'series'`) or revert it to a plain
  /// manual collection. A series drives the reading-order frise on book detail.
  Future<void> markCollectionAsSeries(
    String collectionId,
    bool isSeries,
  ) async {
    try {
      await frb.markCollectionAsSeries(
        collectionId: collectionId,
        isSeries: isSeries,
      );
    } catch (e) {
      debugPrint('FFI markCollectionAsSeries error: $e');
      rethrow;
    }
  }

  /// Set (or clear, with `null`) a book's reading-order position within a
  /// collection. No-op if the book is not a member.
  Future<void> setBookVolumeNumber(
    String collectionId,
    String bookId,
    int? volumeNumber,
  ) async {
    try {
      await frb.setBookVolumeNumber(
        collectionId: collectionId,
        bookId: bookId,
        volumeNumber: volumeNumber,
      );
    } catch (e) {
      debugPrint('FFI setBookVolumeNumber error: $e');
      rethrow;
    }
  }

  // ============ mDNS Local Discovery (Modular) ============

  /// Check if mDNS discovery service is available
  bool isMdnsAvailable() {
    try {
      return frb.isMdnsAvailable();
    } catch (e) {
      debugPrint('FFI isMdnsAvailable error: $e');
      return false;
    }
  }

  /// Get the mDNS service type
  String getMdnsServiceType() {
    try {
      return frb.getMdnsServiceType();
    } catch (e) {
      debugPrint('FFI getMdnsServiceType error: $e');
      return '_bibliogenius._tcp.local.';
    }
  }

  /// Get locally discovered peers via mDNS
  Future<List<Map<String, dynamic>>> getLocalPeers() async {
    try {
      debugPrint('🔍 mDNS: Calling getLocalPeersFfi...');
      final peers = await frb.getLocalPeersFfi();
      debugPrint('🔍 mDNS: Found ${peers.length} peers');
      for (final p in peers) {
        debugPrint(
          '  📚 Peer: ${p.name} at ${p.addresses.firstOrNull}:${p.port}',
        );
      }
      return peers
          .map(
            (p) => {
              'name': p.name,
              'host': p.host,
              'port': p.port,
              'addresses': p.addresses,
              'library_id': p.libraryId,
              'discovered_at': p.discoveredAt,
            },
          )
          .toList();
    } catch (e) {
      debugPrint('FFI getLocalPeers error: $e');
      return [];
    }
  }

  /// Initialize mDNS service for local discovery
  Future<bool> initMdns(
    String libraryName,
    int port, {
    String? libraryId,
  }) async {
    try {
      await frb.initMdnsFfi(
        libraryName: libraryName,
        port: port,
        libraryId: libraryId,
      );
      return true;
    } catch (e) {
      debugPrint('FFI initMdns error: $e');
      return false;
    }
  }

  /// Stop mDNS service
  Future<void> stopMdns() async {
    try {
      await frb.stopMdnsFfi();
    } catch (e) {
      debugPrint('FFI stopMdns error: $e');
    }
  }

  // ============ Relay Config (FFI direct) ============

  /// Get the local relay config (relay_url, mailbox_uuid, write_token).
  /// Returns null if relay is not configured. read_token excluded (S2).
  /// [getRelayConfig] without the catch, for the consent inference.
  Future<frb.FrbRelayConfig?> getRelayConfigStrict() =>
      frb.getRelayConfigFfi();

  Future<frb.FrbRelayConfig?> getRelayConfig() async {
    try {
      return await frb.getRelayConfigFfi();
    } catch (e) {
      debugPrint('FFI getRelayConfig error: $e');
      return null;
    }
  }

  // ============ Hub Directory (FFI direct) ============

  /// Get the local hub directory config, or null if not yet registered.
  /// [hubDirectoryGetConfig] without the catch: null means "no local
  /// registration", an error stays an error. For callers that must tell
  /// "never registered" from "could not read" (the consent inference).
  Future<frb.FrbDirectoryConfig?> hubDirectoryGetConfigStrict() =>
      frb.hubDirectoryGetConfig();

  Future<frb.FrbDirectoryConfig?> hubDirectoryGetConfig() async {
    try {
      return await frb.hubDirectoryGetConfig();
    } catch (e) {
      debugPrint('FFI hubDirectoryGetConfig error: $e');
      return null;
    }
  }

  /// Export the hub write_token for Keychain backup (reinstall recovery).
  Future<String?> hubDirectoryExportWriteToken() async {
    try {
      return await frb.hubDirectoryExportWriteToken();
    } catch (e) {
      debugPrint('FFI hubDirectoryExportWriteToken error: $e');
      return null;
    }
  }

  /// Import a write_token recovered from Keychain after reinstall.
  Future<bool> hubDirectoryImportWriteToken({
    required String nodeId,
    required String writeToken,
  }) async {
    try {
      await frb.hubDirectoryImportWriteToken(
        nodeId: nodeId,
        writeToken: writeToken,
      );
      return true;
    } catch (e) {
      debugPrint('FFI hubDirectoryImportWriteToken error: $e');
      return false;
    }
  }

  /// The hub the Rust side actually talks to (persisted relay URL first,
  /// `.env` default otherwise). Null when the backend is not initialized.
  String? hubEffectiveUrl() {
    try {
      return frb.hubEffectiveUrl();
    } catch (e) {
      debugPrint('FFI hubEffectiveUrl error: $e');
      return null;
    }
  }

  /// Withdraws this installation's registration on the hub (ADR-073 D4):
  /// the core goes silent, then asks the hub to delete the profile and the
  /// relay mailbox named here. Answers 'done', 'pending' when the hub
  /// could not be asked (call again later with the same ids), or
  /// 'unconfirmed' when it refused every credential of this device
  /// (nothing more can be tried). Throws when
  /// nothing was changed, with 'account_signed_in' in the message while an
  /// encrypted account is on this device.
  Future<String> withdrawHubRegistration({
    String? nodeId,
    String? mailboxUuid,
  }) => frb.withdrawHubRegistration(nodeId: nodeId, mailboxUuid: mailboxUuid);

  /// Tells the Rust core whether it may contact the hub (ADR-073). The core
  /// has senders of its own (relay deposits when a book changes, the relay
  /// poller, the nudge listener): closed, they send nothing. Closed by
  /// default at every launch, until this is called with true.
  void setHubContactAllowed(bool allowed) {
    try {
      frb.setHubContactAllowed(allowed: allowed);
    } catch (e) {
      debugPrint('FFI setHubContactAllowed error: $e');
    }
  }

  /// Purges the local hub_directory_config, forcing fresh registration.
  Future<bool> hubDirectoryPurgeConfig() async {
    try {
      await frb.hubDirectoryPurgeConfig();
      return true;
    } catch (e) {
      debugPrint('FFI hubDirectoryPurgeConfig error: $e');
      return false;
    }
  }

  /// Returns the locally stored recovery code, if any.
  Future<String?> hubDirectoryGetRecoveryCode() async {
    try {
      return await frb.hubDirectoryGetRecoveryCode();
    } catch (e) {
      debugPrint('FFI hubDirectoryGetRecoveryCode error: $e');
      return null;
    }
  }

  /// Recovers a hub profile using a one-time recovery code.
  /// On success: returns the new config (write_token + recovery_code stored locally).
  ///
  /// Rethrows on error so callers can distinguish between "not recovered" causes
  /// (invalid code, 401, network failure) and act accordingly.
  /// SECURITY: recovery_code is treated like a password — never log its value.
  Future<frb.FrbDirectoryConfig?> hubDirectoryRecover({
    required String nodeId,
    required String recoveryCode,
  }) async {
    try {
      return await frb.hubDirectoryRecover(
        nodeId: nodeId,
        recoveryCode: recoveryCode,
      );
    } catch (e) {
      // Only log the error type, never the recovery_code argument.
      debugPrint('FFI hubDirectoryRecover error: $e');
      rethrow;
    }
  }

  /// Register or update the library profile on the hub directory.
  ///
  /// Rethrows on error so the caller can inspect the error message
  /// (e.g. to trigger 401 auto-recovery in HubDirectoryProvider).
  Future<frb.FrbDirectoryConfig?> hubDirectoryRegister(
    frb.FrbRegisterParams params,
  ) async {
    try {
      return await frb.hubDirectoryRegister(params: params);
    } catch (e) {
      debugPrint('FFI hubDirectoryRegister error: $e');
      rethrow;
    }
  }

  /// Read all non-null ISBNs from the local DB and push them to the hub.
  /// Returns the number of ISBNs pushed, or -1 on error.
  Future<int> hubDirectorySyncCatalog() async {
    try {
      final count = await frb.hubDirectorySyncCatalog();
      lastCatalogSyncError = null;
      return count;
    } catch (e) {
      debugPrint('FFI hubDirectorySyncCatalog error: $e');
      lastCatalogSyncError = e.toString();
      return -1;
    }
  }

  /// Why the last catalog push returned -1, null after a success. The push
  /// methods report a bare -1; the one caller that needs the cause (a token
  /// the hub no longer knows) reads it here.
  String? lastCatalogSyncError;

  /// Same push as [hubDirectorySyncCatalog], as a ciphertext under this
  /// library's catalog key (ADR-072). The caller decides when every reader
  /// can open it. Returns the number of entries pushed, or -1 on error.
  ///
  /// [encryptCovers] sends the cover photos encrypted too (ADR-077), which
  /// the caller decides on its readers and paired peers (D5).
  Future<int> hubDirectorySyncCatalogEncrypted({
    required bool encryptCovers,
  }) async {
    try {
      final count = await frb.hubDirectorySyncCatalogEncrypted(
        encryptCovers: encryptCovers,
      );
      lastCatalogSyncError = null;
      return count;
    } catch (e) {
      debugPrint('FFI hubDirectorySyncCatalogEncrypted error: $e');
      lastCatalogSyncError = e.toString();
      return -1;
    }
  }

  /// List libraries in the public directory (paginated). ADR-035 Phase 2:
  /// optional [country] / [cityId] filters narrow the result set; either
  /// can be combined with [search] for "voltaire in Paris" style queries.
  Future<List<frb.FrbHubProfile>> hubDirectoryList({
    required int limit,
    required int offset,
    String? search,
    String? country,
    int? cityId,
  }) async {
    try {
      return await frb.hubDirectoryList(
        limit: limit,
        offset: offset,
        search: search,
        country: country,
        cityId: cityId,
      );
    } catch (e) {
      debugPrint('FFI hubDirectoryList error: $e');
      return [];
    }
  }

  /// True for locally fabricated placeholder node ids (`peer_<row id>`),
  /// produced by screens when a local peers row has no `library_uuid` yet.
  /// They can never exist hub-side, so any hub lookup with one is a
  /// guaranteed 404 that only pollutes the hub's event log.
  static bool isPlaceholderNodeId(String nodeId) => nodeId.startsWith('peer_');

  /// Get a single library profile by nodeId.
  ///
  /// Placeholder node ids (see [isPlaceholderNodeId]) are short-circuited
  /// here, the single choke point for all callers, so none of them can leak
  /// a guaranteed-404 lookup to the hub.
  Future<frb.FrbHubProfile?> hubDirectoryGetProfile(String nodeId) async {
    if (isPlaceholderNodeId(nodeId)) {
      debugPrint('FFI hubDirectoryGetProfile skipped: placeholder nodeId');
      return null;
    }
    try {
      return await frb.hubDirectoryGetProfile(nodeId: nodeId);
    } catch (e) {
      debugPrint('FFI hubDirectoryGetProfile error: $e');
      return null;
    }
  }

  /// Return the last `lines` lines of the Rust tracing log.
  /// Empty in release builds (tracing is disabled) or before `initBackend`.
  /// Used to dump backend logs to `flutter run` stdout when Xcode Console
  /// is not accessible (iOS FFI stderr is invisible to the host process).
  String getRustLogTail({int lines = 200}) {
    try {
      return frb.getRustLogTail(lines: lines);
    } catch (e) {
      debugPrint('FFI getRustLogTail error: $e');
      return '';
    }
  }

  /// Get the enriched catalog (ISBN + title + author) of a followed library.
  ///
  /// Placeholder node ids (see [isPlaceholderNodeId]) are short-circuited
  /// here, mirroring [hubDirectoryGetProfile]: some callers guard inline,
  /// but this choke point covers them all.
  Future<List<frb.FrbCatalogEntry>> hubDirectoryGetCatalog(
    String nodeId,
  ) async {
    if (isPlaceholderNodeId(nodeId)) {
      debugPrint('FFI hubDirectoryGetCatalog skipped: placeholder nodeId');
      return [];
    }
    try {
      final entries = await frb.hubDirectoryGetCatalog(nodeId: nodeId);
      return entries;
    } catch (e) {
      debugPrint('FFI hubDirectoryGetCatalog error: $e');
      return [];
    }
  }

  /// Same as [hubDirectoryGetCatalog] but keeps the failure reason, so the
  /// caller can distinguish an empty catalog from a denied (follow_required)
  /// or expired (catalog_unavailable) one. Returns null on FFI failure.
  Future<frb.FrbHubCatalogResult?> hubDirectoryGetCatalogDetailed(
    String nodeId,
  ) async {
    if (isPlaceholderNodeId(nodeId)) {
      debugPrint('FFI hubDirectoryGetCatalogDetailed skipped: placeholder');
      return null;
    }
    try {
      return await frb.hubDirectoryGetCatalogDetailed(nodeId: nodeId);
    } catch (e) {
      debugPrint('FFI hubDirectoryGetCatalogDetailed error: $e');
      return null;
    }
  }

  /// Follow (or request to follow) a library.
  /// Throws on error so the caller can display the message.
  Future<frb.FrbHubFollow?> hubDirectoryFollow(String nodeId) async {
    try {
      return await frb.hubDirectoryFollow(nodeId: nodeId);
    } catch (e) {
      debugPrint('FFI hubDirectoryFollow error: $e');
      rethrow;
    }
  }

  /// Unfollow a library.
  Future<bool> hubDirectoryUnfollow(String nodeId) async {
    try {
      await frb.hubDirectoryUnfollow(nodeId: nodeId);
      return true;
    } catch (e) {
      debugPrint('FFI hubDirectoryUnfollow error: $e');
      return false;
    }
  }

  /// List incoming follow requests that are pending approval.
  Future<List<frb.FrbHubFollow>> hubDirectoryPendingRequests() async {
    try {
      return await frb.hubDirectoryPendingRequests();
    } catch (e) {
      debugPrint('FFI hubDirectoryPendingRequests error: $e');
      return [];
    }
  }

  /// Resolve a follow request: resolution is "approve", "reject", or "block".
  /// When approving, [encryptedContact] is an optional sealed blob, and
  /// [followerNodeId] with [followerX25519PublicKey] let the Rust side put
  /// the follower on the catalog readers list (ADR-072). [ownerGesture] is
  /// false for the paired-peer auto-approval (ADR-053), which Rust refuses
  /// for a library whose pairing the owner ended.
  Future<frb.FrbHubFollow?> hubDirectoryResolveFollow(
    int followId,
    String resolution, {
    String? encryptedContact,
    String? followerX25519PublicKey,
    String? followerNodeId,
    required bool ownerGesture,
  }) async {
    try {
      return await frb.hubDirectoryResolveFollow(
        followId: followId,
        resolution: resolution,
        encryptedContact: encryptedContact,
        followerX25519PublicKey: followerX25519PublicKey,
        followerNodeId: followerNodeId,
        ownerGesture: ownerGesture,
      );
    } catch (e) {
      debugPrint('FFI hubDirectoryResolveFollow error: $e');
      return null;
    }
  }

  /// List libraries this library follows.
  Future<List<frb.FrbHubFollow>> hubDirectoryListFollowing() async {
    try {
      return await frb.hubDirectoryListFollowing();
    } catch (e) {
      debugPrint('FFI hubDirectoryListFollowing error: $e');
      return [];
    }
  }

  /// List libraries that follow this library.
  ///
  /// Throws when the hub cannot be read: an owner deciding how to push its
  /// catalog must tell "no follower" from "followers unknown" (ADR-072 D8).
  Future<List<frb.FrbHubFollow>> hubDirectoryListFollowers() async {
    try {
      return await frb.hubDirectoryListFollowers();
    } catch (e) {
      debugPrint('FFI hubDirectoryListFollowers error: $e');
      rethrow;
    }
  }

  // ============ Hub Borrow Requests (ADR-018) ============

  /// Create a hub-mediated borrow request for a book from a followed library.
  Future<frb.FrbHubBorrowRequest> hubDirectoryCreateBorrowRequest(
    String lenderNodeId,
    String isbn,
    String bookTitle,
  ) async {
    return await frb.hubDirectoryCreateBorrowRequest(
      lenderNodeId: lenderNodeId,
      isbn: isbn,
      bookTitle: bookTitle,
    );
  }

  /// Fetch incoming borrow requests (pending) for the local library as lender.
  Future<List<frb.FrbHubBorrowRequest>>
  hubDirectoryIncomingBorrowRequests() async {
    try {
      return await frb.hubDirectoryIncomingBorrowRequests();
    } catch (e) {
      debugPrint('FFI hubDirectoryIncomingBorrowRequests error: $e');
      return [];
    }
  }

  /// Fetch outgoing borrow requests sent by the local library as requester.
  Future<List<frb.FrbHubBorrowRequest>>
  hubDirectoryOutgoingBorrowRequests() async {
    try {
      return await frb.hubDirectoryOutgoingBorrowRequests();
    } catch (e) {
      debugPrint('FFI hubDirectoryOutgoingBorrowRequests error: $e');
      return [];
    }
  }

  /// Same read, letting the error through: the caller keeps the list it
  /// has instead of taking a failed read for an empty list.
  Future<List<frb.FrbHubBorrowRequest>>
  hubDirectoryOutgoingBorrowRequestsStrict() =>
      frb.hubDirectoryOutgoingBorrowRequests();

  /// Resolve a borrow request: resolution is "accept" or "reject".
  ///
  /// Accepting a sealed request lends a copy to a contact named after the
  /// requester (ADR-078 D3). The two labels are the translated texts the
  /// core may put in that name: the name of a library that has none, and
  /// the suffix that tells it from a connected library of the same name.
  Future<frb.FrbHubBorrowRequest> hubDirectoryResolveBorrowRequest(
    int requestId,
    String resolution, {
    String? unnamedLibraryLabel,
    String? directorySuffixLabel,
  }) async {
    return await frb.hubDirectoryResolveBorrowRequest(
      requestId: requestId,
      resolution: resolution,
      unnamedLibraryLabel: unnamedLibraryLabel,
      directorySuffixLabel: directorySuffixLabel,
    );
  }

  /// Cancel a borrow request (requester only).
  Future<void> hubDirectoryCancelBorrowRequest(int requestId) async {
    await frb.hubDirectoryCancelBorrowRequest(requestId: requestId);
  }

  // ============ E2EE Sealed Blob ============

  /// Encrypt plaintext for a recipient identified by their X25519 public key (hex).
  Future<String> sealBlob(String recipientX25519Hex, String plaintext) async {
    return await frb.sealBlob(
      recipientX25519Hex: recipientX25519Hex,
      plaintext: plaintext,
    );
  }

  /// Decrypt a sealed blob using the local node identity's X25519 secret key.
  Future<String> openBlob(String sealedBase64) async {
    return await frb.openBlob(sealedBase64: sealedBase64);
  }

  /// Batch-update encrypted contact blobs for active followers.
  Future<int> hubDirectorySyncContacts(
    List<int> followIds,
    List<String> encryptedContacts,
  ) async {
    return await frb.hubDirectorySyncContacts(
      followIds: Int64List.fromList(followIds),
      encryptedContacts: encryptedContacts,
    );
  }

  /// Returns the local X25519 public key as hex string, or null if no identity.
  Future<String?> getLocalX25519PublicKey() async {
    try {
      return await frb.getLocalX25519PublicKey();
    } catch (e) {
      debugPrint('FFI getLocalX25519PublicKey error: $e');
      return null;
    }
  }

  // ============ HTTP Server ============

  /// Start the HTTP server on the specified port
  /// This is required for P2P functionality in standalone mode
  Future<int?> startServer(int port) async {
    // Zombie cleanup disabled - it was killing the app during hot restart
    // The /api/admin/shutdown endpoint is still available for manual use
    // if (kDebugMode && port == 8000) { ... }

    try {
      final actualPort = await frb.startServer(port: port);
      debugPrint('🚀 FfiService: HTTP Server started on port $actualPort');
      return actualPort;
    } catch (e) {
      debugPrint('❌ FfiService: Failed to start server: $e');
      return null;
    }
  }

  // ============ View Stats ============

  /// Get library view statistics (peer and follower views).
  /// Returns parsed JSON map with total_peer, total_follower, total, daily.
  Future<Map<String, dynamic>> getLibraryViewStats() async {
    try {
      final json = await frb.getLibraryViewStats();
      return jsonDecode(json) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('FFI getLibraryViewStats error: $e');
      return {'total_peer': 0, 'total_follower': 0, 'total': 0, 'daily': []};
    }
  }

  // ============ Activity Feed (Notifications) ============

  Future<List<frb.FrbNotification>> notificationsList({
    String? category,
    int offset = 0,
    int limit = 50,
  }) async {
    try {
      return await frb.notificationsList(
        category: category,
        offset: BigInt.from(offset),
        limit: BigInt.from(limit),
      );
    } catch (e) {
      debugPrint('FFI notificationsList error: $e');
      return [];
    }
  }

  Future<int> notificationsUnreadCount({String? category}) async {
    try {
      return await frb.notificationsUnreadCount(category: category);
    } catch (e) {
      debugPrint('FFI notificationsUnreadCount error: $e');
      return 0;
    }
  }

  Future<bool> notificationsMarkRead(int id) async {
    try {
      return await frb.notificationsMarkRead(id: id);
    } catch (e) {
      debugPrint('FFI notificationsMarkRead error: $e');
      return false;
    }
  }

  Future<int> notificationsMarkAllRead() async {
    try {
      return await frb.notificationsMarkAllRead();
    } catch (e) {
      debugPrint('FFI notificationsMarkAllRead error: $e');
      return 0;
    }
  }

  Future<bool> notificationsDismiss(int id) async {
    try {
      return await frb.notificationsDismiss(id: id);
    } catch (e) {
      debugPrint('FFI notificationsDismiss error: $e');
      return false;
    }
  }

  Future<int> notificationsDismissAll() async {
    try {
      return await frb.notificationsDismissAll();
    } catch (e) {
      debugPrint('FFI notificationsDismissAll error: $e');
      return 0;
    }
  }

  Future<int> notificationsPrune() async {
    try {
      return await frb.notificationsPrune();
    } catch (e) {
      debugPrint('FFI notificationsPrune error: $e');
      return 0;
    }
  }

  // ── Wishlist providers ──────────────────────────────────────────────

  /// Providers (paired peers / followed libraries) for the current
  /// wishlist. [isbn] narrows to one wish (book details screen).
  Future<List<frb.FrbWishlistProvider>> getWishlistProviders({
    String? isbn,
  }) async {
    try {
      return await frb.getWishlistProviders(isbn: isbn);
    } catch (e) {
      debugPrint('FFI getWishlistProviders error: $e');
      return [];
    }
  }

  /// Inverse direction: peers / followed libraries that WANT the given
  /// owned book of mine ("wanted by" card on the book details page).
  Future<List<frb.FrbWishlistSeeker>> getWishlistSeekers(String isbn) async {
    try {
      return await frb.getWishlistSeekers(isbn: isbn);
    } catch (e) {
      debugPrint('FFI getWishlistSeekers error: $e');
      return [];
    }
  }

  /// Providers for arbitrary ISBNs (curated list preview, before import).
  Future<List<frb.FrbWishlistProvider>> getIsbnProviders(
    List<String> isbns,
  ) async {
    try {
      return await frb.getIsbnProviders(isbns: isbns);
    } catch (e) {
      debugPrint('FFI getIsbnProviders error: $e');
      return [];
    }
  }

  /// What my own library holds for these ISBNs, for the ones it holds at all.
  ///
  /// Reading someone else's shelves, the question is whether I already have the
  /// book and whether I have already read it. Pass the ISBNs of the page on
  /// display, never a whole catalogue: the backend answers in one query.
  Future<List<frb.FrbLibraryIsbnStatus>> getLibraryIsbnStatus(
    List<String> isbns,
  ) async {
    try {
      return await frb.getLibraryIsbnStatus(isbns: isbns);
    } catch (e) {
      debugPrint('FFI getLibraryIsbnStatus error: $e');
      return [];
    }
  }

  /// Record that the reader has read this book, whoever owns it.
  ///
  /// Returns null on failure rather than throwing, like its neighbours, so the
  /// caller can show one message; the record tells it whether the book was
  /// created, already there, or already read.
  Future<frb.FrbReadRecord?> recordReadBook(frb.FrbBook book) async {
    try {
      return await frb.recordReadBook(book: book);
    } catch (e) {
      debugPrint('FFI recordReadBook error: $e');
      return null;
    }
  }

  /// Collapse the per-book wishlist_match notifications from a list import
  /// into one aggregated notification. Returns the matched ISBN count.
  Future<int> aggregateWishlistImportNotification({
    required String batchRef,
    required String listTitle,
    required List<String> isbns,
  }) async {
    try {
      return await frb.aggregateWishlistImportNotification(
        batchRef: batchRef,
        listTitle: listTitle,
        isbns: isbns,
      );
    } catch (e) {
      debugPrint('FFI aggregateWishlistImportNotification error: $e');
      return 0;
    }
  }

  // ── Reading recommendations (ADR-059) ───────────────────────────────

  Recommendation _frbRecommendationToModel(frb.FrbRecommendation r) {
    return Recommendation(
      book: _frbBookToBook(r.book),
      score: r.score,
      reasons: r.reasons
          .map((f) => RecommendationReason(type: f.reasonType, value: f.value))
          .toList(),
    );
  }

  /// "You might also like": local-library books similar to [bookId].
  Future<List<Recommendation>> getBookRecommendations(
    String bookId, {
    int? limit,
  }) async {
    try {
      final recs = await frb.getBookRecommendations(
        bookId: bookId,
        limit: limit,
      );
      return recs.map(_frbRecommendationToModel).toList();
    } catch (e) {
      debugPrint('FFI getBookRecommendations error: $e');
      return [];
    }
  }

  /// "Suggestions for you": unread books scored against the taste profile.
  /// Null on failure so callers can tell "engine unavailable" from "no
  /// suggestions".
  Future<PersonalRecommendations?> getPersonalRecommendations({
    int? limit,
  }) async {
    try {
      final resp = await frb.getPersonalRecommendations(limit: limit);
      return PersonalRecommendations(
        recommendations: resp.recommendations
            .map(_frbRecommendationToModel)
            .toList(),
        topSubjects: resp.topSubjects,
        favoriteAuthors: resp.favoriteAuthors,
        scoredBooksCount: resp.scoredBooksCount,
      );
    } catch (e) {
      debugPrint('FFI getPersonalRecommendations error: $e');
      return null;
    }
  }

  // ── External discovery lookup inputs (ADR-060) ──────────────────────

  /// What the discovery service may ask the hub resolver, plus the
  /// library identity index that filters the answers. Null on failure so
  /// callers can tell "engine unavailable" from "nothing to look up".
  Future<DiscoveryLookupInputs?> getDiscoveryLookupInputs() async {
    try {
      final inputs = await frb.getDiscoveryLookupInputs();
      return DiscoveryLookupInputs(
        series: inputs.series
            .map(
              (s) => DiscoverySeriesLookup(
                collectionId: s.collectionId,
                name: s.name,
                anchorIsbns: s.anchorIsbns,
                memberIsbns: s.memberIsbns.toSet(),
                memberTitleAuthorKeys: s.memberTitleAuthorKeys.toSet(),
              ),
            )
            .toList(),
        authors: inputs.authors
            .map(
              (a) => DiscoveryAuthorLookup(
                name: a.name,
                anchorIsbns: a.anchorIsbns,
              ),
            )
            .toList(),
        libraryIsbns: inputs.libraryIsbns.toSet(),
        libraryTitleAuthorKeys: inputs.libraryTitleAuthorKeys.toSet(),
        likedIsbns: inputs.likedIsbns.toSet(),
        likedTitleAuthorKeys: inputs.likedTitleAuthorKeys.toSet(),
      );
    } catch (e) {
      debugPrint('FFI getDiscoveryLookupInputs error: $e');
      return null;
    }
  }

  // ── Book Notes ──────────────────────────────────────────────────────

  Future<List<frb.FrbBookNote>> getBookNotes(String bookId) async {
    try {
      return await frb.getBookNotes(bookId: bookId);
    } catch (e) {
      debugPrint('FFI getBookNotes error: $e');
      return [];
    }
  }

  Future<frb.FrbBookNote> createBookNote({
    required String bookId,
    required String content,
    int? page,
  }) async {
    try {
      return await frb.createBookNote(
        bookId: bookId,
        content: content,
        page: page,
      );
    } catch (e) {
      debugPrint('FFI createBookNote error: $e');
      rethrow;
    }
  }

  Future<frb.FrbBookNote> updateBookNote({
    required int id,
    required String content,
    int? page,
  }) async {
    try {
      return await frb.updateBookNote(id: id, content: content, page: page);
    } catch (e) {
      debugPrint('FFI updateBookNote error: $e');
      rethrow;
    }
  }

  Future<void> deleteBookNote(int id) async {
    try {
      await frb.deleteBookNote(id: id);
    } catch (e) {
      debugPrint('FFI deleteBookNote error: $e');
      rethrow;
    }
  }

  // ============ Loan Settings ============

  /// Get the current loan settings (global duration + per-book toggle)
  Future<frb.FrbLoanSettings> getLoanSettings() async {
    try {
      return await frb.getLoanSettings();
    } catch (e) {
      debugPrint('FFI getLoanSettings error: $e');
      rethrow;
    }
  }

  /// Update the global loan settings
  Future<frb.FrbLoanSettings> updateLoanSettings({
    required int defaultLoanDurationDays,
    required bool perBookDurationEnabled,
    required int reminderDaysBeforeDue,
  }) async {
    try {
      return await frb.updateLoanSettings(
        defaultLoanDurationDays: defaultLoanDurationDays,
        perBookDurationEnabled: perBookDurationEnabled,
        reminderDaysBeforeDue: reminderDaysBeforeDue,
      );
    } catch (e) {
      debugPrint('FFI updateLoanSettings error: $e');
      rethrow;
    }
  }

  /// Check active loans for upcoming due dates and emit reminder notifications.
  /// Returns the count of new notifications created.
  Future<int> checkLoanReminders({required String language}) async {
    try {
      return await frb.checkLoanReminders(language: language);
    } catch (e) {
      debugPrint('FFI checkLoanReminders error: $e');
      return 0;
    }
  }

  /// Get the effective loan duration for a specific book (in days)
  Future<int> getEffectiveLoanDuration(String bookId) async {
    try {
      return await frb.getEffectiveLoanDuration(bookId: bookId);
    } catch (e) {
      debugPrint('FFI getEffectiveLoanDuration error: $e');
      rethrow;
    }
  }

  /// Get the per-book loan duration override (null = uses global default)
  Future<int?> getBookLoanDuration(String bookId) async {
    try {
      return await frb.getBookLoanDuration(bookId: bookId);
    } catch (e) {
      debugPrint('FFI getBookLoanDuration error: $e');
      rethrow;
    }
  }

  /// Set the per-book loan duration override (null = clear, use global default)
  Future<void> setBookLoanDuration(String bookId, int? days) async {
    try {
      await frb.setBookLoanDuration(bookId: bookId, days: days);
    } catch (e) {
      debugPrint('FFI setBookLoanDuration error: $e');
      rethrow;
    }
  }

  // ── Favorites (ADR-064) ─────────────────────────────────────────────

  /// Toggle a book's favorite state. Returns the NEW state (true = now a
  /// favorite). The favorites collection is created lazily Rust-side.
  Future<bool> toggleFavoriteBook(String bookId) async {
    try {
      return await frb.toggleFavoriteBook(bookId: bookId);
    } catch (e) {
      debugPrint('FFI toggleFavoriteBook error: $e');
      rethrow;
    }
  }

  /// All favorite book ids in one pass. Cached by FavoritesProvider; cards
  /// must never call this per item.
  Future<List<String>> getFavoriteBookIds() async {
    try {
      return await frb.getFavoriteBookIds();
    } catch (e) {
      debugPrint('FFI getFavoriteBookIds error: $e');
      return const [];
    }
  }

  /// Seed the empty favorites collection at Reader-preset selection. The
  /// eligibility gate lives Rust-side; returns whether it was created.
  Future<bool> seedFavoritesCollection() async {
    try {
      return await frb.seedFavoritesCollection();
    } catch (e) {
      debugPrint('FFI seedFavoritesCollection error: $e');
      return false;
    }
  }

  /// The manual collection to propose for one-shot favorites adoption, or
  /// null. The remembered refusal is device-local (SharedPreferences).
  Future<Collection?> getFavoritesAdoptionCandidate() async {
    try {
      final fc = await frb.getFavoritesAdoptionCandidate();
      return fc == null ? null : _frbCollectionToCollection(fc);
    } catch (e) {
      debugPrint('FFI getFavoritesAdoptionCandidate error: $e');
      return null;
    }
  }

  /// Adopt a manual collection as THE favorites collection (source flip,
  /// name and members kept).
  Future<void> adoptFavoritesCollection(String collectionId) async {
    try {
      await frb.adoptFavoritesCollection(collectionId: collectionId);
    } catch (e) {
      debugPrint('FFI adoptFavoritesCollection error: $e');
      rethrow;
    }
  }

  // ── Duplicate merge (ADR-070) ───────────────────────────────────────

  /// Preview the duplicate books in this library. Writes nothing.
  Future<frb.FrbDuplicateScan> scanDuplicateBooks() async {
    try {
      return await frb.scanDuplicateBooks();
    } catch (e) {
      debugPrint('FFI scanDuplicateBooks error: $e');
      rethrow;
    }
  }

  /// Merge every ISBN-correlated group. Destructive, and the deletions
  /// replicate to the account's other devices: only call behind a preview
  /// and an explicit confirmation.
  Future<frb.FrbMergeReport> mergeDuplicateBooks() async {
    try {
      return await frb.mergeDuplicateBooks();
    } catch (e) {
      debugPrint('FFI mergeDuplicateBooks error: $e');
      rethrow;
    }
  }

  /// Merge one proposed (title/author/year) group, identified by its key.
  Future<frb.FrbMergeReport> mergeDuplicateGroup(String key) async {
    try {
      return await frb.mergeDuplicateGroup(key: key);
    } catch (e) {
      debugPrint('FFI mergeDuplicateGroup error: $e');
      rethrow;
    }
  }

  /// How many surplus book rows a repair would remove, and nothing else.
  /// Far cheaper than [scanDuplicateBooks]: no schema walk, no per-row payload.
  /// Use it to decide whether to OFFER the repair; use the scan to show it.
  Future<int> countDuplicateSurplus() async {
    try {
      return await frb.countDuplicateSurplus();
    } catch (e) {
      debugPrint('FFI countDuplicateSurplus error: $e');
      rethrow;
    }
  }

  // ── Household readers ──────────────────────────────────────────────
  // One shared library, one reading state per person. A device with no
  // current reader keeps the shared state, exactly as before.

  Future<List<frb.FrbReader>> listHouseholdReaders() async {
    try {
      return await frb.listHouseholdReaders();
    } catch (e) {
      debugPrint('FFI listHouseholdReaders error: $e');
      rethrow;
    }
  }

  Future<frb.FrbReader?> getCurrentHouseholdReader() async {
    try {
      return await frb.getCurrentHouseholdReader();
    } catch (e) {
      debugPrint('FFI getCurrentHouseholdReader error: $e');
      rethrow;
    }
  }

  /// Adds a reader and makes them the reader of this device.
  Future<frb.FrbReader> createHouseholdReader(String name) async {
    try {
      return await frb.createHouseholdReader(name: name);
    } catch (e) {
      debugPrint('FFI createHouseholdReader error: $e');
      rethrow;
    }
  }

  Future<void> setCurrentHouseholdReader(String readerId) async {
    try {
      await frb.setCurrentHouseholdReader(readerId: readerId);
    } catch (e) {
      debugPrint('FFI setCurrentHouseholdReader error: $e');
      rethrow;
    }
  }

  /// Puts this device back on the shared reading state. Readers and their
  /// readings are kept.
  Future<void> clearCurrentHouseholdReader() async {
    try {
      await frb.clearCurrentHouseholdReader();
    } catch (e) {
      debugPrint('FFI clearCurrentHouseholdReader error: $e');
      rethrow;
    }
  }

  /// Removes a reader and every reading of theirs, on every device of the
  /// account.
  Future<void> deleteHouseholdReader(String readerId) async {
    try {
      await frb.deleteHouseholdReader(readerId: readerId);
    } catch (e) {
      debugPrint('FFI deleteHouseholdReader error: $e');
      rethrow;
    }
  }

  Future<void> renameHouseholdReader(String readerId, String name) async {
    try {
      await frb.renameHouseholdReader(readerId: readerId, name: name);
    } catch (e) {
      debugPrint('FFI renameHouseholdReader error: $e');
      rethrow;
    }
  }

  /// Takes a book off the shared wishlist without touching anyone's reading.
  Future<Book> removeBookFromWishlist(String bookId) async {
    try {
      final fb = await frb.removeBookFromWishlist(bookId: bookId);
      return _frbBookToBook(fb);
    } catch (e) {
      debugPrint('FFI removeBookFromWishlist error: $e');
      rethrow;
    }
  }

  /// Merges a catalogue export's readings into the shared library for the
  /// reader of this device. Adds and records only, never wipes.
  Future<frb.FrbReadingImportReport> importHouseholdReadings(
    String json,
  ) async {
    try {
      return await frb.importHouseholdReadings(json: json);
    } catch (e) {
      debugPrint('FFI importHouseholdReadings error: $e');
      rethrow;
    }
  }
}
