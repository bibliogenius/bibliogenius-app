import 'dart:async';

import 'package:bibliogenius/widgets/cached_book_cover.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

    expect(
      keys.map((k) => imageCache.statusForKey(k).tracked).toList(),
      [false, false, false, true],
    );
  });

  // Without a width the cover fills its parent: it is decoded at the width
  // it is laid out at, rounded up to a step so that a window being resized
  // does not decode it again at every pixel, and never past the fixed cap
  // that applied before the width was measured.
  testWidgets(
    'a local cover without a width is decoded at its laid-out width',
    (tester) async {
      await _pump(
        tester,
        const SizedBox(
          width: 100,
          height: 154,
          child: CachedBookCover(
            imageUrl: '/covers/a.jpg',
            semanticLabel: null,
          ),
        ),
      );

      final image = tester.widget<Image>(find.byType(Image)).image;
      expect(image, isA<ResizeImage>());
      // 100 x 3 = 300, rounded up to the next step of 64.
      expect((image as ResizeImage).width, 320);
    },
  );

  testWidgets('a remote cover without a width is decoded at its laid-out '
      'width', (tester) async {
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

    expect(
      tester
          .widget<CachedNetworkImage>(find.byType(CachedNetworkImage))
          .memCacheWidth,
      192,
    );
  });

  testWidgets('a cover wider than the cap is decoded at the cap', (
    tester,
  ) async {
    await _pump(
      tester,
      const SizedBox(
        width: 700,
        height: 300,
        child: CachedBookCover(
          imageUrl: 'https://c/a.jpg',
          semanticLabel: null,
        ),
      ),
    );

    expect(
      tester
          .widget<CachedNetworkImage>(find.byType(CachedNetworkImage))
          .memCacheWidth,
      CachedBookCover.maxFillDecodeWidth * 3,
    );
  });

  testWidgets('a cover with no width to measure is decoded at the cap', (
    tester,
  ) async {
    await _pump(
      tester,
      const Row(
        children: [
          CachedBookCover(imageUrl: '/covers/a.jpg', semanticLabel: null),
        ],
      ),
    );

    final image = tester.widget<Image>(find.byType(Image)).image;
    expect(
      (image as ResizeImage).width,
      CachedBookCover.maxFillDecodeWidth * 3,
    );
  });

  // A page about to be opened decodes its covers ahead: worthless unless the
  // decode lands under the very key the cover looks up once built.
  for (final url in ['/covers/a.jpg', 'https://c/a.jpg']) {
    testWidgets('a cover precached for its width is found by the cover: $url', (
      tester,
    ) async {
      await _pump(tester, const SizedBox());
      final context = tester.element(find.byType(SizedBox));
      imageCache.clear();
      unawaited(CachedBookCover.precacheFill(context, url, layoutWidth: 100));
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
        CachedBookCover.precacheProvider(context, url, 300) as ResizeImage;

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
