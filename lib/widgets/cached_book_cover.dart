import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';
import '../services/ffi_service.dart';
import '../utils/cover_url_resolver.dart';
import 'peer_book_cover_cache_manager.dart';

/// Custom Cache Manager for Book Covers.
///
/// Covers can change (user re-uploads a custom cover, a peer edits a book,
/// the hub regenerates thumbnails). The previous 30-day stale window meant
/// changes only propagated after a month. A 7-day window is still long
/// enough to be effectively free on disk and bandwidth while keeping stale
/// covers bounded to a reasonable delay.
class BookCoverCacheManager {
  static const key = 'bookCoversCache';

  /// How long a successfully-fetched cover stays in cache before the next
  /// fetch goes back to the network.
  @visibleForTesting
  static const Duration stalePeriod = Duration(days: 7);

  /// Upper bound on the number of cover files on disk. 2000 x ~29 KB
  /// measured average ≈ 57 MB, well under the 100 MB the peer cover cache
  /// is granted by default. Kept comfortably above the library size: past
  /// the cap, LRU eviction on `touched` thrashes — scrolling the list
  /// evicts its top, scrolling back re-downloads it.
  @visibleForTesting
  static const int maxNrOfCacheObjects = 2000;

  /// Hosts that serve covers at identifier- or content-addressed URLs: the
  /// URL embeds an ISBN, a volume id or a content hash, so the bytes behind a
  /// given URL do not change. For those, `Cache-Control` is a CDN policy, not
  /// a statement about the image: `covers.openlibrary.org` sends
  /// `max-age=3h` with no ETag, which forces a full re-download (no
  /// conditional revalidation is possible without an ETag) several times a
  /// day, from a backend that answers in 6-11s because it unzips each cover
  /// out of an archive on the fly.
  ///
  /// Hosts whose covers CAN change behind a stable URL are deliberately
  /// absent, so they keep honouring their own header and a re-uploaded cover
  /// still propagates: the hub's `/api/directory/<node>/covers/<book>` and
  /// this device's own `/api/books/<id>/cover`.
  @visibleForTesting
  static const Set<String> immutableCoverHosts = {
    'covers.openlibrary.org',
    'inventaire.io',
    'books.google.com',
    'catalogue.bnf.fr',
  };

  /// Validity floor applied to [immutableCoverHosts] responses. Matches what
  /// inventaire.io already sends of its own accord (`max-age` of one year),
  /// which is the reference point for how long such a URL stays valid.
  @visibleForTesting
  static const Duration immutableCoverValidity = Duration(days: 365);

  /// True when [url] points at a host from [immutableCoverHosts].
  @visibleForTesting
  static bool hasImmutableCoverUrl(String url) {
    final host = Uri.tryParse(url)?.host;
    return host != null && immutableCoverHosts.contains(host);
  }

  /// Freshness deadline to store for [url], given the [serverValidTill] the
  /// response headers imply.
  ///
  /// Only ever extends: a host that already promises more than
  /// [immutableCoverValidity] keeps its own longer deadline, and a host
  /// outside [immutableCoverHosts] is returned untouched.
  @visibleForTesting
  static DateTime effectiveValidTill(
    String url,
    DateTime serverValidTill, {
    DateTime? now,
  }) {
    if (!hasImmutableCoverUrl(url)) return serverValidTill;
    final floor = (now ?? DateTime.now()).add(immutableCoverValidity);
    return serverValidTill.isAfter(floor) ? serverValidTill : floor;
  }

  /// Held so [sweepOrphanFiles] can ask the very store the manager uses
  /// which files are still tracked.
  static final JsonCacheInfoRepository _repo = JsonCacheInfoRepository(
    databaseName: key,
  );

  static final CacheManager instance = CacheManager(
    Config(
      key,
      stalePeriod: stalePeriod,
      maxNrOfCacheObjects: maxNrOfCacheObjects,
      repo: _repo,
      fileService: CoverFileService(),
    ),
  );

  /// URLs that failed to fetch during this app session. Prevents evicting
  /// and re-fetching the same dead URL on every rebuild (e.g. when the user
  /// scrolls through a list with many missing covers).
  static final Set<String> _evictedThisSession = {};

  /// Strategy used by [evictOnce] to drop a cached file. Production code
  /// hits disk via `instance.removeFile`; tests swap this out to avoid
  /// touching the SQLite-backed cache store which is unavailable in a pure
  /// `test()` environment (no platform channels).
  @visibleForTesting
  static FutureOr<void> Function(String url) removeFileImpl =
      _defaultRemoveFile;

  static Future<void> _defaultRemoveFile(String url) async {
    try {
      await instance.removeFile(url);
    } catch (_) {
      // removeFile throws if the URL was never cached: safe to ignore.
    }
  }

  /// Drops the cached entry for [url] so the next render re-attempts the
  /// fetch. Idempotent per session: a URL that has already been evicted
  /// will not trigger another removeFile call, avoiding request storms on
  /// persistently dead URLs.
  ///
  /// Intended to be called from `errorListener` on a network image failure.
  /// The underlying I/O is fire-and-forget so the errorListener callback
  /// stays non-blocking during rendering.
  static void evictOnce(String url) {
    if (!_evictedThisSession.add(url)) return;
    final result = removeFileImpl(url);
    if (result is Future) {
      unawaited(result);
    }
  }

  @visibleForTesting
  static bool hasBeenEvictedThisSession(String url) =>
      _evictedThisSession.contains(url);

  @visibleForTesting
  static void resetEvictedForTest() => _evictedThisSession.clear();

  /// How recent a file must be to be spared by [sweepOrphanFiles] even when
  /// it is absent from the index. A download writes its bytes before the
  /// index row is committed, so a file being fetched right now legitimately
  /// looks orphaned.
  @visibleForTesting
  static const Duration orphanGracePeriod = Duration(hours: 1);

  /// Directory resolution, overridable so tests can sweep a temp directory.
  @visibleForTesting
  static Future<Directory> Function() cacheDirectoryImpl =
      _defaultCacheDirectory;

  /// Index lookup, overridable so tests can state which files are tracked
  /// without opening the real metadata store.
  @visibleForTesting
  static Future<Set<String>> Function() trackedFileNamesImpl =
      _defaultTrackedFileNames;

  /// Mirrors the layout [IOFileSystem] derives from the cache key: the key
  /// is a subdirectory of the platform cache directory.
  static Future<Directory> _defaultCacheDirectory() async {
    final temp = await getTemporaryDirectory();
    return Directory(p.join(temp.path, key));
  }

  static Future<Set<String>> _defaultTrackedFileNames() async {
    await _repo.open();
    final objects = await _repo.getAllObjects();
    return objects.map((o) => p.basename(o.relativePath)).toSet();
  }

  /// Deletes cover files that the metadata index no longer references, and
  /// returns the number of bytes reclaimed.
  ///
  /// Needed because flutter_cache_manager leaks the bytes of every cover it
  /// evicts: reads resolve a file through `fileSystem.createFile(relativePath)`,
  /// which joins the cache directory, but the delete in `CacheStore` builds
  /// `io.File(cacheObject.relativePath)` from the bare filename, which
  /// resolves against the process working directory instead. The file is
  /// never found, so the index row is dropped while the bytes stay on disk
  /// forever. Every stale-period cleanup and every capacity eviction leaks
  /// its whole batch, so the directory grows without bound.
  ///
  /// Best-effort by construction: a directory that cannot be listed, or a
  /// file that vanishes mid-sweep, leaves the rest of the sweep running and
  /// never propagates an error to the caller.
  static Future<int> sweepOrphanFiles() async {
    try {
      final dir = await cacheDirectoryImpl();
      if (!await dir.exists()) return 0;

      final tracked = await trackedFileNamesImpl();
      // An empty index cannot be told apart from an index that failed to
      // load, and sweeping against it would wipe an entirely healthy cache.
      // Refuse: the next launch sweeps with a populated index.
      if (tracked.isEmpty) return 0;

      final cutoff = DateTime.now().subtract(orphanGracePeriod);
      var reclaimed = 0;
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is! File) continue;
        if (tracked.contains(p.basename(entity.path))) continue;
        try {
          final stat = await entity.stat();
          if (stat.modified.isAfter(cutoff)) continue;
          final size = stat.size;
          await entity.delete();
          reclaimed += size;
        } catch (_) {
          // Raced with a download or a platform eviction; the next sweep
          // picks it up.
        }
      }
      return reclaimed;
    } catch (_) {
      // Cache maintenance must never break startup.
      return 0;
    }
  }

  @visibleForTesting
  static void resetSweepHooksForTest() {
    cacheDirectoryImpl = _defaultCacheDirectory;
    trackedFileNamesImpl = _defaultTrackedFileNames;
  }
}

/// Applies [BookCoverCacheManager.effectiveValidTill] to every response, so
/// a third-party CDN's short `max-age` cannot force covers whose bytes never
/// change to be re-downloaded over and over.
///
/// The floor must also cover 304 revalidations: the cache manager's
/// `_setDataFromHeaders` takes `response.validTill` for a Not Modified
/// response too, so filtering on status 200 here would silently drop the
/// floor exactly when the server confirmed the bytes are unchanged.
///
/// Public and client-injectable only so tests can drive it with a mock
/// `http.Client`; production constructs it without arguments.
@visibleForTesting
class CoverFileService extends HttpFileService {
  CoverFileService({super.httpClient});

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    final response = await super.get(url, headers: headers);
    if (!BookCoverCacheManager.hasImmutableCoverUrl(url)) return response;
    return _FlooredValidityResponse(response, url);
  }
}

/// Decorates a [FileServiceResponse] to widen only its [validTill].
class _FlooredValidityResponse implements FileServiceResponse {
  _FlooredValidityResponse(this._inner, this._url);

  final FileServiceResponse _inner;
  final String _url;

  @override
  DateTime get validTill =>
      BookCoverCacheManager.effectiveValidTill(_url, _inner.validTill);

  @override
  Stream<List<int>> get content => _inner.content;

  @override
  int? get contentLength => _inner.contentLength;

  @override
  int get statusCode => _inner.statusCode;

  @override
  String? get eTag => _inner.eTag;

  @override
  String get fileExtension => _inner.fileExtension;
}

/// A widget that displays a book cover with automatic caching.
///
/// Uses cached_network_image for:
/// - Memory caching (fast re-display)
/// - Disk caching (persistent across sessions)
/// - Placeholder during loading
/// - Error handling with fallback
class CachedBookCover extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;

  /// What a screen reader announces for this cover, normally title and author.
  ///
  /// Required but nullable, so that leaving a cover silent is a decision the
  /// caller makes rather than one it forgets: a null label routes the cover
  /// through [ExcludeSemantics], which is right when an ancestor already names
  /// it and wrong everywhere else. Twelve call sites relied on the old default
  /// and dropped their covers out of the semantics tree without a trace.
  final String? semanticLabel;

  /// Called when the user taps the fallback/error placeholder.
  /// Use this to trigger a cover reload (e.g. evict cache + setState).
  final VoidCallback? onTapPlaceholder;

  /// Routes the cover through [PeerBookCoverCacheManager] instead of the
  /// default local [BookCoverCacheManager]. Callers set this explicitly --
  /// URL-based detection is too fragile (peers can live behind any hub).
  /// Keeping the two caches isolated guarantees an eviction triggered by a
  /// peer view never drops a locally-owned cover.
  final bool isPeerCover;

  /// Shows [placeholder] while a local file decodes as well, for a caller
  /// that has to know when the image is really there. Off by default: a list
  /// scrolling through local covers should not flash a placeholder.
  final bool placeholderWhileDecoding;

  /// Decodes a cover without a [width] as if it filled a box of this size
  /// instead of the box it is laid out in, so that it can share the decode
  /// of another drawing of the same image: the blurred backdrop of the book
  /// page reuses the decode of the page's header cover.
  final Size? decodeLayoutSize;

  const CachedBookCover({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
    required this.semanticLabel,
    this.onTapPlaceholder,
    this.isPeerCover = false,
    this.placeholderWhileDecoding = false,
    this.decodeLayoutSize,
  });

  /// Widest a cover that fills its parent (no [width]) is decoded at, in
  /// logical pixels, when sized by its width: the fixed width every such
  /// remote cover was decoded at before the laid-out size was measured.
  /// Measuring may only lower the decode. A local cover was decoded in full,
  /// but the engine stores local covers at most 300 px wide, under this cap
  /// at any pixel ratio.
  static const int maxFillDecodeWidth = 300;

  /// Tallest a cover that fills its parent is decoded at, in logical pixels,
  /// when sized by its height: the height of a cover [maxFillDecodeWidth]
  /// wide at the library tile's proportions (0.65).
  static const int maxFillDecodeHeight = 460;

  /// Step, in physical pixels, that a measured decode size is rounded up to,
  /// and the smallest decode asked for. Without the step, a desktop window
  /// being resized would decode every visible cover again at each pixel,
  /// and fill the image cache with near-identical copies. Without the floor,
  /// a box squeezed to nothing (a size animation) would ask for a 0 px
  /// decode, which fails and drops a valid file from the disk cache.
  static const int fillDecodeStep = 64;

  /// Width-to-height proportion of a box above which a cover that crops to
  /// fill it is decoded by the box's width rather than its height. Of 521
  /// covers measured, 41 are wider than 0.70 and only 6 wider than tall: in
  /// a box wider than this, a width-based decode leaves few covers short.
  static const double coverDecodeByWidthAbove = 0.70;

  /// Size, in physical pixels, to decode a cover at that fills a box
  /// [layout] logical pixels large (infinite where the parent leaves it
  /// unbounded), as `(width, height)` with exactly one of them set.
  ///
  /// A cover that crops to fill the box ([BoxFit.cover]) is sized by the
  /// box's height: one wider than the box is then scaled by its height, and
  /// a width-based decode blurs it (6 covers of 521 measured are wider than
  /// tall, 41 wider than 0.70 for a 0.65 tile). Its decoded width then
  /// follows the image's own proportions. One narrower than the box is
  /// slightly under-decoded instead, by 11 % at the 10th percentile (0.58),
  /// mostly absorbed by the round-up.
  ///
  /// A box wider than [coverDecodeByWidthAbove] times its height (a square
  /// puzzle board, a landscape frame) crops nearly every cover by its width
  /// instead, and is sized by its width: decoded at a square box's height, a
  /// 2:3 cover would come out two thirds as wide as the box.
  static (int?, int?) fillDecodeSize(
    Size layout,
    double devicePixelRatio,
    BoxFit fit,
  ) {
    final croppedByWidth =
        layout.width.isFinite &&
        layout.width > layout.height * coverDecodeByWidthAbove;
    if (fit == BoxFit.cover && layout.height.isFinite && !croppedByWidth) {
      return (
        null,
        _steppedDecode(layout.height, devicePixelRatio, maxFillDecodeHeight),
      );
    }
    return (
      _steppedDecode(layout.width, devicePixelRatio, maxFillDecodeWidth),
      null,
    );
  }

  /// [logical] in physical pixels, rounded up to [fillDecodeStep], at least
  /// one step and at most [capLogical]; the cap when [logical] is infinite.
  static int _steppedDecode(double logical, double dpr, int capLogical) {
    final cap = (capLogical * dpr).round();
    if (!logical.isFinite) return cap;
    final physical = (logical * dpr).ceil();
    final stepped =
        (physical + fillDecodeStep - 1) ~/ fillDecodeStep * fillDecodeStep;
    return math.min(math.max(stepped, fillDecodeStep), cap);
  }

  /// Starts decoding the cover at [imageUrl] for a cover that fills a box
  /// [layoutSize] large with [fit], under the key that cover looks up once
  /// built, so that it shows at once instead of fading in over its fallback.
  /// Completes when the decode is done or has failed, and never with an
  /// error, even when the image cannot be built: a precache is best effort,
  /// and the cover itself reports a failure when it is built.
  static Future<void> precacheFill(
    BuildContext context,
    String? imageUrl, {
    required Size layoutSize,
    BoxFit fit = BoxFit.cover,
    bool isPeerCover = false,
  }) {
    if (imageUrl == null || imageUrl.isEmpty) return Future.value();
    try {
      final provider = precacheProvider(
        context,
        imageUrl,
        fillDecodeSize(layoutSize, MediaQuery.devicePixelRatioOf(context), fit),
        isPeerCover: isPeerCover,
      );
      return precacheImage(provider, context, onError: (_, _) {});
    } catch (_) {
      return Future.value();
    }
  }

  /// The provider [precacheFill] decodes, equal to the one the cover builds
  /// for [imageUrl] decoded at [decode] (see [fillDecodeSize]).
  @visibleForTesting
  static ImageProvider precacheProvider(
    BuildContext context,
    String imageUrl,
    (int?, int?) decode, {
    bool isPeerCover = false,
  }) {
    if (_isLocalPath(imageUrl)) return _localProvider(imageUrl, decode);
    final source = _networkSource(context, imageUrl);
    _networkDecodeSizes.add(decode);
    // The provider CachedNetworkImage builds for a memCacheWidth or
    // memCacheHeight. A cover built while this decode is in flight joins it,
    // so only this listener hears a failure.
    return ResizeImage.resizeIfNeeded(
      decode.$1,
      decode.$2,
      CachedNetworkImageProvider(
        source.url,
        cacheKey: source.cacheKey,
        cacheManager: _cacheManagerFor(isPeerCover),
        errorListener: (_) => _onNetworkError(source.entryKey, isPeerCover),
      ),
    );
  }

  /// Drops the stale cache entry filed under [entryKey] so a retry (user
  /// pulls to refresh, navigates away and back, etc.) actually hits the
  /// network. Bounded to once per key per session to avoid hammering dead
  /// URLs. Routed to the matching session set so a broken peer URL never
  /// shadows a local retry (and vice versa).
  ///
  /// The image cache reports an error only when it has nothing to show, or
  /// on a 404 (flutter_cache_manager, `_pushFileToStream`): a cached cover
  /// whose refresh fails otherwise stays, which is what keeps a peer's cover
  /// on screen while the hub or its key cannot be reached (ADR-077).
  static void _onNetworkError(String entryKey, bool isPeerCover) {
    if (isPeerCover) {
      PeerBookCoverCacheManager.evictOnce(entryKey);
    } else {
      BookCoverCacheManager.evictOnce(entryKey);
    }
  }

  /// Network URLs start with 'http', relative API paths with '/api'.
  /// Everything else (including absolute paths like /Users/.../covers/42.jpg)
  /// is a local file (from the cover upload feature).
  static bool _isLocalPath(String url) =>
      !url.startsWith('http') && !url.startsWith('/api');

  /// The decode of the local cover at [path] at [decode], as [Image.file]
  /// keys it.
  static ImageProvider _localProvider(String path, (int?, int?) decode) {
    _localDecodeSizes.add(decode);
    return ResizeImage.resizeIfNeeded(
      decode.$1,
      decode.$2,
      FileImage(File(path)),
    );
  }

  /// [url] made absolute: a relative API path is served by this device's
  /// own backend.
  static String _resolveNetworkUrl(BuildContext context, String url) {
    if (!url.startsWith('/api')) return url;
    final apiService = Provider.of<ApiService>(context, listen: false);
    return _resolveApiPath(url, apiService.localBackendBaseUrl);
  }

  /// The hub this installation is configured for, as the core compares
  /// cover addresses against it. Null when the core is not running in this
  /// process: nothing is then routed to it.
  @visibleForTesting
  static String? Function() configuredHubUrl = _defaultConfiguredHubUrl;

  static String? _defaultConfiguredHubUrl() {
    final ffi = FfiService();
    return ffi.isInitialized ? ffi.hubEffectiveUrl() : null;
  }

  @visibleForTesting
  static void resetConfiguredHubUrlForTest() =>
      configuredHubUrl = _defaultConfiguredHubUrl;

  /// Where the network cover at [url] is fetched from, and the key the
  /// image cache files it under when that is not the fetched address.
  ///
  /// A cover stored on the configured hub is read through the core, which
  /// decrypts it when the hub holds it encrypted (ADR-077). Its cache key
  /// stays the hub address, `?v=` included: the port of the local route may
  /// differ from one run to the next, and a key that followed it would lose
  /// the cached image the reader falls back on.
  static ({String url, String? cacheKey}) _networkSource(
    BuildContext context,
    String url,
  ) {
    final route = _hubCoverRouteOf(url);
    if (route == null) {
      return (url: _resolveNetworkUrl(context, url), cacheKey: null);
    }
    return (url: _resolveNetworkUrl(context, route), cacheKey: url);
  }

  static String? _hubCoverRouteOf(String url) =>
      CoverUrlResolver.hubCoverRoute(url, hubBaseUrl: configuredHubUrl());

  /// For a caller that fetches a cover itself instead of drawing it: where
  /// to fetch [url] and the cache key to file it under when it is a cover
  /// of the configured hub, null for any other address.
  ///
  /// Fetching such an address as it is would put the hub's bytes, possibly
  /// encrypted, in the entry this widget reads (ADR-077).
  static ({String url, String cacheKey})? hubCoverSource(
    String url, {
    required String localBackendBaseUrl,
  }) {
    final route = _hubCoverRouteOf(url);
    if (route == null) return null;
    return (url: _resolveApiPath(route, localBackendBaseUrl), cacheKey: url);
  }

  /// [url] made absolute against [baseUrl] when it is a relative API path.
  static String _resolveApiPath(String url, String baseUrl) {
    if (!url.startsWith('/api')) return url;
    if (baseUrl.endsWith('/')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 1);
    }
    return '$baseUrl$url';
  }

  static CacheManager _cacheManagerFor(bool isPeerCover) => isPeerCover
      ? PeerBookCoverCacheManager.instance
      : BookCoverCacheManager.instance;

  /// Every size a local cover was decoded at. The image cache keys a resized
  /// decode by its size, so eviction has to know them. Sizes come in steps
  /// up to a cap, so this stays small whatever the library holds.
  static final Set<(int?, int?)> _localDecodeSizes = {};

  /// Drops every decoded copy of the local cover at [path], rewritten in
  /// place, and leaves the other covers in the cache.
  static void evictLocalCover(String path) {
    final file = FileImage(File(path));
    unawaited(file.evict());
    for (final (width, height) in _localDecodeSizes) {
      unawaited(ResizeImage.resizeIfNeeded(width, height, file).evict());
    }
  }

  /// Every size a remote cover was decoded at, for the same reason as
  /// [_localDecodeSizes]: CachedNetworkImage wraps its provider in a
  /// [ResizeImage] keyed by the decode size.
  static final Set<(int?, int?)> _networkDecodeSizes = {};

  /// Drops every cached copy of the cover at [url], on disk and decoded in
  /// memory, so that a cover changed behind the same URL shows its new
  /// image. A relative API path is resolved against [localBackendBaseUrl],
  /// as the cover resolves it when drawn. Only the local cover cache is
  /// touched: a peer cover is never changed from this device.
  static void evictCover(String url, {required String localBackendBaseUrl}) {
    if (url.isEmpty) return;
    if (_isLocalPath(url)) {
      evictLocalCover(url);
      return;
    }
    final resolvedUrl = _resolveApiPath(url, localBackendBaseUrl);
    final removed = BookCoverCacheManager.removeFileImpl(resolvedUrl);
    if (removed is Future) unawaited(removed);
    final provider = CachedNetworkImageProvider(
      resolvedUrl,
      cacheManager: BookCoverCacheManager.instance,
    );
    unawaited(provider.evict());
    for (final (width, height) in _networkDecodeSizes) {
      unawaited(ResizeImage.resizeIfNeeded(width, height, provider).evict());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _wrapSemantics(_buildTappableFallback());
    }

    // Decoded at the drawn size in physical pixels: a full-resolution cover
    // per thumbnail is what a long list cannot afford (an 800x1200 cover
    // costs ~3.8 MB decoded, ~250 KB at 150 logical px x 3). Without a width
    // the caller fills its parent, whose size is measured.
    final dpr = MediaQuery.devicePixelRatioOf(context);
    if (width != null) {
      return _buildImage(context, ((width! * dpr).round(), null));
    }
    final decodeBox = decodeLayoutSize;
    if (decodeBox != null) {
      return _buildImage(context, fillDecodeSize(decodeBox, dpr, fit));
    }
    return LayoutBuilder(
      builder: (context, box) =>
          _buildImage(context, fillDecodeSize(box.biggest, dpr, fit)),
    );
  }

  /// The cover itself, decoded at [decode] physical pixels (see
  /// [fillDecodeSize]).
  ///
  /// A new decode size keeps the current image on screen until the new one
  /// is ready (gapless), instead of falling back to the placeholder at each
  /// resize step. Keyed by its URL, the image starts afresh on a new URL:
  /// kept across books, a recycled grid tile would show the previous book's
  /// cover until the new one decodes.
  Widget _buildImage(BuildContext context, (int?, int?) decode) {
    if (_isLocalPath(imageUrl!)) {
      // imageUrl is already re-based onto the current covers directory by the
      // model getter (Book.coverUrl / Loan.resolvedCoverUrl via
      // LocalCoverResolver) when it came from a stored book row.
      Widget localImage = Image(
        key: ValueKey(imageUrl),
        image: _localProvider(imageUrl!, decode),
        gaplessPlayback: true,
        width: width,
        height: height,
        fit: fit,
        frameBuilder: placeholderWhileDecoding && placeholder != null
            ? (_, image, frame, synchronous) =>
                  frame == null && !synchronous ? placeholder! : image
            : null,
        errorBuilder: (_, _, _) => errorWidget ?? _buildTappableFallback(),
      );
      if (borderRadius != null) {
        localImage = ClipRRect(borderRadius: borderRadius!, child: localImage);
      }
      return _wrapSemantics(localImage);
    }

    final source = _networkSource(context, imageUrl!);
    _networkDecodeSizes.add(decode);

    Widget image = CachedNetworkImage(
      key: ValueKey(source.entryKey),
      imageUrl: source.url,
      cacheKey: source.cacheKey,
      cacheManager: _cacheManagerFor(isPeerCover),
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: decode.$1,
      memCacheHeight: decode.$2,
      useOldImageOnUrlChange: true,
      placeholder: (context, url) => placeholder ?? _buildPlaceholder(),
      errorListener: (_) => _onNetworkError(source.entryKey, isPeerCover),
      errorWidget: (context, url, error) {
        return errorWidget ?? _buildTappableFallback();
      },
      fadeInDuration: const Duration(milliseconds: 200),
      fadeOutDuration: const Duration(milliseconds: 200),
    );

    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }

    return _wrapSemantics(image);
  }

  Widget _wrapSemantics(Widget child) {
    if (semanticLabel != null) {
      return Semantics(image: true, label: semanticLabel, child: child);
    }
    return ExcludeSemantics(child: child);
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.grey[400],
          ),
        ),
      ),
    );
  }

  Widget _buildTappableFallback() {
    final fallback = _buildFallback();
    if (onTapPlaceholder == null) return fallback;
    return GestureDetector(onTap: onTapPlaceholder, child: fallback);
  }

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: borderRadius,
      ),
      child: Icon(
        Icons.book,
        size: (width != null && height != null)
            ? (width! < height! ? width! * 0.4 : height! * 0.4)
            : 32,
        color: Colors.grey[500],
      ),
    );
  }
}

/// Compact version for list items
class CompactBookCover extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final String? semanticLabel;
  final bool isPeerCover;

  const CompactBookCover({
    super.key,
    required this.imageUrl,
    this.size = 50,
    this.semanticLabel,
    this.isPeerCover = false,
  });

  @override
  Widget build(BuildContext context) {
    return CachedBookCover(
      imageUrl: imageUrl,
      width: size,
      height: size * 1.5,
      borderRadius: BorderRadius.circular(4),
      semanticLabel: semanticLabel,
      isPeerCover: isPeerCover,
    );
  }
}

extension on ({String url, String? cacheKey}) {
  /// The key the image cache files this cover under.
  String get entryKey => cacheKey ?? url;
}
