import 'dart:async';

import 'package:bibliogenius/services/api_service.dart';
import 'package:bibliogenius/widgets/cached_book_cover.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/mock_classes.dart';

/// Covers are decoded at the size they are drawn, in PHYSICAL pixels: a
/// decode at the logical width blurs every cover on a high-density screen.
Future<void> _pump(WidgetTester tester, Widget cover) async {
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: cover)),
    ),
  );
}

void main() {
  testWidgets('a local cover with a width is decoded at width x pixel ratio', (
    tester,
  ) async {
    await _pump(
      tester,
      const CachedBookCover(
        imageUrl: '/covers/a.jpg',
        width: 26,
        height: 36,
        semanticLabel: null,
      ),
    );

    final image = tester.widget<Image>(find.byType(Image)).image;
    expect(image, isA<ResizeImage>());
    expect((image as ResizeImage).width, 78);
  });

  testWidgets('a cover rewritten at its path loses every decoded size, and '
      'only that cover', (tester) async {
    await _pump(
      tester,
      const Column(
        children: [
          CachedBookCover(
            imageUrl: '/covers/a.jpg',
            width: 26,
            semanticLabel: null,
          ),
          CachedBookCover(
            imageUrl: '/covers/a.jpg',
            width: 40,
            semanticLabel: null,
          ),
          CachedBookCover(imageUrl: '/covers/a.jpg', semanticLabel: null),
          CachedBookCover(
            imageUrl: '/covers/b.jpg',
            width: 26,
            semanticLabel: null,
          ),
        ],
      ),
    );
    // The keys the image cache really uses, held as decodes in flight.
    final keys = <Object>[
      for (final image in tester.widgetList<Image>(find.byType(Image)))
        await image.image.obtainKey(ImageConfiguration.empty),
    ];
    for (final key in keys) {
      imageCache.putIfAbsent(
        key,
        () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
      );
    }
    expect(keys.toSet(), hasLength(4));
    expect(
      keys.map((k) => imageCache.statusForKey(k).tracked),
      everyElement(true),
    );

    CachedBookCover.evictLocalCover('/covers/a.jpg');
    await tester.pump();

    expect(keys.map((k) => imageCache.statusForKey(k).tracked).toList(), [
      false,
      false,
      false,
      true,
    ]);
  });

  // A cover changed behind the same URL (one served by this device's own
  // /api, or by the hub) must lose every decoded size, as a local cover does:
  // CachedNetworkImage keys each one under a ResizeImage, never under the
  // bare provider.
  for (final (label, drawnUrl, otherUrl) in [
    ('a remote cover', 'https://c/a.jpg', 'https://c/b.jpg'),
    (
      'a cover served by this device',
      '/api/books/1/cover',
      '/api/books/2/cover',
    ),
  ]) {
    testWidgets('$label changed behind its URL loses every decoded size, and '
        'only that cover', (tester) async {
      final removed = <String>[];
      BookCoverCacheManager.removeFileImpl = removed.add;
      addTearDown(() => BookCoverCacheManager.removeFileImpl = (_) {});
      final api = MockApiService();
      await _pump(
        tester,
        Provider<ApiService>.value(
          value: api,
          child: Column(
            children: [
              CachedBookCover(
                imageUrl: drawnUrl,
                width: 26,
                semanticLabel: null,
              ),
              CachedBookCover(
                imageUrl: drawnUrl,
                width: 40,
                semanticLabel: null,
              ),
              SizedBox(
                width: 100,
                height: 154,
                child: CachedBookCover(imageUrl: drawnUrl, semanticLabel: null),
              ),
              CachedBookCover(
                imageUrl: otherUrl,
                width: 26,
                semanticLabel: null,
              ),
            ],
          ),
        ),
      );
      final keys = <Object>[
        for (final image in tester.widgetList<Image>(find.byType(Image)))
          await image.image.obtainKey(ImageConfiguration.empty),
      ];
      for (final key in keys) {
        imageCache.putIfAbsent(
          key,
          () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
        );
      }
      expect(keys.toSet(), hasLength(4));

      CachedBookCover.evictCover(
        drawnUrl,
        localBackendBaseUrl: api.localBackendBaseUrl,
      );
      await tester.pump();

      expect(keys.map((k) => imageCache.statusForKey(k).tracked).toList(), [
        false,
        false,
        false,
        true,
      ]);
      expect(removed, [
        drawnUrl.startsWith('/api') ? 'http://mock$drawnUrl' : drawnUrl,
      ]);
    });
  }

  // Without a width the cover fills its parent, and is decoded at the size
  // it is laid out at, rounded up to a step so that a window being resized
  // does not decode it again at every pixel. A cover that crops to fill its
  // box (BoxFit.cover) is sized by the box's height when the box is about as
  // narrow as a cover: a cover wider than the box is then scaled by its
  // height, and a width-based decode blurs it.
  int? memCacheWidth(WidgetTester tester) => tester
      .widget<CachedNetworkImage>(find.byType(CachedNetworkImage))
      .memCacheWidth;
  int? memCacheHeight(WidgetTester tester) => tester
      .widget<CachedNetworkImage>(find.byType(CachedNetworkImage))
      .memCacheHeight;
  ResizeImage localImage(WidgetTester tester) =>
      tester.widget<Image>(find.byType(Image)).image as ResizeImage;

  testWidgets('a local cover filling its box is decoded at the box height', (
    tester,
  ) async {
    await _pump(
      tester,
      const SizedBox(
        width: 100,
        height: 154,
        child: CachedBookCover(imageUrl: '/covers/a.jpg', semanticLabel: null),
      ),
    );

    // 154 x 3 = 462, rounded up to the next step of 64.
    expect(localImage(tester).height, 512);
    expect(localImage(tester).width, isNull);
  });

  testWidgets('a remote cover filling its box is decoded at the box height', (
    tester,
  ) async {
    await _pump(
      tester,
      const SizedBox(
        width: 50,
        height: 77,
        child: CachedBookCover(
          imageUrl: 'https://c/a.jpg',
          semanticLabel: null,
        ),
      ),
    );

    expect(memCacheHeight(tester), 256);
    expect(memCacheWidth(tester), isNull);
  });

  // A box wider than a cover (the sliding puzzle board and its reference
  // thumbnails are square) crops a cover by its width instead: decoded at
  // the box height, a 2:3 cover would come out two thirds as wide as the
  // box and be scaled up to fill it.
  testWidgets('a cover filling a square box is decoded at the box width', (
    tester,
  ) async {
    await _pump(
      tester,
      const SizedBox(
        width: 120,
        height: 120,
        child: CachedBookCover(
          imageUrl: 'https://c/a.jpg',
          semanticLabel: null,
        ),
      ),
    );

    // 120 x 3 = 360, rounded up to the next step of 64.
    expect(memCacheWidth(tester), 384);
    expect(memCacheHeight(tester), isNull);
  });

  testWidgets('a local cover in a square box is decoded at the box width', (
    tester,
  ) async {
    await _pump(
      tester,
      const SizedBox(
        width: 120,
        height: 120,
        child: CachedBookCover(imageUrl: '/covers/a.jpg', semanticLabel: null),
      ),
    );

    expect(localImage(tester).width, 384);
    expect(localImage(tester).height, isNull);
  });

  // Up to the proportion past which few covers are wider than their box,
  // the height still sizes the decode.
  testWidgets('a cover filling a box as narrow as the cutoff is decoded at '
      'the box height', (tester) async {
    await _pump(
      tester,
      const SizedBox(
        width: 70,
        height: 100,
        child: CachedBookCover(
          imageUrl: 'https://c/a.jpg',
          semanticLabel: null,
        ),
      ),
    );

    expect(memCacheHeight(tester), 320);
    expect(memCacheWidth(tester), isNull);
  });

  testWidgets('a cover that does not crop is decoded at the box width', (
    tester,
  ) async {
    await _pump(
      tester,
      const SizedBox(
        width: 100,
        height: 154,
        child: CachedBookCover(
          imageUrl: 'https://c/a.jpg',
          fit: BoxFit.contain,
          semanticLabel: null,
        ),
      ),
    );

    expect(memCacheWidth(tester), 320);
    expect(memCacheHeight(tester), isNull);
  });

  testWidgets('a cover taller than the cap is decoded at the cap', (
    tester,
  ) async {
    await _pump(
      tester,
      const SizedBox(
        width: 400,
        height: 600,
        child: CachedBookCover(
          imageUrl: 'https://c/a.jpg',
          semanticLabel: null,
        ),
      ),
    );

    expect(memCacheHeight(tester), CachedBookCover.maxFillDecodeHeight * 3);
  });

  testWidgets('a cover with no size to measure is decoded at the cap', (
    tester,
  ) async {
    await _pump(
      tester,
      const UnconstrainedBox(
        child: CachedBookCover(imageUrl: '/covers/a.jpg', semanticLabel: null),
      ),
    );

    expect(localImage(tester).width, CachedBookCover.maxFillDecodeWidth * 3);
  });

  // A box squeezed to nothing (a size animation) must not ask for a 0 px
  // decode: it fails, and the failure drops a valid file from the disk cache.
  for (final fit in [BoxFit.cover, BoxFit.contain]) {
    testWidgets('a cover in an empty box is decoded at one step: $fit', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width: 0,
          height: 0,
          child: CachedBookCover(
            imageUrl: 'https://c/a.jpg',
            fit: fit,
            semanticLabel: null,
          ),
        ),
      );

      expect(
        memCacheHeight(tester) ?? memCacheWidth(tester),
        CachedBookCover.fillDecodeStep,
      );
    });
  }

  // The blurred backdrop of the book page reuses the decode of its header
  // cover instead of decoding the same image a second time.
  testWidgets('a cover given a decode box shares the decode of that box', (
    tester,
  ) async {
    await _pump(
      tester,
      const Column(
        children: [
          SizedBox(
            width: 200,
            height: 300,
            child: CachedBookCover(
              imageUrl: 'https://c/a.jpg',
              semanticLabel: null,
            ),
          ),
          SizedBox(
            width: 700,
            height: 200,
            child: CachedBookCover(
              imageUrl: 'https://c/a.jpg',
              decodeLayoutSize: Size(200, 300),
              semanticLabel: null,
            ),
          ),
        ],
      ),
    );

    final images = tester
        .widgetList<CachedNetworkImage>(find.byType(CachedNetworkImage))
        .map((i) => (i.memCacheWidth, i.memCacheHeight))
        .toSet();
    expect(images, hasLength(1));
  });

  // A size step keeps the cover on screen while the new decode loads, and a
  // new URL starts afresh: kept across books, a recycled grid tile would show
  // the previous book's cover until the new one decodes.
  testWidgets('a cover keeps its image across sizes, not across books', (
    tester,
  ) async {
    Future<State> pumpCover(String url, double height) async {
      await _pump(
        tester,
        SizedBox(
          width: 100,
          height: height,
          child: CachedBookCover(imageUrl: url, semanticLabel: null),
        ),
      );
      final image = tester.widget<CachedNetworkImage>(
        find.byType(CachedNetworkImage),
      );
      expect(image.useOldImageOnUrlChange, isTrue);
      return tester.state(
        find
            .descendant(
              of: find.byType(CachedNetworkImage),
              matching: find.byWidgetPredicate((w) => w is StatefulWidget),
            )
            .first,
      );
    }

    final first = await pumpCover('https://c/a.jpg', 154);
    final resized = await pumpCover('https://c/a.jpg', 300);
    final otherBook = await pumpCover('https://c/b.jpg', 300);

    expect(identical(first, resized), isTrue);
    expect(identical(resized, otherBook), isFalse);
  });

  // A page about to be opened decodes its covers ahead: worthless unless the
  // decode lands under the very key the cover looks up once built.
  // URLs of their own: one another test decoded at this size would still be
  // alive in the image cache, which clear() leaves alone.
  for (final url in ['/covers/precached.jpg', 'https://c/precached.jpg']) {
    testWidgets('a cover precached for its box is found by the cover: $url', (
      tester,
    ) async {
      await _pump(tester, const SizedBox());
      final context = tester.element(find.byType(SizedBox));
      imageCache.clear();
      unawaited(
        CachedBookCover.precacheFill(
          context,
          url,
          layoutSize: const Size(100, 154),
        ),
      );
      expect(imageCache.pendingImageCount, 1);

      await _pump(
        tester,
        SizedBox(
          width: 100,
          height: 154,
          child: CachedBookCover(imageUrl: url, semanticLabel: null),
        ),
      );

      // The cover joined the decode in flight instead of starting its own.
      expect(imageCache.pendingImageCount, 1);
    });
  }

  // A precache is best effort: whatever goes wrong, opening the book must
  // still happen.
  testWidgets('a precache that cannot build its image completes quietly', (
    tester,
  ) async {
    // No ApiService above: a relative API path cannot be resolved.
    await _pump(tester, const SizedBox());
    final context = tester.element(find.byType(SizedBox));

    await expectLater(
      CachedBookCover.precacheFill(
        context,
        '/api/books/1/cover',
        layoutSize: const Size(100, 154),
      ),
      completes,
    );
  });

  // A cover joining a precached decode that then fails never hears of the
  // failure itself: the precache has to report it as the cover would.
  testWidgets('a remote cover that fails to precache is evicted like a '
      'cover that fails to show', (tester) async {
    const url = 'https://c/dead.jpg';
    BookCoverCacheManager.resetEvictedForTest();
    BookCoverCacheManager.removeFileImpl = (_) {};
    addTearDown(() {
      BookCoverCacheManager.resetEvictedForTest();
      BookCoverCacheManager.removeFileImpl = (_) {};
    });
    await _pump(tester, const SizedBox());
    final context = tester.element(find.byType(SizedBox));
    final provider =
        CachedBookCover.precacheProvider(context, url, (null, 300))
            as ResizeImage;

    (provider.imageProvider as CachedNetworkImageProvider).errorListener!(
      Exception('404'),
    );

    expect(BookCoverCacheManager.hasBeenEvictedThisSession(url), isTrue);
  });

  testWidgets('a remote cover is decoded at width x pixel ratio too', (
    tester,
  ) async {
    await _pump(
      tester,
      const CachedBookCover(
        imageUrl: 'https://c/a.jpg',
        width: 26,
        height: 36,
        semanticLabel: null,
      ),
    );

    expect(
      tester
          .widget<CachedNetworkImage>(find.byType(CachedNetworkImage))
          .memCacheWidth,
      78,
    );
  });
}
